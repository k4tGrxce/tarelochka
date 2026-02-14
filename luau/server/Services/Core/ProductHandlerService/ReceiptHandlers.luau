local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local CurrencyService = require(ServerScriptService.Server.Services.Core.CurrencyService)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local LootService = require(ServerScriptService.Server.Services.Core.LootService)
local Math = require(ReplicatedStorage.Shared.Modules.Math)
local ProductConfigs = require(ReplicatedStorage.Shared.Configs.ProductConfigs)
local ToolService = require(ServerScriptService.Server.Services.Domains.Tool.ToolService)

local log = Logger.new(script.Name)

local ReceiptHandlers = {}

--/ /-----------------------------------------------/ /--

local function giveCurrency(player: Player, config)
	CurrencyService:add(player, config.Currency, config.Amount)
	return true
end

local function giveTool(player, cfg)
	ToolService:give(player, cfg.Tool)
	return true
end

local function spawnLoot(player, cfg)
	local char = player.Character or player.CharacterAdded:Wait()
	if not char then
		return false
	end

	local cf = Math.getForwardCFrame(char)
	LootService:spawn(cfg.Loot, cf)
	return true
end

--/ /-----------------------------------------------/ /--

local TYPE_HANDLERS = {
	Currency = giveCurrency,
	Tool = giveTool,
	Loot = spawnLoot,
}

setmetatable(ReceiptHandlers, {
	__index = function(_, productId: number)
		productId = tonumber(productId) :: number
		if productId == nil then
			return
		end

		local config = ProductConfigs[productId]
		if not config then
			log:warn(`Unknown product: {productId}`)
			return
		end

		local handler = TYPE_HANDLERS[config.Type]
		if not handler then
			log:warn(`Unknown product type of "{config.Title}": {config.Type}`)
			return
		end

		return function(player: Player, _receipt)
			return handler(player, config)
		end
	end,
})

return ReceiptHandlers
