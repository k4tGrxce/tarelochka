local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Creator = require(ReplicatedStorage.Shared.Modules.Creator)
local Interval = require(ReplicatedStorage.Shared.Modules.Interval)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Magnets = require(ReplicatedStorage.Shared.Data.Tools.Magnets)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)
local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local log = Logger.new(script.Name)

local MS = {}
MS._magnetableModels = {} :: { [Model]: true }
MS._magnetedCount = {} :: { [Player]: number }
MS._activeAligns = {} :: { [Player]: { [Model]: AlignPosition } }

export type MS = typeof(MS) & {
	networker: Networker.Server,
}

local ATTACHMENT_NAME = "<Magneting>"
local ARRIVED_DISTANCE = 2
local CHECK_ARRIVALS_INTERVAL = 0.1

--/ /-----------------------------------------------/ /--

local function createAlignPosition(a0: Attachment, a1: Attachment): AlignPosition
	local ap = Instance.new("AlignPosition")
	ap.Name = "<Magneting>"
	ap.Mode = Enum.PositionAlignmentMode.TwoAttachment
	ap.ApplyAtCenterOfMass = true
	ap.Attachment0 = a0
	ap.Attachment1 = a1
	return ap
end

local function applyPower(ap: AlignPosition, power: number)
	ap.MaxForce = power * 10000
	ap.Responsiveness = power * 2
end

local function applyMagneting(hrp: BasePart, model: Model): AlignPosition?
	local a0 = Creator.createAttachment(model.PrimaryPart :: BasePart, { Name = ATTACHMENT_NAME })
	local a1 = hrp:FindFirstChildOfClass("Attachment")
	if not a0 or not a1 then
		return
	end

	local ap = createAlignPosition(a0, a1)
	ap.Parent = model.PrimaryPart

	Tagger.addTags(model, Tags.Magneted)
	Utils.setCollisionGroup(model, "Magneted")
	Utils.setAnchored(model, false)

	return ap
end

local function releaseModel(player: Player, model: Model, ap: AlignPosition, signal)
	local primary = model.PrimaryPart
	if primary then
		primary.AssemblyAngularVelocity = Vector3.zero
		primary.AssemblyLinearVelocity = Vector3.zero

		local att = primary:FindFirstChild(ATTACHMENT_NAME)
		if att then
			att:Destroy()
		end
	end

	model:RemoveTag(Tags.Magneted)
	ap:Destroy()
	Utils.setCollisionGroup(model, "Default")

	if signal then
		signal:Fire(player, model)
	end
end

--/ /-----------------------------------------------/ /--

local function shouldConsider(model: Model): boolean
	if not model.PrimaryPart then
		return false
	end
	if Tagger.hasAny(model, Tags.Welded, Tags.Dragged, Tags.Magneted, Tags.Stored) then
		return false
	end
	return true
end

--/ /-----------------------------------------------/ /--

function MS.init(self: MS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self.startMagneting,
		},
		{
			Handler = self.stopMagneting,
		},
	})
end

function MS.start(self: MS)
	Observers.observeTag(Tags.Magnetable, function(model)
		if not model:IsA("Model") then
			return
		end

		self._magnetableModels[model] = true

		return function()
			self._magnetableModels[model] = nil
		end
	end)

	Players.PlayerRemoving:Connect(function(player)
		self:stopMagneting(player)
	end)

	Interval.onHeartbeat(CHECK_ARRIVALS_INTERVAL, function()
		for player in pairs(self._activeAligns) do
			self:_checkArrivals(player)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function MS.startMagneting(self: MS, player: Player, magnet: Tool)
	if not player or not magnet then
		return
	end

	local config = Magnets[magnet.Name]
	if not config then
		log:warn(`Missing config of "{magnet.Name}" magnet!`)
		return
	end

	local hrp = Scanner.getHRP(player)
	if not hrp then
		return
	end

	local active = self:_getActiveAligns(player)
	local modelsInRadius = self:_getModelsInRadius(hrp.Position, config.Radius)

	local itemsLimit = config.ItemsLimit or 1
	local activeItems = 0

	for _, model in ipairs(modelsInRadius) do
		activeItems = self._magnetedCount[player] or 0
		if activeItems >= itemsLimit then
			return
		end

		if active[model] ~= nil then
			continue
		end

		local ap = applyMagneting(hrp, model)
		if ap then
			applyPower(ap, config.Power)

			active[model] = ap
			self._magnetedCount[player] = activeItems + 1

			Signals.Magnet.MagnetingStarted:Fire(player, model)
		end
	end
end

function MS._getModelsInRadius(self: MS, origin: Vector3, radius: number): { Model }
	local result = {}
	local temp = {} -- { {model = Model, dist = number}, ... }

	for model in pairs(self._magnetableModels) do
		if not shouldConsider(model) then
			continue
		end

		local modelPos = model:GetPivot().Position
		local dist = (origin - modelPos).Magnitude

		if dist > ARRIVED_DISTANCE and dist <= radius then
			temp[#temp + 1] = { model = model, dist = dist }
		end
	end

	-- сортируем по возрастанию дистанции
	table.sort(temp, function(a, b)
		return a.dist < b.dist
	end)

	-- в result кладём только модели (без dist)
	for i = 1, #temp do
		result[i] = temp[i].model
	end

	return result
end

function MS._getActiveAligns(self: MS, player: Player): { [Model]: AlignPosition }
	local active = self._activeAligns[player] or {}
	self._activeAligns[player] = active
	return active
end

--/ /-----------------------------------------------/ /--

function MS.stopMagneting(self: MS, player: Player)
	local active = self._activeAligns[player]
	if not active then
		return
	end

	for model, ap in pairs(active) do
		releaseModel(player, model, ap, Signals.Magnet.MagnetingStopped)
	end

	self._activeAligns[player] = nil
	self._magnetedCount[player] = nil
end

--/ /-----------------------------------------------/ /--

function MS._checkArrivals(self: MS, player: Player)
	local active = self._activeAligns[player]
	if not active then
		return
	end

	local hrp = Scanner.getHRP(player)
	if not hrp then
		return
	end

	local a1 = hrp:FindFirstChildOfClass("Attachment")
	if not a1 then
		return
	end

	local toRemove = {}
	for model, _ in pairs(active) do
		local primary = model.PrimaryPart
		if primary then
			local dist = (primary.Position - a1.WorldPosition).Magnitude
			if dist <= ARRIVED_DISTANCE then
				table.insert(toRemove, model)
			end
		end
	end

	for _, model in ipairs(toRemove) do
		local ap = active[model]
		active[model] = nil

		local count = self._magnetedCount[player] or 0
		self._magnetedCount[player] = math.max(count - 1, 0)

		releaseModel(player, model, ap, Signals.Magnet.Magneted)
	end
end

return Service(script.Name, MS) :: MS
