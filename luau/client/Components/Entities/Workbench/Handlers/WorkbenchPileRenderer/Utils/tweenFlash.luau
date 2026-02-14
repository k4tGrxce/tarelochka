local Debris = game:GetService("Debris")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Creator = require(ReplicatedStorage.Shared.Modules.Creator)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local DURATION = 0.5

local function tweenFlash(target: Instance)
	local highlight = Creator.createHighlight(target, {
		FillTransparency = 1,
		OutlineTransparency = 1,
	})

	Tween.popup(highlight, "FillTransparency", highlight.FillTransparency, 0.5, {
		time = DURATION / 2,
	}, {
		time = DURATION / 2,
	})

	Debris:AddItem(highlight, DURATION)
end

return tweenFlash
