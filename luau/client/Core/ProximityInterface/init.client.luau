local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local UserInputService = game:GetService("UserInputService")

local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local ProximityInterface = require(script:WaitForChild("ProximityInterface"))
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)

local player = Players.LocalPlayer
local reserved = ReplicatedStorage.Runtime.Reserved

local proximityInterfaces = {} :: { [ProximityInterface.PI]: true }

local GUI_FOLDER_NAME = "<ProximityInterfaces>"
local ENABLED_ON_MOBILE = true

--/ /-----------------------------------------------/ /--

local function getGuiFolder(): Folder
	local playerGui = player:WaitForChild("PlayerGui")
	local folder = playerGui:FindFirstChild(GUI_FOLDER_NAME)
	if folder then
		return folder
	end

	folder = Instance.new("Folder")
	folder.Name = GUI_FOLDER_NAME
	folder.Parent = playerGui
	return folder
end

local function onProximityAdded(prompt: ProximityPrompt)
	if prompt.Style == Enum.ProximityPromptStyle.Default then
		return
	end

	if not ENABLED_ON_MOBILE and UserInputService.TouchEnabled then
		-- only for PC/Gamepad
		prompt.Style = Enum.ProximityPromptStyle.Default
		return
	end

	local guiFolder = getGuiFolder()
	local interface = ProximityInterface.new(prompt)
	interface:setAdornee(prompt.Parent):hide()
	interface:setParent(guiFolder)

	prompt.Destroying:Once(function()
		proximityInterfaces[interface] = nil
		interface:destroy()
	end)

	proximityInterfaces[interface] = true
end

--/ /-----------------------------------------------/ /--

local function returnProximityInterfaces()
	local guiFolder = getGuiFolder()
	for interface in pairs(proximityInterfaces) do
		interface:setParent(guiFolder)
	end
end

local function reserveProximityInterfaces()
	for interface in pairs(proximityInterfaces) do
		interface:setParent(reserved)
	end
end

--/ /-----------------------------------------------/ /--

local function init()
	Observers.observeLocalCharacter(function(char)
		returnProximityInterfaces()

		local hum: Humanoid = char:WaitForChild("Humanoid")
		local scope = Scope.new()
		scope:add(hum.Died:Connect(function()
			reserveProximityInterfaces()
		end))

		return function()
			scope:cleanup()
		end
	end)

	Observers.observeDescendants(workspace, function(inst: Instance)
		if inst:IsA("ProximityPrompt") then
			onProximityAdded(inst)
		end
	end)
end

task.spawn(init)
