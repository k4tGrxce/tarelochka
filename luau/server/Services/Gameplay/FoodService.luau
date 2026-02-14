local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Math = require(ReplicatedStorage.Shared.Modules.Math)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local log = Logger.new(script.Name)

local FS = {}

export type FS = typeof(FS) & {
	networker: Networker.Server,
}

local EAT_DISTANCE = 30

--/ /-----------------------------------------------/ /--

local function validateFood(player: Player, food: Model): boolean
	if not player or not food or not food:HasTag(Tags.Eatable) then
		return false
	end

	local char = player.Character
	if not char then
		return false
	end

	local dist = Math.calculateDistance(char, food)
	if dist > EAT_DISTANCE then
		return false
	end

	return true
end

--/ /-----------------------------------------------/ /--

function FS.init(self: FS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self.eat,
			Debounce = 0.05,
		},
	})
end

function FS.eat(_: FS, player: Player, food: Model): boolean
	if not validateFood(player, food) then
		return false
	end

	local config = Items[food.Name]
	if not config or not config.Eatable then
		log:warn(`Missing main config or "Eatable" config of "{food.Name}" food!`)
		return false
	end

	local isCookable = food:HasTag(Tags.Cookable)
	local cooked = isCookable and (food:GetAttribute("Cooked") or false) or true

	if not isCookable then
		config = config.Eatable.IfCooked
	else
		config = cooked and config.Eatable.IfCooked or config.Eatable.IfNotCooked
	end
	if not config then
		log:warn(`Missing "Eatable" config of "{food.Name}" for Cooked state - {cooked}!`)
		return false
	end

	if food:HasTag(Tags.Mushroom) then
		Signals.Achievement.Progress:Fire(player, "EatMushroom", 1)
		Signals.Quest.Progress:Fire(player, "EatMushroom", 1)
	end

	Signals.Food.Eated:Fire(player, {
		Name = food.Name,
		Cooked = cooked,
		Food = config.Food or 0,
		Poison = config.Poison or 0,
	})

	food:Destroy()

	return true
end

return Service(script.Name, FS) :: FS
