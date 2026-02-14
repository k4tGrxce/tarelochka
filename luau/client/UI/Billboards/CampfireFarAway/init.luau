local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseBillboard = require(ReplicatedStorage.Shared.UI.Billboards.BaseBillboard)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local CampfireFarAway = setmetatable({}, BaseBillboard)
CampfireFarAway.__index = CampfireFarAway

export type CampfireFarAway = typeof(CampfireFarAway) & BaseBillboard.BaseBillboard & {
	canvas: CanvasGroup,
}

function CampfireFarAway.new(): CampfireFarAway
	local self = setmetatable({}, CampfireFarAway) :: CampfireFarAway
	BaseBillboard.constructor(self, script.Name)
	self.canvas = self.gui:FindFirstChildOfClass("CanvasGroup")
	return self
end

--/ /-----------------------------------------------/ /--

function CampfireFarAway.show(self: CampfireFarAway)
	Tween.tween(self.canvas, { GroupTransparency = 0 })
end

function CampfireFarAway.hide(self: CampfireFarAway)
	Tween.tween(self.canvas, { GroupTransparency = 1 })
end
return CampfireFarAway :: CampfireFarAway
