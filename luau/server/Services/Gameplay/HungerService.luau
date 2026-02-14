local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local HungerUtils = require(ReplicatedStorage.Shared.Utils.HungerUtils)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)

local HS = {}
HS.shiftingPlayers = {} :: { [Player]: true }

export type HS = typeof(HS) & {}

local HUNGER_DRAIN_RATE = 0
local HUNGRY_HP_DRAIN_RATE = 0

function HS.start(self: HS)
	RunService.Heartbeat:Connect(function(dt)
		self:decreaseHunger(dt)
		self:processHungry(dt)
	end)

	Observers.observeCharacter(function(_, character)
		HungerUtils.setHunger(character)
	end)

	Signals.Shifting.Started:Connect(function(player)
		self.shiftingPlayers[player] = true
	end)

	Signals.Shifting.Stopped:Connect(function(player)
		self.shiftingPlayers[player] = nil
	end)

	Signals.Food.Eated:Connect(function(player, data)
		HungerUtils.addHunger(player, data.Food)
	end)
end

--/ /-----------------------------------------------/ /--

function HS.decreaseHunger(self: HS, dt: number)
	-- если нет игроков, которым нужно снижать голод
	local hasAny = false
	for _ in pairs(self.shiftingPlayers) do
		hasAny = true
		break
	end
	if not hasAny then
		return
	end

	for _, player in ipairs(Players:GetPlayers()) do
		if self.shiftingPlayers[player] then
			continue
		end

		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid or humanoid.MoveDirection.Magnitude <= 0 then
			continue
		end

		local current = HungerUtils.getHunger(player)
		local hunger = math.max(current - HUNGER_DRAIN_RATE * dt, 0)
		HungerUtils.setHunger(character, hunger)
	end
end

function HS.processHungry(_: HS, dt: number)
	for _, player in ipairs(Players:GetPlayers()) do
		local character = player.Character
		local humanoid = character and character:FindFirstChildOfClass("Humanoid")
		if not humanoid then
			continue
		end

		local hunger = HungerUtils.getHunger(player)
		if hunger <= 0 then
			humanoid:TakeDamage(HUNGRY_HP_DRAIN_RATE * dt)
		end
	end
end

return Service(script.Name, HS) :: HS
