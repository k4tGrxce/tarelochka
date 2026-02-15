local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)
local TimeService = require(ServerScriptService.Server.Services.Core.TimeService)

local log = Logger.new(script.Name)
local templater = Templater.new(ServerStorage.Assets.Entities, true)

local entities = workspace.Game.Runtime.Entities

local ES = setmetatable({}, BaseComponent)
ES.__index = ES

type Component<A, T> = ComponentUtils.Component<A, T>

export type ES = typeof(ES) & Component<{
	SpawnMode: string?,
	EntitySpawnInterval: number?,
	EntityCount: number,
	EntityName: string,
}, Model> & {
	_spawnCFrame: CFrame,
	_spawnInterval: number,
	active: { [Model]: true },
	run: boolean,
	enabled: boolean,
	loopThread: thread?,
}

local DEFAULT_SPAWN_INTERVAL = 10

function ES.new(inst: Instance): ES
	local self = setmetatable({}, ES) :: ES
	BaseComponent.constructor(self, inst)
	self._spawnCFrame = self.instance:GetPivot()
	self._spawnInterval = self.attributes.EntitySpawnInterval or DEFAULT_SPAWN_INTERVAL
	self.active = {}
	self.run = false
	self.enabled = true
	self.loopThread = nil
	return self
end

function ES.onStart(self: ES)
	if self.run then
		return
	end
	self.run = true

	if self.attributes.SpawnMode == "OnNight" then
		self.enabled = TimeService:nowNight()

		self:connect(TimeService.DayStarted:Connect(function()
			self.enabled = false
		end))
		self:connect(TimeService.NightStarted:Connect(function()
			self.enabled = true
		end))
	end

	self.loopThread = task.spawn(function()
		while self.run do
			self:_cleanupDead()

			local desired = math.max(0, self.attributes.EntityCount or 0)
			local current = self:_activeCount()

			if current < desired and self.enabled then
				local model = self:_spawnEntity()
				task.wait(model and self._spawnInterval or 1)
			else
				task.wait(1)
			end
		end
	end)
end

--/ /-----------------------------------------------/ /--

function ES.cancel(self: ES)
	self.run = false
	if self.loopThread then
		task.cancel(self.loopThread)
		self.loopThread = nil
	end
	table.clear(self.active)
end

function ES.destroy(self: ES)
	self:cancel()
	BaseComponent.destroy(self)
end

--/ /-----------------------------------------------/ /--

function ES._cleanupDead(self: ES)
	local active = self.active
	for model in pairs(active) do
		local hum = model:FindFirstChildOfClass("Humanoid")
		if not model.Parent or not hum or hum.Health <= 0 then
			active[model] = nil
			self:onEntityRemoved(model)
		end
	end
end

function ES._activeCount(self: ES): number
	local n = 0
	for _ in pairs(self.active) do
		n += 1
	end
	return n
end

function ES._spawnEntity(self: ES): Model?
	local name = self.attributes.EntityName
	if not name or name == "" then
		log:error(`EntityName attribute is empty for "{self.instance:GetFullName()}"`)
		return nil
	end

	local template = templater:clone(name)
	if not template then
		return nil
	end

	local model = template:Clone()
	model:PivotTo(self._spawnCFrame)
	model.Name = name
	model.Parent = entities

	local active = self.active
	model.Destroying:Once(function()
		if active[model] then
			active[model] = nil
			self:onEntityRemoved(model)
		end
	end)

	active[model] = true
	self:onEntitySpawned(model)
	return model
end

--/ /-----------------------------------------------/ /--

function ES.onEntitySpawned(_: ES, _: Model) end

function ES.onEntityRemoved(_: ES, _: Model) end

return Component(script.Name, ES, { ancestorWhiteList = { workspace.Game } })
