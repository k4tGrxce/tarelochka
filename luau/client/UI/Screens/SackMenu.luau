local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseScreen = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BaseScreen)
local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local Images = require(ReplicatedStorage.Shared.Data.Images)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local SackConfigs = require(ReplicatedStorage.Shared.Configs.SackConfigs)
local SackService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.Sack.SackService)

local storedItems: number = 0
local sackId: string? = nil
local sackConfig: SackConfigs.SackConfig? = nil

local SM = setmetatable({}, BaseScreen)
SM.__index = SM

export type SM = typeof(SM) & BaseScreen.BaseScreen & {
	counter: TextLabel,
	icon: ImageLabel,
	fireable: TextLabel,
}

function SM.init(self: SM)
	BaseScreen.constructor(self, script.Name)
	self.counter = self.gui:FindFirstChild("Counter", true)
	self.icon = self.gui:FindFirstChild("Icon", true)
	self.fireable = self.gui:FindFirstChild("Fireable", true)
end

function SM.start(self: SM)
	local function updateSack(id)
		sackId = id
		sackConfig = SackConfigs[id]

		self:_updateSack()
		self:_updateCounter()
		self:_updateFireable()
	end

	local function updateItems(stored)
		storedItems = stored
		self:_updateCounter()
	end

	SackService.ItemsChanged:Connect(updateItems)
	SackService.SackChanged:Connect(updateSack)

	updateSack(SackService:getSackId())
	updateItems(SackService:getStoredCount())
end

--/ /-----------------------------------------------/ /--

function SM._updateCounter(self: SM)
	local capacity = sackConfig and sackConfig.Capacity or 0
	self.counter.Text = `{Formatting.commaFormat(storedItems or 0)}/{Formatting.commaFormat(capacity)}`
end

function SM._updateSack(self: SM)
	local itemConfig = sackId and Items[sackId]
	self.icon.Image = itemConfig and itemConfig.Image or Images.Sacks.Unknown
end

function SM._updateFireable(self: SM)
	local visible = sackConfig and sackConfig.Fireable or false
	self.fireable.Visible = visible
end

return SM :: SM
