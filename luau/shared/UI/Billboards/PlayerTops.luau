local ReplicatedStorage = game:GetService("ReplicatedStorage")
local BaseBillboard = require(script.Parent.BaseBillboard)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)

local PlayerTops = setmetatable({}, BaseBillboard)
PlayerTops.__index = PlayerTops

export type PlayerTops = typeof(PlayerTops) & BaseBillboard.BaseBillboard & {
	tops: Frame,
}

function PlayerTops.new(): PlayerTops
	local self = setmetatable({}, PlayerTops) :: PlayerTops
	BaseBillboard.constructor(self, script.Name)
	self.tops = self.gui:FindFirstChildOfClass("Frame")
	return self :: PlayerTops
end

function PlayerTops.configure(self: PlayerTops)
	for _, top in ipairs(self.tops:GetChildren()) do
		self:updateTop(top.Name, 0)
	end
end

function PlayerTops.updateTop(self: PlayerTops, key: string, value: number | string)
	if value == nil then
		return
	end

	local top = self.tops:FindFirstChild(key)
	if not top then
		return
	end

	if top:GetAttribute("HideIfZero") then
		top.Visible = typeof(value) == "number" and value > 0 or false
	end

	local counter = top:FindFirstChildOfClass("TextLabel")
	local formatted = typeof(value) == "string" and value or Formatting.abbreviate(value :: number)
	if counter then
		counter.Text = `{formatted}`
	end
end

function PlayerTops.getTopFrames(self: PlayerTops): { Frame }
	local frames: { Frame } = {}
	for _, child in ipairs(self.tops:GetChildren()) do
		if child:IsA("Frame") then
			table.insert(frames, child)
		end
	end
	return frames
end

return table.freeze(PlayerTops) :: PlayerTops
