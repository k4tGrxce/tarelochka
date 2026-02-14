local CollectionService = game:GetService("CollectionService")
local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local player = Players.LocalPlayer

local URS = {}
URS._cooldownUntil = 0
URS._cooldownConnection = nil :: RBXScriptConnection?
URS.previousUFO = nil :: Model?
URS.activeUFO = nil :: Model?
URS.ReturnReady = Signal.new() :: Signal.Signal<>
URS.ReturnCooldownUpdated = Signal.new() :: Signal.Signal<number>

export type URS = typeof(URS) & {}

local COOLDOWN_DURATION = 5

--/ /-----------------------------------------------/ /--

local function getMainUFO(): Model?
	return CollectionService:GetTagged(Tags.MainUFO)[1]
end

--/ /-----------------------------------------------/ /--

function URS.init(self: URS)
	Signals.UFO.Entered:Connect(function(ufo: Model)
		self.activeUFO = ufo
		self.previousUFO = ufo
	end)

	Signals.UFO.Exited:Connect(function()
		self.activeUFO = nil
	end)
end

--/ /-----------------------------------------------/ /--

function URS.getActiveUFO(self: URS): Model?
	return self.activeUFO
end

function URS.getPreviousUFO(self: URS): Model?
	return self.previousUFO
end

function URS.isOnCooldown(self: URS): boolean
	return os.clock() < self._cooldownUntil
end

function URS.getRemainingCooldown(self: URS): number
	return math.max(0, self._cooldownUntil - os.clock())
end

--/ /-----------------------------------------------/ /--

function URS._startCooldown(self: URS)
	self._cooldownUntil = os.clock() + COOLDOWN_DURATION

	if self._cooldownConnection then
		self._cooldownConnection:Disconnect()
	end

	self._cooldownConnection = RunService.RenderStepped:Connect(function()
		local remaining = self:getRemainingCooldown()

		if remaining <= 0 then
			self._cooldownConnection:Disconnect()
			self._cooldownConnection = nil

			self.ReturnReady:Fire()
			return
		end

		self.ReturnCooldownUpdated:Fire(remaining)
	end)
end

--/ /-----------------------------------------------/ /--

function URS.returnToUFO(self: URS)
	if self:isOnCooldown() then
		return
	end

	if not Utils.isHumanoidAlive(player) then
		return
	end

	local char = player.Character
	if not char then
		return
	end

	local ufo: Model? = self.previousUFO or getMainUFO()
	if not ufo then
		return
	end

	char:PivotTo(ufo:GetPivot())
	self:_startCooldown()
end

return Service(script.Name, URS) :: URS
