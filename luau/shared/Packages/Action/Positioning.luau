local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

if RunService:IsServer() then
	return {} :: Positioning
end

local Constants = require(script.Parent.Data.Constants)
local InputCategorizer = require(script.Parent.InputCategorizer)
local InputCategory = require(script.Parent.Data.InputCategory)

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui") :: PlayerGui

local assets = ReplicatedStorage:FindFirstChild("Assets")
local actionGui = assets:FindFirstChild("UI"):FindFirstChild("ActionInstances"):FindFirstChild("ActionGui") :: Frame

local Positioning = {}

export type Positioning = typeof(Positioning)

function Positioning.update()
	local touchControlsEnabled = playerGui:FindFirstChild("TouchGui") ~= nil
	local minScreenSize = math.min(actionGui.AbsoluteSize.X, actionGui.AbsoluteSize.Y)
	local isSmallScreen = minScreenSize < 500

	local verticalPadding = Constants.VERTICAL_PADDING
	if touchControlsEnabled and InputCategorizer:getLastInputCategory() == InputCategory.Touch then
		verticalPadding += (isSmallScreen and 70 or 210)
	end

	local listFrame = actionGui:WaitForChild("ListFrame") :: Frame
	local uiScale = listFrame:WaitForChild("UIScale") :: UIScale
	uiScale.Scale = (isSmallScreen and 0.85 or 1)

	listFrame.Position = UDim2.new(1, -Constants.HORIZONTAL_PADDING, 1, -verticalPadding)
end

function Positioning.initialize()
	playerGui.ChildAdded:Connect(function(child)
		if child.Name == "TouchGui" then
			Positioning.update()
		end
	end)
	playerGui.ChildRemoved:Connect(function(child)
		if child.Name == "TouchGui" then
			Positioning.update()
		end
	end)

	actionGui:GetPropertyChangedSignal("AbsoluteSize"):Connect(Positioning.update)
	InputCategorizer.LastInputCategoryChanged:Connect(Positioning.update)

	actionGui.Parent = playerGui
	Positioning.update()
end

return table.freeze(Positioning)
