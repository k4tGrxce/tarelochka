local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Interval = require(ReplicatedStorage.Shared.Modules.Interval)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

local AUC = {}
AUC._scope = nil :: Scope.Scope?
AUC._value = nil :: Model?
AUC.Changed = Signal.new() :: Signal.Signal<Value>
AUC.FuelChanged = Signal.new() :: Signal.Signal<number>
AUC.SpeedChanged = Signal.new() :: Signal.Signal<number>
AUC.StaminaChanged = Signal.new() :: Signal.Signal<number>

export type Value = typeof(AUC._value)

export type AUC = typeof(AUC)

local SPEED_UPDATE_INTERVAL = 0.1

function AUC.set(self: AUC, value: Value)
	if self._scope then
		self._scope:cleanup()
	end

	if not value then
		self._value = nil
		return
	end

	self._scope = Scope.new()
	self._value = value

	local lastCFrame: CFrame? = nil
	self._scope:add(Interval.onHeartbeat(SPEED_UPDATE_INTERVAL, function()
		local cframe = value:GetPivot()
		if lastCFrame then
			local speed = (cframe.Position - lastCFrame.Position).Magnitude / SPEED_UPDATE_INTERVAL
			self.SpeedChanged:Fire(speed)
		end

		lastCFrame = cframe
	end))

	local oldFuel = value:GetAttribute("Fuel") or 0
	self._scope:add(Observers.observeAttribute(value, "Fuel", function(fuel)
		if math.abs(oldFuel - fuel) < 1 then
			return
		end

		oldFuel = fuel
		self.FuelChanged:Fire(fuel)
	end))

	local oldStamina = value:GetAttribute("Stamina") or 0
	self._scope:add(Observers.observeAttribute(value, "Stamina", function(stamina)
		if math.abs(oldStamina - stamina) < 1 then
			return
		end

		self.StaminaChanged:Fire(stamina)
	end))

	self.Changed:Fire(value)
end

function AUC.get(self: AUC): Value
	return self._value
end

return AUC :: AUC
