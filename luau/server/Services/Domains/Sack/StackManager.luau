local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Math = require(ReplicatedStorage.Shared.Modules.Math)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local stacks: { [Player]: Stack } = {}
local lastHRP: { [Player]: CFrame } = {}
local guarded: { [Player]: boolean } = {}
local cleaning: { [Player]: boolean } = {}

local worldSource = workspace.Game.Runtime.Items :: Folder

local StackManager = {}

type StackItem = {
	Model: Model,
	Height: number,
	Weld: WeldConstraint?,
}

type Stack = {
	Items: { StackItem },
	NextY: number, -- кумулятивная высота стопки (с учётом отступов)
}

export type StackManager = typeof(StackManager) & {}

local STORED_SCALE = 0.5
local STACK_SPACING = 0
local BACK_DISTANCE = 1
local SAFE_DROP_BACK = -5
local FALLBACK_DROP_HEIGHT = 5

--/ /-----------------------------------------------/ /--

local function scaleModel(model: Model, factor: number)
	model:ScaleTo(model:GetScale() * factor)
end

--/ /-----------------------------------------------/ /--

local function ensureStack(player: Player): Stack
	local stack = stacks[player]
	if not stack then
		stack = {
			Items = {},
			NextY = 0,
		}
		stacks[player] = stack
	end
	return stack
end

local function updateLastHRP(player: Player, hrp: BasePart)
	lastHRP[player] = hrp.CFrame
end

local function setParentSafe(model: Model, parent: Instance?)
	if not parent then
		return
	end
	if not model:IsDescendantOf(game) then
		return
	end
	if model.Parent ~= parent then
		model.Parent = parent
	end
end

--/ /-----------------------------------------------/ /--

local function createWeldConstraint(part0: BasePart, part1: BasePart): WeldConstraint
	local weld = Instance.new("WeldConstraint")
	weld.Part0 = part0
	weld.Part1 = part1
	weld.Parent = part0
	return weld
end

local function unweld(node: StackItem)
	if node.Weld and node.Weld.Parent then
		node.Weld:Destroy()
	end
	node.Weld = nil
end

--/ /-----------------------------------------------/ /--

local function applyCarryState(model: Model)
	scaleModel(model, STORED_SCALE)
	Utils.setAnchored(model, false)
	Utils.setCanCollide(model, false)
	Scanner.togglePrompts(model, false)
	Tagger.addTags(model, Tags.Stored)

	local hum = model:FindFirstChild("Humanoid") :: Humanoid?
	if hum then
		hum.PlatformStand = true
	end
end

local function restoreWorldState(model: Model)
	scaleModel(model, 2)
	Utils.setAnchored(model, false)
	Utils.setCanCollide(model, true)
	Scanner.togglePrompts(model, true)
	Tagger.removeTags(model, Tags.Stored)

	local hum = model:FindFirstChild("Humanoid") :: Humanoid?
	if hum then
		hum.PlatformStand = false
	end
end

--/ /-----------------------------------------------/ /--

local function buildNodeTransform(node: StackItem, hrp: BasePart, yCursor: number): (CFrame, number)
	local half = node.Height / 2
	local y = yCursor + half
	local nextY = yCursor + node.Height + STACK_SPACING
	local cframe = hrp.CFrame * CFrame.new(0, y, BACK_DISTANCE)
	return cframe, nextY
end

local function addNodeToStack(stack: Stack, model: Model): StackItem
	local node: StackItem = {
		Model = model,
		Height = Math.getModelHeight(model),
		Weld = nil,
		Scaled = false,
	}
	table.insert(stack.Items, node)
	return node
end

local function dropNode(player: Player, node: StackItem, around: boolean, forceFallback: boolean)
	local character = player.Character
	if not forceFallback and character then
		local cf: CFrame
		if around then
			cf = Math.getAroundCFrame(character)
		else
			cf = Math.getForwardCFrame(character)
		end

		if node.Model.PrimaryPart then
			node.Model:PivotTo(cf)
		end

		local hrp = Scanner.getHRP(player)
		if hrp then
			updateLastHRP(player, hrp)
		end
	else
		local base = lastHRP[player]
		local dropCf: CFrame
		if base then
			dropCf = base * CFrame.new(0, 0, SAFE_DROP_BACK)
		else
			dropCf = CFrame.new(0, FALLBACK_DROP_HEIGHT, 0)
		end

		if node.Model.PrimaryPart then
			node.Model:PivotTo(dropCf)
		end
	end
end

local function releaseNode(player: Player, node: StackItem, around: boolean, forceFallback: boolean?)
	unweld(node)
	setParentSafe(node.Model, worldSource)
	restoreWorldState(node.Model)
	dropNode(player, node, around, forceFallback == true)
end

--/ /-----------------------------------------------/ /--

local function attachGuardsInternal(player: Player, character: Model)
	if guarded[player] then
		return
	end
	guarded[player] = true

	local humanoid = character:FindFirstChildOfClass("Humanoid")
	if humanoid then
		humanoid.Died:Once(function()
			returnAll(player)
		end)
	end

	character.Destroying:Once(function()
		returnAll(player)
	end)

	player.CharacterRemoving:Once(function()
		returnAll(player)
	end)
end

local function attachGuardsOnce(player: Player)
	local character = player.Character
	if not character then
		return
	end
	attachGuardsInternal(player, character)
end

--/ /-----------------------------------------------/ /--

function arrangeSingleNode(stack: Stack, node: StackItem, hrp: BasePart, player: Player)
	local primary = node.Model.PrimaryPart
	if not primary then
		return
	end

	local cframe, nextY = buildNodeTransform(node, hrp, stack.NextY)
	node.Model:PivotTo(cframe)
	stack.NextY = nextY

	if not node.Weld then
		node.Weld = createWeldConstraint(primary, hrp)
	end

	updateLastHRP(player, hrp)
end

function returnAll(player: Player)
	if cleaning[player] then
		return
	end
	cleaning[player] = true

	local stack = stacks[player]
	if stack then
		for _, node in ipairs(stack.Items) do
			releaseNode(player, node, true, true)
		end
		table.clear(stack.Items)
		stack.NextY = 0
	end

	cleaning[player] = nil
end

--/ /-----------------------------------------------/ /--

function StackManager.add(_: StackManager, player: Player, item: Model): boolean
	if not item.PrimaryPart then
		return false
	end

	local hrp = Scanner.getHRP(player, true)
	if not hrp then
		return false
	end

	local stack = ensureStack(player)
	attachGuardsOnce(player)

	applyCarryState(item)
	local node = addNodeToStack(stack, item)

	arrangeSingleNode(stack, node, hrp, player)
	return true
end

function StackManager.remove(_: StackManager, player: Player): Model?
	local stack = stacks[player]
	if not stack or #stack.Items == 0 then
		return nil
	end

	local node = table.remove(stack.Items) :: StackItem
	stack.NextY = math.max(0, stack.NextY - (node.Height + STACK_SPACING))

	releaseNode(player, node, false)
	if #stack.Items == 0 then
		stack.NextY = 0
	end

	return node.Model
end

function StackManager.clear(_: StackManager, player: Player): ()
	returnAll(player)
end

return table.freeze(StackManager)
