local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AdminUtils = require(ReplicatedStorage.Shared.Utils.AdminUtils)
local Math = require(ReplicatedStorage.Shared.Modules.Math)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local ReserveManager = require(script.Parent.ReserveManager)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)
local ToolUtils = require(ReplicatedStorage.Shared.Utils.ToolUtils)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local items = workspace.Game.Runtime.Items
local reserved = ReplicatedStorage.Runtime.Reserved

local templater = Templater.new(ReplicatedStorage.Assets.Items.Tools, true)

local TS = {}
TS._tools = {} :: { [Player]: { [string]: Tool } }
TS._characterCleanups = {} :: { [Player]: { () -> () } }

export type TS = typeof(TS) & {
	networker: Networker.Server,
}

local ADMIN_STARTER_TOOLS = { "AngelAxe", "AngelRod", "AngelMagnet" }
local STARTER_TOOLS = { "AngelRod" }

--/ /-----------------------------------------------/ /--

local function add(player: Player, tool: Tool)
	TS._tools[player] = TS._tools[player] or {}
	TS._tools[player][tool.Name] = tool
end

local function remove(player: Player, tool: Tool)
	local tools = TS._tools[player]
	if tools then
		tools[tool.Name] = nil
	end
end

local function inCharacterOf(player: Player, tool: Tool): boolean
	return Players:GetPlayerFromCharacter(tool.Parent) == player
end

local function inBackpackOf(player: Player, tool: Tool): boolean
	local bp = player:FindFirstChild("Backpack")
	if not bp then
		return false
	end

	return tool.Parent == bp
end

--/ /-----------------------------------------------/ /--

local function prepareToolToDrop(tool: Tool)
	Utils.setCanCollide(tool, true)
	Tagger.addTags(tool, Tags.DroppedTool, Tags.Highlightable, Tags.Draggable, Tags.Storable, Tags.Magnetable)
end

local function prepareToolToPickup(tool: Tool)
	Utils.setAnchored(tool, false)
	Utils.setCanCollide(tool, false)
end

--/ /-----------------------------------------------/ /--

local function dropToWorld(player: Player, tool: Tool)
	prepareToolToDrop(tool)

	local char = player.Character
	local cframe = char and Math.getForwardCFrame(char) or tool:GetPivot()

	tool.Parent = items
	tool:PivotTo(cframe)
end

local function putInBackpack(player: Player, tool: Tool)
	prepareToolToPickup(tool)

	local backpack = player:WaitForChild("Backpack")
	tool.Parent = backpack
end

local function getSimilarToolsByType(player: Player, originTool: Tool): { Tool }
	local originType = ToolUtils.getType(originTool)
	local otherTools = ToolUtils.extractAllTools(player)

	local similarTools: { Tool } = {}
	for _, tool in ipairs(otherTools) do
		if ToolUtils.getType(tool) == originType then
			table.insert(similarTools, tool)
		end
	end

	return similarTools
end

--/ /-----------------------------------------------/ /--

local function hookTool(player: Player, tool: Tool): RBXScriptConnection
	return tool:GetPropertyChangedSignal("Parent"):Connect(function()
		local parent = tool.Parent
		if parent == player.Character then
			Utils.setNetworkOwner(tool, player) -- экипирован
		elseif parent == player.Backpack then
			Utils.setNetworkOwner(tool, nil) -- лежит в инвентаре
		else
			Utils.setNetworkOwner(tool) -- в мире, в руках другого, где угодно
		end
	end)
end

--/ /-----------------------------------------------/ /--

function TS.init(self: TS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self.drop,
		},
		{
			Handler = self.pickup,
		},
	})

	Observers.observePlayer(function(player)
		self._characterCleanups[player] = {}

		task.defer(function()
			if player.Character or player.CharacterAdded:Wait() then
				local starterTools = AdminUtils.isAdmin(player) and ADMIN_STARTER_TOOLS or STARTER_TOOLS
				for _, toolName in ipairs(starterTools) do
					self:give(player, toolName)
				end
			end
		end)

		return function()
			self:_runCleanup(player)
			self:_dropReserved(player)
			self._characterCleanups[player] = nil
		end
	end)

	Observers.observeCharacter(function(player, character)
		local hum = character:FindFirstChild("Humanoid")
		if hum then
			self:_addCleanup(
				player,
				Observers.observeProperty(hum, "Health", function(hp)
					if hp <= 0 then
						self:_reserve(player)
					end
				end)
			)
		end

		self:_returnReserved(player)

		return function()
			self:_runCleanup(player)
		end
	end)

	Observers.observePlayer(function(player)
		local backpack = player:WaitForChild("Backpack")

		return Observers.observeChildren(backpack, function(inst)
			local scope = Scope.new()
			if inst:IsA("Tool") then
				scope:add(hookTool(player, inst))
			end

			return function()
				scope:cleanup()
			end
		end)
	end)
end

--/ /-----------------------------------------------/ /--

function TS.give(_: TS, player: Player, name: string)
	local tool = templater:clone(name)
	if not tool then
		return
	end

	add(player, tool)
	putInBackpack(player, tool)
end

function TS.pickup(self: TS, player: Player, tool: Tool)
	if not tool:IsA("Tool") then
		return
	end
	if Players:GetPlayerFromCharacter(tool.Parent) then
		return
	end

	-- drop tools similary by type
	local similarTools = getSimilarToolsByType(player, tool)
	if #similarTools > 0 then
		for _, t in ipairs(similarTools) do
			self:dropExist(player, t)
		end
	end

	add(player, tool)
	putInBackpack(player, tool)
end

--/ /-----------------------------------------------/ /--

function TS.drop(self: TS, player: Player, toolName: string)
	local tools = self._tools[player]
	if not tools then
		return
	end

	local tool = tools[toolName]
	if not tool then
		return
	end

	remove(player, tool)
	dropToWorld(player, tool)
end

function TS.dropExist(_: TS, player: Player, tool: Tool)
	if not inCharacterOf(player, tool) and not inBackpackOf(player, tool) then
		return
	end

	remove(player, tool)
	dropToWorld(player, tool)
end

function TS.dropAll(self: TS, player: Player)
	local tools = self._tools[player]
	if not tools then
		return
	end

	for _, tool in pairs(tools) do
		dropToWorld(player, tool)
	end

	self._tools[player] = {}
end

--/ /-----------------------------------------------/ /--

function TS._reserve(_: TS, player: Player)
	local list = ReserveManager:reserveAll(player)
	for _, tool in ipairs(list) do
		tool.Parent = reserved
	end
end

function TS._returnReserved(_: TS, player: Player)
	local backpack = player:WaitForChild("Backpack")
	for _, tool in ipairs(ReserveManager:popAll(player)) do
		tool.Parent = backpack
	end
end

function TS._dropReserved(_: TS, player: Player)
	for _, tool in ipairs(ReserveManager:popAll(player)) do
		dropToWorld(player, tool)
	end
end

--/ /-----------------------------------------------/ /--

function TS._runCleanup(self: TS, player: Player)
	local list = self._characterCleanups[player]
	if not list then
		return
	end

	for _, fn in ipairs(list) do
		fn()
	end
	self._characterCleanups[player] = {}
end

function TS._addCleanup(self: TS, player: Player, cleanup: () -> ())
	if not self._characterCleanups[player] then
		return
	end
	table.insert(self._characterCleanups[player], cleanup)
end

return Service(script.Name, TS) :: TS
