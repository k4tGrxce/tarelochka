local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local FoodUtils = require(ReplicatedStorage.Shared.Utils.FoodUtils)
local ItemWeights = require(ReplicatedStorage.Shared.Configs.ItemWeights)
local LootService = require(ServerScriptService.Server.Services.Core.LootService)
local Math = require(ReplicatedStorage.Shared.Modules.Math)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local SackManager = require(script.Parent.SackManager)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)
local StackManager = require(script.Parent.StackManager)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local SS = {}

export type SS = typeof(SS) & {
	networker: Networker.Server,
}

local START_SACK_ID = "RainbowSack"
local DISTANCE_TO_COLLECT = 30
local DEFAULT_WEIGHT = 5

--/ /-----------------------------------------------/ /--

local function getItemWeight(model: Model): number
	return ItemWeights[model.Name] or DEFAULT_WEIGHT
end

--/ /-----------------------------------------------/ /--

function SS.init(self: SS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self.collect,
			Debounce = 0.05,
		},
		{
			Handler = self.drop,
			Debounce = 0.05,
		},

		{
			Handler = self.changeSack,
		},
	})
end

function SS.start(self: SS)
	Observers.observePlayer(function(player)
		self:equip(player, START_SACK_ID)

		return function()
			StackManager:clear(player)
			SackManager:destroy(player)
		end
	end)

	Observers.observeCharacter(function(player)
		return function()
			StackManager:clear(player)
			SackManager:clear(player)

			self:_updateAttributes(player)
		end
	end)

	Signals.Magnet.Magneted:Connect(function(player, model)
		if model:HasTag(Tags.Storable) and not model:HasTag(Tags.Currency) then
			self:collect(player, model)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function SS.collect(self: SS, player: Player, model: Model): boolean
	if not Utils.isHumanoidAlive(player) or not player.Character then
		return false
	end

	local sack = SackManager:get(player)
	if not sack or sack.Stored >= sack.Capacity then
		return false
	end

	local distance = Math.calculateDistance(player.Character, model)
	if distance > DISTANCE_TO_COLLECT then
		return false
	end

	local weight = getItemWeight(model)
	sack.Stored += weight

	StackManager:add(player, model)
	self:_updateAttributes(player)

	if sack.Fireable and model:HasTag(Tags.Cookable) then
		FoodUtils.cook(model)
	end

	return true
end

function SS.drop(self: SS, player: Player): boolean
	if not Utils.isHumanoidAlive(player) then
		return false
	end

	local sack = SackManager:get(player)
	if not sack or sack.Stored <= 0 then
		return false
	end

	local model = StackManager:remove(player)
	if not model then
		return false
	end

	local weight = getItemWeight(model)
	sack.Stored = math.max(0, sack.Stored - weight)

	self:_updateAttributes(player)
	return true
end

--/ /-----------------------------------------------/ /--

function SS.equip(self: SS, player: Player, sackId: string): boolean
	local ok = SackManager:equip(player, sackId)
	if ok then
		self:_updateAttributes(player)
	end
	return ok
end

function SS.changeSack(self: SS, player: Player, model: Model)
	if not player or not model or not model:HasTag(Tags.Sack) then
		return
	end
	if not Utils.isHumanoidAlive(player) then
		return
	end

	local char = player.Character
	if not char then
		return
	end

	local oldSack = SackManager:get(player)

	local ok = self:equip(player, model.Name)
	if not ok then
		return
	end

	if oldSack then
		local cframe = Math.getForwardCFrame(char)
		LootService:spawn(oldSack.Id, cframe)
	end

	model:Destroy()
end

function SS._updateAttributes(_: SS, player: Player)
	local sack = SackManager:get(player)
	if not sack then
		return
	end

	player:SetAttribute("_SackId", sack.Id)
	player:SetAttribute("_SackStored", sack.Stored)
end

return Service(script.Name, SS) :: SS
