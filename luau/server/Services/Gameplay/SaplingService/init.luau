local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local PlantingSession = require(script.PlantingSession)
local Saplings = require(ServerScriptService.Server.Data.Saplings)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local log = Logger.new(script.Name)

local SS = {}

export type SS = typeof(SS) & {
	networker: Networker.Server,
}

local OVERLAP_PARAMS = OverlapParams.new()
OVERLAP_PARAMS.RespectCanCollide = false
OVERLAP_PARAMS.BruteForceAllSlow = true
OVERLAP_PARAMS.FilterType = Enum.RaycastFilterType.Include
OVERLAP_PARAMS.FilterDescendantsInstances = {}

--/ /-----------------------------------------------/ /--

local function calcGroundPosition(origin: CFrame): Vector3?
	local hit = workspace:Raycast(origin.Position, Vector3.new(0, -50, 0))
	return hit and hit.Position
end

local function hasBlockers(pos: Vector3, blockers: { string }): boolean
	local parts = workspace:GetPartBoundsInRadius(pos, 5, OVERLAP_PARAMS)
	if not parts or #parts <= 0 then
		return false
	end

	for _, part in ipairs(parts) do
		for _, tag in blockers do
			if part:HasTag(tag) then
				return true
			end
		end
	end

	return false
end

--/ /-----------------------------------------------/ /--

local function validateSapling(sapling: Model): boolean
	if not sapling or not sapling:HasTag(Tags.Sapling) then
		return false
	end
	if not sapling.Parent then
		return false
	end

	return true
end

local function validateGroundPosition(pos: Vector3, blockers: { string }?): boolean
	if not pos then
		return false
	end
	if hasBlockers(pos, blockers or {}) then
		log:warn(`Ground position [{math.floor(pos.X)}, {math.floor(pos.Y)}, {math.floor(pos.Z)}}] in blocker zone!`)
		return false
	end

	return true
end

--/ /-----------------------------------------------/ /--

function SS.init(self: SS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self.plant,
			Debounce = 0.05,
		},
	})
end

function SS.start(_: SS)
	Observers.observeTag("Blocker", function()
		OVERLAP_PARAMS.FilterDescendantsInstances = CollectionService:GetTagged("Blocker")
	end)
end

--/ /-----------------------------------------------/ /--

function SS.plant(_: SS, actor: Player, sapling: Model)
	if not actor or not validateSapling(sapling) then
		return
	end

	local config = Saplings[sapling.Name]
	if not config then
		log:warn(`Sapling config of "{sapling.Name}" not found!`)
		return
	end

	local origin = sapling:GetPivot()
	local groundPos = calcGroundPosition(origin)
	if not groundPos then
		log:warn(`Ground position not found!`)
		return
	end
	if not validateGroundPosition(groundPos, config.Blockers) then
		return
	end

	local session = PlantingSession.new(groundPos, config)
	session:grow()

	sapling:Destroy()
end

return Service(script.Name, SS) :: SS
