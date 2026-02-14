local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local FishingUtils = require(ReplicatedStorage.Shared.Utils.Game.FishingUtils)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local LootService = require(ServerScriptService.Server.Services.Core.LootService)
local Randomizer = require(ReplicatedStorage.Shared.Modules.Randomizer)
local RodUtils = require(ReplicatedStorage.Shared.Utils.RodUtils)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Signals = require(ServerScriptService.Server.Data.Signals)

local log = Logger.new(script.Name)

local FishingSession = {}
FishingSession.__index = FishingSession

export type FishingDropTable = { [string]: number } -- { Fish = 0.45, Boot = 0.2, RareFish = 0.05 }

export type FishingSession = typeof(FishingSession) & {
	player: Player,
	rod: Tool,
	lake: BasePart,
	state: string,
	floatCFrame: CFrame,

	chosenDrop: Model?,
	chosenDropName: string?,
	chosenDropChance: number?,
	hookTime: number,
	timeoutConn: RBXScriptConnection?,

	Completed: Signal.Signal<BasePart, string>,
	Started: Signal.Signal<number>,
	Canceled: Signal.Signal<>,
}

--/ /-----------------------------------------------/ /--

function FishingSession.constructor(self: FishingSession, player: Player, rod: Tool)
	self.player = player
	self.rod = rod
	self.floatCFrame = rod:GetPivot() -- fallback

	self.state = "Waiting"

	self.Completed = Signal.new()
	self.Started = Signal.new()
	self.Canceled = Signal.new()
end

function FishingSession.new(player: Player, rod: Tool, lake: BasePart)
	local self = setmetatable({}, FishingSession)
	FishingSession.constructor(self, player, rod)

	self.lake = lake
	self.floatCFrame = lake.CFrame

	self.chosenDrop = nil
	self.chosenDropName = nil
	self.chosenDropChance = nil
	self.hookTime = 0
	self.timeoutConn = nil

	return self :: FishingSession
end

function FishingSession.from(player: Player, rod: Tool, item: Model)
	local self = setmetatable({}, FishingSession)
	FishingSession.constructor(self, player, rod)

	self.chosenDrop = item
	self.chosenDropChance = math.random(0.3, 0.7)

	return self :: FishingSession
end

--/ /-----------------------------------------------/ /--

function FishingSession.updateFloatCFrame(self: FishingSession, cframe: CFrame)
	self.floatCFrame = cframe
end

--/ /-----------------------------------------------/ /--

function FishingSession.startup(self: FishingSession, dropTable: FishingDropTable, rodLuck: number)
	local drop = Randomizer.fetchRandom(dropTable, rodLuck)
	if drop then
		self.chosenDropName = drop
		self.chosenDropChance = dropTable[drop]
	else
		log:warn(`No one drop fetched from "{self.lake.Name}"!`)

		self:cancel()
		return
	end

	self.hookTime = tick() + math.random(2, 5)

	self.timeoutConn = RunService.Heartbeat:Connect(function()
		if tick() >= self.hookTime then
			self:triggerHook()
		end
	end)
end

--/ /-----------------------------------------------/ /--

function FishingSession.triggerHook(self: FishingSession)
	if self.state ~= "Waiting" then
		return
	end
	self.state = "Hooked"

	if self.timeoutConn then
		self.timeoutConn:Disconnect()
		self.timeoutConn = nil
	end

	self.Started:Fire(self.chosenDropChance or 0)
end

--/ /-----------------------------------------------/ /--

function FishingSession.complete(self: FishingSession)
	if self.state == "Completed" or self.state == "Canceled" then
		return
	end
	self.state = "Completed"

	if self.timeoutConn then
		self.timeoutConn:Disconnect()
		self.timeoutConn = nil
	end

	-- Здесь создаём и запускаем предмет
	if self.chosenDrop then
		FishingUtils.launchItem(self.chosenDrop, self.player)
	elseif self.chosenDropName then
		local rodLevel = RodUtils.getLevel(self.rod)

		for _ = 1, rodLevel do
			local item = LootService:spawn(self.chosenDropName, self.floatCFrame)
			FishingUtils.launchItem(item, self.player)
		end
	end

	self.Completed:Fire(self.lake, self.chosenDropName :: string)

	Signals.Fishing.Completed:Fire(self.player, self.rod, {
		Name = self.chosenDropName,
		Chance = self.chosenDropChance,
	})
end

--/ /-----------------------------------------------/ /--

function FishingSession.cancel(self: FishingSession)
	if self.state == "Completed" or self.state == "Canceled" then
		return
	end
	self.state = "Canceled"

	if self.timeoutConn then
		self.timeoutConn:Disconnect()
		self.timeoutConn = nil
	end

	self.Canceled:Fire()
end

return table.freeze(FishingSession) :: FishingSession
