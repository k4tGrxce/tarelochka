local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local log = Logger.new(script.Name)

local FoodUtils = {}

function FoodUtils.cook(food: Model)
	if not food or not food:HasTag(Tags.Cookable) then
		return
	end

	local config = Items[food.Name]
	if not config or not config.Cookable then
		log:warn(`Missing main config or "Cookable" config of "{food.Name}"!`)
		return
	end

	local alrCooked = food:GetAttribute("Cooked")
	if not alrCooked then
		local root = food.PrimaryPart
		if root then
			Tween.tween(root, { Color = config.Cookable.CookedColor })
		end

		food:SetAttribute("Cooked", true)
	end
end

return table.freeze(FoodUtils)
