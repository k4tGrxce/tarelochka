local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local CS = {}
CS.currencies = {} :: { [string]: number }

export type CS = typeof(CS) & {
	networker: Networker.Client,
}

function CS.init(self: CS)
	self.networker = Networker.Client.new(script.Name, self, {
		{
			Handler = self.onCurrencyChanged,
		},
	})
end

function CS.start(self: CS)
	self:_requestInitialSync()
end

function CS._requestInitialSync(self: CS)
	local currencies = self.networker:fetch("getCurrencies")
	for currency, value in pairs(currencies) do
		self:onCurrencyChanged(currency, value)
	end
end

--/ /-----------------------------------------------/ /--

function CS.getValue(self: CS, currency: string): number
	return self.currencies[currency] or 0
end

--/ /-----------------------------------------------/ /--

function CS.onCurrencyChanged(self: CS, currency: string, value: number)
	if not currency or value == nil then
		return
	end

	local old = self.currencies[currency] or 0
	local diff = value - old

	self.currencies[currency] = value

	Signals.Currency.Changed:Fire(currency, value, diff)
end

return Service(script.Name, CS) :: CS
