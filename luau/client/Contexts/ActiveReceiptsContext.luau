local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local ARC = {}
ARC._value = nil :: {
	UfoId: string,
	States: { [string]: UFOUtils.ReceiptState },
}?
ARC.Changed = Signal.new() :: Signal.Signal<Value>

export type Value = typeof(ARC._value)

export type ARC = typeof(ARC)

function ARC.set(self: ARC, value: Value)
	self._value = value
	self.Changed:Fire(value)
end

function ARC.get(self: ARC): Value
	return self._value
end

return ARC :: ARC
