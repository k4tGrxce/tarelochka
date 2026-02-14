local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

local zones: { BaseZone } = {}

local zoneName = "Zones"
local zonesFolder = workspace.Game.Map:FindFirstChild(zoneName) :: Folder
if not zonesFolder then
	warn(`[{script.Name}] Not error, just warning. Zones folder not found.`)
end

local BaseZone = {}
BaseZone.__index = BaseZone

export type BaseZone = typeof(BaseZone) & {
	_inside: { [Player]: boolean },
	part: BasePart,

	playerEntered: Signal.Signal<Player>,
	playerExited: Signal.Signal<Player>,
	localPlayerEntered: Signal.Signal<>,
	localPlayerExited: Signal.Signal<>,
}

local ZONE_TAG = "Zone"

--/ /-----------------------------------------------/ /--

local function waitZone(name: string): BasePart
	if zonesFolder then
		return zonesFolder:WaitForChild(name)
	else
		return workspace.Game.Map:FindFirstChild(name, true)
	end
end

local function getHRP(player: Player): BasePart?
	return player.Character and player.Character:FindFirstChild("HumanoidRootPart", true) :: BasePart?
end

--/ /-----------------------------------------------/ /--

local function isInside(part: BasePart, point: Vector3): boolean
	local relative = part.CFrame:PointToObjectSpace(point)
	local size = part.Size * 0.5

	return (math.abs(relative.X) <= size.X and math.abs(relative.Y) <= size.Y and math.abs(relative.Z) <= size.Z)
end

--/ /-----------------------------------------------/ /--

local function constructor(self: BaseZone)
	self._inside = {}
	self.playerEntered = Signal.new()
	self.playerExited = Signal.new()
	self.localPlayerEntered = Signal.new()
	self.localPlayerExited = Signal.new()
end

--/ /-----------------------------------------------/ /--

function BaseZone.init(_: BaseZone)
	RunService.Heartbeat:Connect(function()
		local players = Players:GetPlayers()

		for _, zone in ipairs(zones) do
			local insideTable = zone._inside
			local part = zone.part
			if not part or not part:isDescendantOf(workspace) then
				return
			end

			for _, player in ipairs(players) do
				local hrp = getHRP(player)

				if hrp and isInside(part, hrp.Position) then
					if not insideTable[player] then
						insideTable[player] = true
						BaseZone.onPlayerEntered(zone, player)
					end
				else
					if insideTable[player] then
						insideTable[player] = nil
						BaseZone.onPlayerExited(zone, player)
					end
				end
			end
		end
	end)
end

--/ /-----------------------------------------------/ /--

function BaseZone.new(zonePart: BasePart)
	local self = setmetatable({}, BaseZone)

	self.part = zonePart
	constructor(self)

	table.insert(zones, self)
	return self
end

function BaseZone.constructor(self: BaseZone, nameOrPart: string | BasePart)
	if typeof(nameOrPart) == "string" then
		self.part = waitZone(nameOrPart)
	else
		self.part = nameOrPart
	end

	constructor(self)
	table.insert(zones, self)
end

--/ /-----------------------------------------------/ /--

function BaseZone.onPlayerEntered(self: BaseZone, player: Player)
	if player == Players.LocalPlayer then
		self.localPlayerEntered:Fire()
	end

	self.playerEntered:Fire(player)
end

function BaseZone.onPlayerExited(self: BaseZone, player: Player)
	if player == Players.LocalPlayer then
		self.localPlayerExited:Fire()
	end

	self.playerExited:Fire(player)
end

return BaseZone :: BaseZone
