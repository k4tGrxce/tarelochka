local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseBillboard = require(ReplicatedStorage.Shared.UI.Billboards.BaseBillboard)

local playerTagsMap: { [Player]: { [string]: {
	Gui: BaseBillboard.BaseBillboard,
	OnDestroy: () -> (),
} } } = {}

local TagManager = {}

--/ /-----------------------------------------------/ /--

local function getPlayerTags(player: Player): { [string]: BaseBillboard.BaseBillboard }
	local tags = playerTagsMap[player] or {}
	playerTagsMap[player] = tags
	return tags
end

--/ /-----------------------------------------------/ /--

function TagManager.overwrite(player: Player, key: string, gui: BaseBillboard.BaseBillboard, onDestroy: () -> ())
	local tags = getPlayerTags(player)
	local prev = tags[key]
	if prev then
		prev.Gui:destroy()
		prev.OnDestroy()
	end

	tags[key] = {
		Gui = gui,
		OnDestroy = onDestroy,
	}
end

function TagManager.delete(player: Player)
	local tags = getPlayerTags(player)
	for _, tag in pairs(tags) do
		tag.Gui:destroy()
		tag.OnDestroy()
	end
	playerTagsMap[player] = nil
end

return table.freeze(TagManager)
