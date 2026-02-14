local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local CampfireUtils = require(ReplicatedStorage.Shared.Utils.CampfireUtils)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local FoodUtils = require(ReplicatedStorage.Shared.Utils.FoodUtils)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Signals = require(ServerScriptService.Server.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)

local log = Logger.new(script.Name)
local templater = Templater.new(ReplicatedStorage.Assets.Campfires)

local Campfire = setmetatable({}, BaseComponent)
Campfire.__index = Campfire

export type Campfire = typeof(Campfire) & ComponentUtils.Component<{
	Level: number,
	FuelOld: number,
	FuelRemaining: number,
}, Model> & {
	light: PointLight,
	outerZone: BasePart,
	innerZone: BasePart,

	_model: Model?,
	_isBurning: boolean,
	_lastFuelFrac: number,
}

local START_LEVEL = 1
local START_FUEL = 100
local BURN_RATE = 0.5 -- единиц топлива в секунду

--/ /-----------------------------------------------/ /--

function Campfire.new(inst: Instance): Campfire
	local self = setmetatable({}, Campfire) :: Campfire
	BaseComponent.constructor(self, inst)

	self.attributes.Level = START_LEVEL
	self.attributes.FuelOld = 0
	self.attributes.FuelRemaining = START_FUEL

	self._isBurning = self:getFuel() > 0
	self._lastFuelFrac = math.clamp(self:getFuel() / CampfireUtils.getRequiredFuel(START_LEVEL), 0, 1)

	self.light = self.instance:FindFirstChild("FireLight", true) :: PointLight
	self.outerZone = self.instance:FindFirstChild("OuterTouchZone", true) :: BasePart
	self.innerZone = self.instance:FindFirstChild("InnerTouchZone", true) :: BasePart

	-- при попадании внутрь – сжигаем/готовим
	self:connect(self.innerZone.Touched:Connect(function(hitPart)
		local model = Scanner.getTopCarrier(hitPart)
		if not model or not model:IsA("Model") then
			return
		end

		-- можно оставить теги, если они используются ещё где-то
		if model:HasTag(Tags.Flammable) then
			self:flame(model)
		elseif model:HasTag(Tags.Cookable) then
			self:cook(model)
		end
	end))

	-- тик горения
	self:connect(RunService.Heartbeat:Connect(function(dt)
		self:_burnTick(dt)
	end))

	return self
end

function Campfire.onStart(self: Campfire)
	self:_updateModel()
	self:_updateZones()
	self:_updateEffects(self._isBurning)
end

--/ /-----------------------------------------------/ /--

function Campfire._burnTick(self: Campfire, dt: number)
	if self:getFuel() <= 0 then
		if self._isBurning then
			self._isBurning = false
			self:_updateEffects(false)
		end
		return
	end

	local newFuel = math.max(self:getFuel() - BURN_RATE * dt, 0)
	self:_setFuel(newFuel)
end

function Campfire.getFuel(self: Campfire): number
	return self.attributes.FuelRemaining
end

function Campfire._setFuel(self: Campfire, newFuel: number)
	if newFuel == self:getFuel() then
		return
	end

	self.attributes.FuelRemaining = newFuel

	local wasBurning = self._isBurning
	self._isBurning = self:getFuel() > 0

	if self._isBurning ~= wasBurning then
		self:_updateEffects(self._isBurning)
	end

	self:_tryUpgrade()
end

function Campfire._addFuel(self: Campfire, fuel: number)
	self:_setFuel(self:getFuel() + fuel)
end

function Campfire._tryUpgrade(self: Campfire)
	-- пока хватает топлива – поднимаем уровни подряд
	while true do
		if CampfireUtils.isMaxLevel(self.attributes.Level) then
			return
		end

		local nextLevel = self.attributes.Level + 1
		local nextRequired = CampfireUtils.getRequiredFuel(nextLevel)
		if not nextRequired then
			return
		end

		if self:getFuel() >= nextRequired then
			self.attributes.Level = nextLevel

			self:_updateModel()
			self:_updateZones()

			Signals.Campfire.LevelChanged:Fire(self.attributes.Level)
		else
			return
		end
	end
end

--/ /-----------------------------------------------/ /--

function Campfire._updateEffects(self: Campfire, hasFuel: boolean)
	Scanner.toggleEmitters(self.instance, hasFuel)
	Scanner.toggleLights(self.instance, hasFuel)
	Scanner.toggleSounds(self.instance, hasFuel)
end

function Campfire._updateModel(self: Campfire)
	if self._model then
		self._model:Destroy()
		self._model = nil
	end

	local modelName = `{self.attributes.Level}_Level`
	local model = templater:clone(modelName)
	if not model then
		log:warn(`Missing campfire model "{modelName}"!`)
		return
	end

	local root = self.instance.PrimaryPart
	if not root then
		log:warn("Missing root part of campfire!")
		model:Destroy()
		return
	end

	model:PivotTo(root.CFrame)
	model.Parent = self.instance

	self._model = model
end

function Campfire._updateZones(self: Campfire)
	local radius = CampfireUtils.getRadius(self.attributes.Level)
	if self.light then
		self.light.Range = radius
	end
	if self.outerZone then
		self.outerZone.Size = Vector3.new(radius * 2, radius * 2, radius * 2)
	end
end

--/ /-----------------------------------------------/ /--

function Campfire.flame(self: Campfire, model: Model)
	local config = Items[model.Name]
	if not config or not config.Flammable then
		return
	end

	local scale = model:GetScale()
	self:_addFuel(config.Flammable.Value * scale)

	model:Destroy()
end

function Campfire.cook(self: Campfire, model: Model)
	if not self._isBurning then
		return
	end

	FoodUtils.cook(model)
end

return Component(script.Name, Campfire, { ancestorWhiteList = { workspace.Game } })
