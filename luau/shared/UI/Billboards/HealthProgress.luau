local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseBillboard = require(ReplicatedStorage.Shared.UI.Billboards.BaseBillboard)
local Colorator = require(ReplicatedStorage.Shared.Modules.Colorator)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local HP = setmetatable({}, BaseBillboard)
HP.__index = HP

export type HP = typeof(HP) & BaseBillboard.BaseBillboard & {
	bar: Frame,
}

function HP.new(): HP
	local self = setmetatable({}, HP) :: HP
	BaseBillboard.constructor(self, script.Name)
	self.bar = self:get("Bar")
	return self
end

--/ /-----------------------------------------------/ /--

function HP.updateHealth(self: HP, health: number, maxHealth: number)
	local p = math.clamp(health / maxHealth, 0, 1)
	local color = Colorator.performColor(p)

	Tween.tween(self.bar, {
		Size = UDim2.fromScale(p, self.bar.Size.Y.Scale),
		BackgroundColor3 = color,
	})
end

return HP :: HP
