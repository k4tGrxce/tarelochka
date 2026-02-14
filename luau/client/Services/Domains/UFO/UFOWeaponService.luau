local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local Interval = require(ReplicatedStorage.Shared.Modules.Interval)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local ProjectileUtils = require(ReplicatedStorage.Shared.Utils.ProjectileUtils)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local UWS = {}

type ProjectileData = ProjectileUtils.ProjectileData

export type UWS = typeof(UWS) & {
	_weapons: { Model },
	_fireHold: boolean,
	_lastAimPoint: Vector3,
	_activeUFO: Model?,
	_actionsBinded: boolean,
	_scope: Scope.Scope,

	networker: Networker.Client,
}

local UPDATE_AIM_POINT_INTERVAL = 0.05

local FIRE_ACTION_NAME = "UFO Fire"
local FIRE_ACTION_KEYCODE = Enum.UserInputType.MouseButton1
local FIRE_ACTION_GAMEPAD = Enum.KeyCode.ButtonX

--/ /-----------------------------------------------/ /--

local function collectWeapons(ufo: Model, to: { Model }): () -> ()
	local weaponsMap: { [Model]: true } = {}

	return Observers.observeDescendants(ufo, function(inst)
		if not inst:IsA("Model") then
			return
		end

		if weaponsMap[inst] then
			return
		end
		weaponsMap[inst] = true

		if inst:HasTag(Tags.Weapon) then
			table.insert(to, inst)
		end

		return function()
			weaponsMap[inst] = nil
		end
	end)
end

local function aimWeapon(weapon: Model, worldPoint: Vector3)
	local root = weapon.PrimaryPart
	local motor = root and root:FindFirstChildWhichIsA("Motor6D", true)
	if not motor then
		return
	end

	local rootCF = motor.Part0.CFrame * motor.C0
	local look = CFrame.lookAt(rootCF.Position, worldPoint)
	motor.Transform = motor.C0:Inverse() * motor.Part0.CFrame:Inverse() * look
end

local function playMuzzleVFX(muzzle: Attachment)
	Effecter.emitAllIn(muzzle)
end

--/ /-----------------------------------------------/ /--

function UWS.init(self: UWS)
	self._weapons = {}
	self._fireHold = false
	self._activeUFO = nil
	self._lastAimPoint = Vector3.zero
	self._actionsBinded = false
	self._scope = Scope.new()

	self.networker = Networker.Client.new(script.Name, self, {
		{
			Handler = self._spawnProjectiles,
		},
	})
end

function UWS.start(self: UWS)
	Signals.UFO.Entered:Connect(function(ufo)
		self._activeUFO = ufo
		self:_bindActions()

		self._scope:add(collectWeapons(ufo, self._weapons))
		self._scope:add(RunService.RenderStepped:Connect(function()
			self:_aimWeapons()
		end))
		self._scope:add(Interval.onHeartbeat(UPDATE_AIM_POINT_INTERVAL, function()
			if self._fireHold then
				self.networker:fireUnreliable("_updateAimPoint", self._lastAimPoint)
			end
		end))
	end)

	Signals.UFO.Exited:Connect(function()
		self._weapons = {}
		self._activeUFO = nil
		self._scope:cleanup()
		self:_stopFire()
		self:_unbindActions()
	end)
end

--/ /-----------------------------------------------/ /--

function UWS._aimWeapons(self: UWS)
	local camera = workspace.CurrentCamera
	if not camera then
		return
	end

	local mousePos = UserInputService:GetMouseLocation()
	local ray = camera:ViewportPointToRay(mousePos.X, mousePos.Y)

	local worldPoint = ray.Origin + ray.Direction * 10_000
	for _, weapon in ipairs(self._weapons) do
		aimWeapon(weapon, worldPoint)
	end

	self._lastAimPoint = worldPoint
end

--/ /-----------------------------------------------/ /--

function UWS._startFire(self: UWS)
	self._fireHold = true
	self.networker:fire("_startFire", self._weapons)
end

function UWS._stopFire(self: UWS)
	self._fireHold = false
	self.networker:fire("_stopFire")
end

--/ /-----------------------------------------------/ /--

function UWS._bindActions(self: UWS)
	if self._actionsBinded then
		return
	end
	self._actionsBinded = true

	Action:bind(
		FIRE_ACTION_NAME,
		function()
			self:_startFire()
		end,
		FIRE_ACTION_KEYCODE,
		FIRE_ACTION_GAMEPAD,
		function()
			self:_stopFire()
		end
	)
end

function UWS._unbindActions(self: UWS)
	if not self._actionsBinded then
		return
	end
	self._actionsBinded = false

	Action:unbind(FIRE_ACTION_NAME)
end

--/ /-----------------------------------------------/ /--

function UWS._spawnProjectiles(_: UWS, projectiles: { ProjectileData })
	for _, data in ipairs(projectiles) do
		playMuzzleVFX(data.Socket)
		ProjectileUtils.spawn(data)
	end
end

return Service(script.Name, UWS) :: UWS
