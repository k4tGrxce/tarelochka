local BaseBillboard = require(script.Parent.BaseBillboard)

local PlayerName = setmetatable({}, BaseBillboard)
PlayerName.__index = PlayerName

export type PlayerName = typeof(PlayerName) & BaseBillboard.BaseBillboard & {
	label: TextLabel,
}

function PlayerName.new(): PlayerName
	local self = setmetatable({}, PlayerName) :: PlayerName
	BaseBillboard.constructor(self, script.Name)
	self.label = self.gui:FindFirstChildOfClass("TextLabel")
	return self :: PlayerName
end

function PlayerName.configure(self: PlayerName, userName: string)
	self.label.Text = `@{userName}`
end

return table.freeze(PlayerName) :: PlayerName
