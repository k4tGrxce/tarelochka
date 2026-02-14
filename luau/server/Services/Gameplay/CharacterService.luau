local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)
local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local CS = {}
CS.aliveTime = {} :: { [Model]: number }
CS._aliveTasks = {} :: { [Model]: thread }

export type CS = typeof(CS) & {}

local ALIVE_TIME_ATTR = "AliveTime"

local DEFAULT_WALK_SPEED = 32
local DEFAULT_MAX_HEALTH = 100
local START_HEALTH = 100

--/ /-----------------------------------------------/ /--

local function configureDefaults(hum: Humanoid)
	hum.WalkSpeed = DEFAULT_WALK_SPEED
	hum.MaxHealth = DEFAULT_MAX_HEALTH
	hum.Health = START_HEALTH
end

local function setCollisionGroup(char: Model)
	Scanner.forEachBasePart(char, function(part: BasePart)
		part.CollisionGroup = "Character"
	end)
end

--/ /-----------------------------------------------/ /--

local function observeAliveTime(player: Player, character: Model): () -> ()
	local oldAliveTime: number = 0
	return Observers.observeAttribute(character, ALIVE_TIME_ATTR, function(aliveTime)
		if math.abs(oldAliveTime - aliveTime) < 1 then
			return
		end
		oldAliveTime = aliveTime

		Signals.Achievement.Progress:Fire(player, "NoDeathMinutes", 1)
	end)
end

--/ /-----------------------------------------------/ /--

function CS.start(self: CS)
	Observers.observeCharacter(function(player: Player, character: Model)
		local checkAliveCleanup = observeAliveTime(player, character)
		self:_onCharacterAdded(player, character)

		return function()
			checkAliveCleanup()
			self:_onCharacterRemoving(player, character)
		end
	end)

	Signals.Food.Eated:Connect(function(player, data)
		local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
		if not hum then
			return
		end

		if data.Poison and data.Poison > 0 and hum.Health > 0 then
			hum:TakeDamage(data.Poison)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function CS._startAliveCounter(self: CS, humanoid: Humanoid, character: Model)
	self.aliveTime[character] = 0
	character:SetAttribute(ALIVE_TIME_ATTR, 0)

	local taskThread = task.spawn(function()
		while humanoid.Health > 0 and character.Parent do
			task.wait(1)
			self.aliveTime[character] += 1
			character:SetAttribute(ALIVE_TIME_ATTR, self.aliveTime[character])
		end
	end)

	self._aliveTasks[character] = taskThread
end

function CS._stopAliveCounter(self: CS, character: Model)
	self.aliveTime[character] = nil

	local thread = self._aliveTasks[character]
	if thread then
		task.cancel(thread)
		self._aliveTasks[character] = nil
	end
end

--/ /-----------------------------------------------/ /--

function CS._onCharacterRemoving(self: CS, player: Player, character: Model)
	self:_stopAliveCounter(character)

	Signals.Achievement.Reset:Fire(player, "NoDeathMinutes")
end

function CS._onCharacterAdded(self: CS, _: Player, character: Model)
	Tagger.addTags(character, Tags.Character, Tags.Highlightable, Tags.Storable)
	Utils.setCanCollide(character, true)
	setCollisionGroup(character)

	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		configureDefaults(hum)
	end

	self:_startAliveCounter(hum, character)
end

return Service(script.Name, CS) :: CS
