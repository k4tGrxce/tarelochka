local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local player = Players.LocalPlayer

local TO = {}
TO.tools = {} :: { [Tool]: true }

export type TO = typeof(TO) & {}

--/ /-----------------------------------------------/ /--

local function isOwnedByPlayer(newParent: Instance?): boolean
	if not newParent then
		return false
	end

	local backpack = player:FindFirstChild("Backpack")
	if newParent == backpack or newParent.ClassName == backpack.ClassName then
		return true
	end

	local character = player.Character
	if newParent == character then
		return true
	end

	return false
end

--/ /-----------------------------------------------/ /--

function TO.start(self: TO)
	Observers.observeLocalCharacter(function(character)
		local backpack = player:WaitForChild("Backpack")

		local bpCleanup = self:scan(backpack)
		local chCleanup = self:scan(character)

		return function()
			bpCleanup()
			chCleanup()
		end
	end)
end

--/ /-----------------------------------------------/ /--

function TO.scan(self: TO, container: Instance?): (() -> ())?
	if not container then
		return
	end

	local cleanup = Observers.observeChildren(container, function(inst)
		if inst:IsA("Tool") then
			self:_trackTool(inst)
		end
	end)

	return cleanup
end

function TO.getTools(self: TO): { Tool }
	local tools: { Tool } = {}
	for tool in pairs(self.tools) do
		table.insert(tools, tool)
	end
	return tools
end

--/ /-----------------------------------------------/ /--

function TO._trackTool(self: TO, tool: Tool)
	if self.tools[tool] ~= nil then
		return
	end

	self.tools[tool] = true
	Signals.Tool.Added:Fire(tool)

	local conn: RBXScriptConnection?
	conn = tool.AncestryChanged:Connect(function(_, newParent)
		task.defer(function()
			local hasTool = isOwnedByPlayer(newParent)
			local known = self.tools[tool]

			-- ❌ потеряли
			if known and not hasTool then
				self.tools[tool] = nil
				Signals.Tool.Removed:Fire(tool)

				if conn then
					conn:Disconnect()
				end
			end
		end)
	end)
end

return Service(script.Name, TO)
