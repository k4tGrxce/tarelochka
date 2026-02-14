local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseUI = require(ReplicatedStorage.Shared.UI.BaseUI)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

local BaseScreen = setmetatable({}, BaseUI)
BaseScreen.__index = BaseScreen

type BaseUI = BaseUI.BaseUI<ScreenGui>

export type BaseScreen = BaseUI & typeof(BaseScreen) & {
	gui: ScreenGui,
}

--/ /-----------------------------------------------/ /--

local function waitScreen(name: string): ScreenGui
	return playerGui:WaitForChild(name)
end

--/ /-----------------------------------------------/ /--

function BaseScreen.constructor(self: BaseScreen, name: string)
	BaseUI.constructor(self, waitScreen(name))
end

return table.freeze(BaseScreen) :: BaseScreen
