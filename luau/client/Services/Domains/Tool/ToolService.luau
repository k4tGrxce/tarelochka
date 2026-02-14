local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local ToolUtils = require(ReplicatedStorage.Shared.Utils.ToolUtils)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local player = Players.LocalPlayer
local backpack = player:WaitForChild("Backpack")

local ToolService = {}

export type ToolService = typeof(ToolService) & {
	networker: Networker.Client,
}

function ToolService.init(self: ToolService)
	self.networker = Networker.Client.new(script.Name, self)
end

--/ /-----------------------------------------------/ /--

function ToolService.drop(self: ToolService, tool: Tool)
	self.networker:fire("drop", tool.Name)
end

function ToolService.pickup(self: ToolService, tool: Tool)
	self.networker:fire("pickup", tool)
end

--/ /-----------------------------------------------/ /--

function ToolService.toggleEquip(_: ToolService, tool: Tool)
	if not tool then
		return
	end

	local char = player.Character
	if not char or not Utils.isHumanoidAlive(player) then
		return
	end

	local equipped = ToolUtils.getEquippedTool(char)
	if equipped and equipped ~= tool then
		equipped.Parent = backpack
	end

	if ToolUtils.isEquipped(tool) then
		tool.Parent = backpack
	else
		tool.Parent = char
	end
end

return Service(script.Name, ToolService) :: ToolService
