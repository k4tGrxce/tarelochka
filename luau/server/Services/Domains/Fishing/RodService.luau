local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Creator = require(ReplicatedStorage.Shared.Modules.Creator)
local FishingSession = require(script.Parent.FishingSession)
local LakeConfigs = require(ReplicatedStorage.Shared.Configs.LakeConfigs)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Rods = require(ReplicatedStorage.Shared.Data.Tools.Rods)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local log = Logger.new(script.Name)

local RS = {}
RS.sessions = {} :: { [Player]: FishingSession.FishingSession }
RS.floatCFrame = {} :: { [Player]: CFrame }
RS.hookedItems = {} :: { [Player]: Model }
RS.grabedItems = {} :: { [Model]: WeldConstraint }

export type RS = typeof(RS) & {
	networker: Networker.Server,
}

--/ /-----------------------------------------------/ /--

local function findCatchableItemsInRadius(center: Vector3, radius: number): { Model }
	local partsInRegion = workspace:GetPartBoundsInRadius(center, radius)
	local catchableItems: { Model } = {}

	for _, part in ipairs(partsInRegion) do
		local model = part:FindFirstAncestorOfClass("Model")
		if model and model:HasTag(Tags.Catchable) then
			table.insert(catchableItems, model)
		end
	end

	return catchableItems
end

--/ /-----------------------------------------------/ /--

local function validateRod(rod: Tool): (boolean, string?)
	local rodConfig = Rods[rod.Name]
	if not rodConfig then
		return false, `Rod config not found for "{rod.Name}"`
	end
	return true, rodConfig
end

local function validateLake(lake: BasePart): (boolean, string?)
	local config = LakeConfigs[lake.Name]
	if not config then
		return false, `Lake config not found for "{lake.Name}"`
	end
	return true, config
end

--/ /-----------------------------------------------/ /--

local function validateModel(player: Player, model: Model): boolean
	if Tagger.hasAny(model, Tags.Stored, Tags.Welded, Tags.Dragged, Tags.Magneted) then
		return false
	end
	if model:FindFirstAncestor(player.Name) then
		return false
	end

	return true
end

local function validateCatch(player: Player, model: Model): boolean
	if not model:HasTag(Tags.Catchable) then
		return false
	end
	if not validateModel(player, model) then
		return false
	end

	return true
end

local function validateGrab(player: Player, model: Model): boolean
	if not model:HasTag(Tags.Draggable) then
		return false
	end
	if not validateModel(player, model) then
		return false
	end

	return true
end

--/ /-----------------------------------------------/ /--

function RS.init(self: RS)
	self.networker = Networker.Server.new(script.Name, self, {
		{ Handler = self.hookAttempt },
		{ Handler = self.cancelHook },
		{ Handler = self.completeFishing },
		{ Handler = self.assignFloatCFrame },
	})

	Observers.observePlayer(function(player)
		return function()
			self:stopFishing(player)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function RS.validateFishing(self: RS, player: Player, rod: Tool, lake: BasePart): (boolean, string?)
	if self.sessions[player] then
		return false, "Already fishing"
	end

	local rodValid, rodResult = validateRod(rod)
	if not rodValid then
		return false, rodResult
	end

	local lakeValid, lakeResult = validateLake(lake)
	if not lakeValid then
		return false, lakeResult
	end

	if rodResult.Tier < lakeResult.Tier then
		return false, `Rod tier too low for lake "{lake.Name}"`
	end

	return true, nil
end

function RS.validateFishingWithoutLake(self: RS, player: Player, rod: Tool): (boolean, string?)
	if self.sessions[player] then
		return false, "Already fishing"
	end

	local rodValid, rodResult = validateRod(rod)
	if not rodValid then
		return false, rodResult
	end

	return true, nil
end

--/ /-----------------------------------------------/ /--

function RS.bindSessionEvents(self: RS, player: Player, session: FishingSession.FishingSession): Scope.Scope
	local scope = Scope.new()
	scope:add(session.Started:Once(function(chance)
		self.networker:fire(player, "startFishingMinigame", chance)
	end))

	scope:add(session.Canceled:Once(function()
		self.networker:fire(player, "cancelFishingMinigame")
		scope:cleanup()
	end))

	scope:add(session.Completed:Once(function(lake, itemName)
		self.networker:fireAll("_onFishingCompleted", lake, itemName)
		scope:cleanup()
	end))

	return scope
end

function RS.completeFishing(self: RS, player: Player)
	local session = self.sessions[player]
	if session then
		session:complete()
		self.sessions[player] = nil
	end
end

function RS.startFishing(self: RS, player: Player, rod: Tool, lake: BasePart): boolean
	local ok, err = self:validateFishing(player, rod, lake)
	if not ok then
		if err then
			log:warn(err)
		end
		return false
	end

	local rodConfig = Rods[rod.Name]
	local lakeConfig = LakeConfigs[lake.Name]

	local session = FishingSession.new(player, rod, lake)
	self.sessions[player] = session
	self:bindSessionEvents(player, session)

	session:startup(lakeConfig.ItemChances, rodConfig.Luck)

	return true
end

function RS.startFishingItem(self: RS, player: Player, rod: Tool, item: Model): boolean
	local ok, err = self:validateFishingWithoutLake(player, rod)
	if not ok then
		if err then
			log:warn(err)
		end
		return false
	end

	local session = FishingSession.from(player, rod, item)
	self.sessions[player] = session
	self:bindSessionEvents(player, session)

	session:triggerHook()

	return true
end

function RS.stopFishing(self: RS, player: Player)
	if self.sessions[player] then
		self.sessions[player]:cancel()
		self.sessions[player] = nil
	end

	self.floatCFrame[player] = nil
end

--/ /-----------------------------------------------/ /--

function RS.grabItem(self: RS, player: Player, rod: Tool, item: Model): boolean
	if self.hookedItems[player] then
		return false
	end
	if self.grabedItems[item] then
		return false
	end
	if item:HasTag(Tags.Welded) or item:HasTag(Tags.Dragged) or item:HasTag(Tags.Magneted) then
		return false
	end

	local float = rod:FindFirstChild("Float", true) :: Model?
	if not float then
		log:warn(`Float not found in "{rod.Name}"!`)
		return false
	end

	Utils.setCanCollide(item, false)
	Utils.setAnchored(item, false, true)
	Utils.setNetworkOwner(item, player)

	local floatCFrame = float:GetPivot()
	item:PivotTo(floatCFrame)

	local weld = Creator.createWeld(float.PrimaryPart, item.PrimaryPart :: BasePart)
	self.grabedItems[item] = weld
	self.hookedItems[player] = item

	return true
end

function RS.releaseItem(self: RS, player: Player): boolean
	local item = self.hookedItems[player]
	if not item then
		return false
	end

	local weld = self.grabedItems[item]
	if not weld then
		return false
	end

	weld:Destroy()
	Utils.setCanCollide(item, true)

	self.hookedItems[player] = nil
	self.grabedItems[item] = nil

	local root = player.Character and player.Character.PrimaryPart
	if not root then
		return true
	end

	local part = item.PrimaryPart
	local dir = (root.Position - part.Position).Unit
	part.AssemblyLinearVelocity = dir * 40 + Vector3.new(0, 20, 0)

	return true
end

--/ /-----------------------------------------------/ /--

function RS.cancelHook(self: RS, player: Player)
	self:stopFishing(player)
	self:releaseItem(player)
end

function RS.hookAttempt(self: RS, player: Player, rod: Tool, hitPart: BasePart): (boolean, string?)
	if not player or not rod or rod.Parent ~= player.Character then
		return false
	end
	if not hitPart or not hitPart:IsA("BasePart") then
		return false
	end

	-- model
	local model = Scanner.getTopCarrier(hitPart)
	if model and model:IsA("Model") then
		if validateCatch(player, model) then
			return self:startFishingItem(player, rod, model), "Catch"
		end
		if validateGrab(player, model) then
			return self:grabItem(player, rod, model), "Item"
		end
	end

	-- water
	if not hitPart:HasTag(Tags.Water) then
		return false
	end

	local floatCFrame = self.floatCFrame[player]
	if floatCFrame then
		local catchable = findCatchableItemsInRadius(floatCFrame.Position, 30)[1]
		if catchable then
			return self:startFishingItem(player, rod, catchable), "Catch"
		end
	end

	return self:startFishing(player, rod, hitPart), "Water"
end

--/ /-----------------------------------------------/ /--

function RS.assignFloatCFrame(self: RS, player: Player, cframe: CFrame)
	self.floatCFrame[player] = cframe

	if self.sessions[player] then
		self.sessions[player]:updateFloatCFrame(cframe)
	end
end

return Service(script.Name, RS) :: RS
