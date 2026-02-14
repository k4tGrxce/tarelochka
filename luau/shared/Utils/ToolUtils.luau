local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Table = require(ReplicatedStorage.Shared.Modules.Table)

local TU = {}

--/ /-----------------------------------------------/ /--

local function extractTools(source: Instance): { Tool }
	local tools: { Tool } = {}
	for _, tool in ipairs(source:GetDescendants()) do
		if tool:IsA("Tool") then
			table.insert(tools, tool)
		end
	end
	return tools
end

--/ /-----------------------------------------------/ /--

function TU.extractAllTools(player: Player): { Tool }
	local tools: { Tool } = {}

	local char = player.Character
	if char then
		Table.insert(tools, extractTools(char))
	end

	local backpack = player:FindFirstChild("Backpack")
	if backpack then
		Table.insert(tools, extractTools(backpack))
	end

	return tools
end

function TU.getType(tool: Tool): string
	return tool:GetAttribute("Type") :: string? or "Tool"
end

function TU.getEquippedTool(character: Model): Tool?
	for _, child in character:GetChildren() do
		if child:IsA("Tool") then
			return child
		end
	end
	return nil
end

function TU.isEquipped(tool: Tool?): boolean
	if not tool then
		return false
	end

	local parent = tool.Parent
	if not parent then
		return false
	end

	return parent:IsA("Model") and parent:FindFirstChildOfClass("Humanoid") ~= nil
end

return table.freeze(TU)
