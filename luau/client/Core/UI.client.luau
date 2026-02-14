local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterGui = game:GetService("StarterGui")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)

local log = Logger.new("🎨 UI")

local player = Players.LocalPlayer
local playerGui = player:WaitForChild("PlayerGui")

--/ /-----------------------------------------------/ /--

local function setup()
	StarterGui:SetCoreGuiEnabled(Enum.CoreGuiType.Backpack, false)
end

local function init()
	local starterGui: Folder? = ReplicatedStorage:FindFirstChild("Assets"):FindFirstChild("UI"):FindFirstChild("StarterGui")
	if not starterGui then
		return
	end

	for _, screen in ipairs(starterGui:GetChildren()) do
		if screen:IsA("ScreenGui") then
			screen.Parent = playerGui
		end
	end

	log:info("Successfully initialized! ✅")
end

--/ /-----------------------------------------------/ /--

task.spawn(setup)
task.spawn(init)
