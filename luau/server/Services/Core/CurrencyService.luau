local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local CurrencyConfigs = require(ReplicatedStorage.Shared.Configs.CurrencyConfigs)
local DataService = require(ServerScriptService.Server.Services.Core.DataService)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local CS = {}
CS.playerCurrencies = {} :: { [Player]: { [string]: number } }

export type CS = typeof(CS) & {
	networker: Networker.Server,
}

function CS.init(self: CS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self.getCurrencies,
			Debounce = 1,
		},
	})
end

function CS.start(self: CS)
	Observers.observePlayer(function(player)
		local cleanup = DataService:observeProfile(player, function(profile)
			self:_loadCurrency(player, profile)

			return function()
				self:_saveAndClear(player)
			end
		end)

		return cleanup
	end)

	Signals.Magnet.Magneted:Connect(function(player, model)
		if model:HasTag(Tags.Currency) then
			self:collect(player, model)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function CS.get(self: CS, player: Player, currency: string): number
	local list = self.playerCurrencies[player]
	return list and list[currency] or 0
end

function CS.getCurrencies(self: CS, player: Player): { [string]: number }
	return self.playerCurrencies[player] or {}
end

function CS.add(self: CS, player: Player, currency: string, amount: number)
	self:set(player, currency, self:get(player, currency) + amount)
end

function CS.has(self: CS, player: Player, currency: string, required: number): boolean
	return self:get(player, currency) >= required
end

function CS.set(self: CS, player: Player, currency: string, value: number)
	local list = self.playerCurrencies[player]
	if not list then
		return
	end
	list[currency] = value

	self.networker:fire(player, "onCurrencyChanged", currency, list[currency])
end

function CS.collect(self: CS, player: Player, model: Model)
	if not model:HasTag(Tags.Currency) then
		return
	end

	local currency = model:GetAttribute("Currency")
	local value = model:GetAttribute("Value") or 0
	if not currency or not value then
		return
	end

	model:Destroy()
	self:add(player, currency, value)
end

--/ /-----------------------------------------------/ /--

function CS._loadCurrency(self: CS, player: Player, profile)
	local currencies = {}
	for currency in pairs(CurrencyConfigs) do
		currencies[currency] = 0
	end

	if profile.Data.Currency then
		for currency, value in pairs(profile.Data.Currency) do
			currencies[currency] = value
		end
	end

	self.playerCurrencies[player] = currencies
end

function CS._saveAndClear(self: CS, player: Player, profile)
	local currencies = self:getCurrencies(player)
	if profile.Data.Currency then
		for currency, value in pairs(currencies) do
			profile.Data.Currency[currency] = value
		end
	end

	self.playerCurrencies[player] = nil
end

return Service(script.Name, CS) :: CS
