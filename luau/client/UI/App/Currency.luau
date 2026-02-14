local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseFrame = require(script.Parent.BaseFrame)
local CurrencyConfigs = require(ReplicatedStorage.Shared.Configs.CurrencyConfigs)
local CurrencyCounter = require(StarterPlayer.StarterPlayerScripts.Client.UI.Elements.CurrencyCounter)
local CurrencyService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.CurrencyService)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local C = setmetatable({}, BaseFrame)
C._counters = {} :: { [string]: CurrencyCounter }

type CurrencyCounter = CurrencyCounter.CC

export type CurrencyFrame = BaseFrame.BaseFrame & typeof(C) & {}

function C.init(self: CurrencyFrame)
	BaseFrame.constructor(self, script.Name)
	self:_initCounters()
	self:_scheduleShow()
end

function C.start(self: CurrencyFrame)
	Signals.Currency.Changed:Connect(function(currency: string, value: number)
		local counter = self._counters[currency]
		if counter then
			counter:updateCount(value)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function C._initCounters(self: CurrencyFrame)
	for currency in pairs(CurrencyConfigs) do
		local cc = CurrencyCounter.new()
		cc:configure(currency, CurrencyService:getValue(currency))
		cc:setParent(self.frame)
		self._counters[currency] = cc
	end
end

function C.hide(self: CurrencyFrame)
	BaseFrame.hide(self, self:_calcHiddenPos())
end

function C._calcHiddenPos(self: CurrencyFrame): UDim2
	return UDim2.fromScale(0 - self._startSize.X.Scale, self._startPosition.Y.Scale)
end

function C._scheduleShow(self: CurrencyFrame)
	self.frame.Position = self:_calcHiddenPos()
	self:show()
end

return C :: CurrencyFrame
