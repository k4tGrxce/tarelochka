local Debris = game:GetService("Debris")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Saplings = require(ServerScriptService.Server.Data.Saplings)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local things = workspace.Game.Runtime.Things
local environment = workspace.Game.Runtime.Environment :: Folder

local templater = Templater.new(ServerStorage.Assets.Environment, true)

local PS = {}
PS.__index = PS

type SaplingConfig = Saplings.SaplingConfig

export type PS = typeof(PS) & {
	position: Vector3,
	config: SaplingConfig,
}

local HOLE_SIZE = Vector3.new(0.2, 2, 2)
local HOLE_GROW_TIME = 1

--/ /-----------------------------------------------/ /--

local function createHole(name: string, position: Vector3): BasePart
	local hole = Instance.new("Part")
	hole.Name = `[{name}] Hole`
	hole.Shape = Enum.PartType.Cylinder
	hole.Size = Vector3.zero
	hole.Transparency = 0.5
	hole.Anchored = true
	hole.CanCollide = false
	hole.CanQuery = false
	hole.CanTouch = false
	hole.CastShadow = false
	hole.Color = Color3.fromRGB(0, 0, 0)
	hole.Orientation = Vector3.new(0, 0, 90)
	hole.Position = position
	hole.Parent = things
	return hole
end

local function animateHole(hole: BasePart)
	Tween.tween(hole, { Size = HOLE_SIZE }, { time = HOLE_GROW_TIME })
end

local function scheduleDestroy(inst: Instance, ttl: number)
	Debris:AddItem(inst, ttl)
end

--/ /-----------------------------------------------/ /--

function PS.new(position: Vector3, config: SaplingConfig): PS
	local self = setmetatable({}, PS)
	self.position = position
	self.config = config
	return self :: PS
end

function PS.grow(self: PS)
	local hole = createHole(self.config.PlantName, self.position)
	animateHole(hole)
	scheduleDestroy(hole, self.config.GrowTime)

	self:_scheduleGrow()
end

function PS._scheduleGrow(self: PS)
	task.delay(self.config.GrowTime, function()
		local plant: Model? = templater:clone(self.config.PlantName)
		if not plant then
			return
		end

		local cframe = CFrame.new(self.position)
		plant:PivotTo(cframe)
		plant.Parent = environment
	end)
end

return table.freeze(PS) :: PS
