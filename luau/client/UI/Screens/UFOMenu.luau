local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActiveUFOContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveUFOContext)
local BaseScreen = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BaseScreen)
local Colorator = require(ReplicatedStorage.Shared.Modules.Colorator)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)
local UFOConfigs = require(ReplicatedStorage.Shared.Configs.UFOConfigs)

local UM = setmetatable({}, BaseScreen)
UM.__index = UM

export type UM = typeof(UM) & BaseScreen.BaseScreen & {
	canvas: CanvasGroup,
	maxSpeed: TextLabel,
	maxFuel: TextLabel,
	speedCounter: TextLabel,
	speedBar: Frame,
	fuelCounter: TextLabel,
	fuelBar: Frame,
	staminaBar: Frame,

	ufoConfig: UFOConfigs.UFOConfig?,
	scope: Scope.Scope?,
}

--/ /-----------------------------------------------/ /--

local function updateBar(bar: Frame, value: number, maxValue: number, goals: { Color: Color3 }?)
	local p = math.clamp(value / maxValue, 0, 1)

	Tween.tween(bar, {
		Size = UDim2.fromScale(p, bar.Size.Y.Scale),
		BackgroundColor3 = goals and goals.Color or bar.BackgroundColor3,
	}, { style = Enum.EasingStyle.Linear })

	return p
end

--/ /-----------------------------------------------/ /--

function UM.init(self: UM)
	BaseScreen.constructor(self, script.Name)

	self.canvas = self.gui:FindFirstChildOfClass("CanvasGroup")

	self.maxSpeed = self.canvas:FindFirstChild("MaxSpeed", true)
	self.maxFuel = self.canvas:FindFirstChild("MaxFuel", true)
	self.speedCounter = self.canvas:FindFirstChild("SpeedCounter", true)
	self.speedBar = self.canvas:FindFirstChild("SpeedBar", true)
	self.fuelCounter = self.canvas:FindFirstChild("FuelCounter", true)
	self.fuelBar = self.canvas:FindFirstChild("FuelBar", true)
	self.staminaBar = self.canvas:FindFirstChild("StaminaBar", true)

	Signals.UFO.Entered:Connect(function(ufo)
		self:_bindUFO(ufo)
	end)

	Signals.UFO.Exited:Connect(function()
		self:_unbindUFO()
	end)
end

function UM.start(self: UM)
	self:updateSpeed(0)
	self:updateFuel(0)
	self:updateStamina(0)
end

--/ /-----------------------------------------------/ /--

function UM._bindUFO(self: UM, ufo: Model?)
	self.ufoConfig = ufo and UFOConfigs[ufo.Name] or nil

	self.scope = Scope.new()
	self.scope:add(ActiveUFOContext.SpeedChanged:Connect(function(v)
		self:updateSpeed(v)
	end))
	self.scope:add(ActiveUFOContext.FuelChanged:Connect(function(v)
		self:updateFuel(v)
	end))
	self.scope:add(ActiveUFOContext.StaminaChanged:Connect(function(v)
		self:updateStamina(v)
	end))

	self:show()
end

function UM._unbindUFO(self: UM)
	if self.scope then
		self.scope:cleanup()
		self.scope = nil
	end

	self.ufoConfig = nil
	self:hide()
end

--/ /-----------------------------------------------/ /--

function UM.updateSpeed(self: UM, speed: number)
	local maxSpeed = self.ufoConfig and self.ufoConfig.MoveSpeed or 1
	self.maxSpeed.Text = `{Formatting.commaFormat(maxSpeed)}m/s`
	self.speedCounter.Text = `{math.floor(speed)}m/s`

	local p = math.clamp(speed / maxSpeed, 0, 1)
	local color = Colorator.performColor(p)

	updateBar(self.speedBar, speed, maxSpeed, { Color = color })
end

function UM.updateFuel(self: UM, fuel: number)
	local maxFuel = self.ufoConfig and self.ufoConfig.FuelLimit or 1
	self.maxFuel.Text = `{Formatting.commaFormat(maxFuel)}`
	self.fuelCounter.Text = `{math.floor(fuel)}`

	updateBar(self.fuelBar, fuel, maxFuel)
end

function UM.updateStamina(self: UM, stamina: number)
	local maxStamina = self.ufoConfig and self.ufoConfig.Turbine.MaxStamina or 100
	updateBar(self.staminaBar, stamina, maxStamina)
end

--/ /-----------------------------------------------/ /--

function UM.show(self: UM)
	Tween.tween(self.canvas, { GroupTransparency = 0 })
end

function UM.hide(self: UM)
	Tween.tween(self.canvas, { GroupTransparency = 1 })
end

return UM :: UM
