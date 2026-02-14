local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local HitHandlerPipeline = require(script.HitHandlerPipeline)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local ProjectileUtils = require(ReplicatedStorage.Shared.Utils.ProjectileUtils)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local WeaponConfigs = require(ReplicatedStorage.Shared.Configs.WeaponConfigs)
local WeaponUtils = require(ReplicatedStorage.Shared.Utils.Game.WeaponUtils)
local t = require(ReplicatedStorage.Packages.t)

local log = Logger.new(script.Name)

local UWS = {}
UWS._activeFire = {} :: { [Player]: ActiveFire }

type ProjectileData = ProjectileUtils.ProjectileData

type WeaponConfig = WeaponConfigs.WeaponConfig

type ActiveWeapon = {
	Model: Model,
	Config: WeaponConfig,
	Sockets: { Attachment },
	Cooldown: number,
}

type ActiveFire = {
	AimPoint: Vector3?,
	Weapons: { ActiveWeapon },
}

export type UWS = typeof(UWS) & {
	networker: Networker.Server,
}

--/ /-----------------------------------------------/ /--

local function collectByTags(tags: { string }): { Instance }
	local result = {}
	for _, tag in ipairs(tags) do
		for _, inst in ipairs(CollectionService:GetTagged(tag)) do
			table.insert(result, inst)
		end
	end
	return result
end

--/ /-----------------------------------------------/ /--

local RAYCAST_IGNORE_TAGS = {
	"PropBlocker",
	"Water",
}
local RAYCAST_IGNORE_INSTANCES = collectByTags(RAYCAST_IGNORE_TAGS)

--/ /-----------------------------------------------/ /--

local function defineSeatPart(player: Player): (Seat | VehicleSeat)?
	local hum = player.Character and player.Character:FindFirstChild("Humanoid")
	if not hum or not hum:IsA("Humanoid") then
		return
	end

	return hum.SeatPart
end

local function defineSeatUFO(player: Player): Model?
	local seat = defineSeatPart(player)
	if not seat then
		return
	end

	local model = Scanner.getTopCarrier(seat)
	if not model or not model:HasTag(Tags.UFO) then
		return
	end

	return model
end

--/ /-----------------------------------------------/ /--

local function createOverlapParams(player: Player): OverlapParams
	local params = OverlapParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {
		player.Character,
		defineSeatUFO(player),
	}
	return params
end

local function collectSplashTargets(center: Vector3, radius: number, params: OverlapParams?): { BasePart }
	return workspace:GetPartBoundsInRadius(center, radius, params)
end

local function collectSplashParts(player: Player, center: Vector3, range: number): { BasePart }
	local overlapParams = createOverlapParams(player)
	return collectSplashTargets(center, range, overlapParams)
end

local function applyHit(player: Player, result: RaycastResult, config: WeaponConfig)
	local splashRange = math.max(config.SplashRange, 1)
	local parts = collectSplashParts(player, result.Position, splashRange)

	local hitModels: { [Model]: true } = {}
	for _, part in ipairs(parts) do
		local model = Scanner.getTopCarrier(part)
		if not model or hitModels[model] then
			continue
		end
		hitModels[model] = true

		HitHandlerPipeline:apply({
			Player = player,
			Result = {
				HitModel = model,
				HitPosition = result.Position,
			},
		}, config)
	end
end

--/ /-----------------------------------------------/ /--

local function raycastFromSocket(player: Player, socket: Attachment, direction: Vector3): RaycastResult?
	local params = RaycastParams.new()
	params.IgnoreWater = true
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = {
		RAYCAST_IGNORE_INSTANCES,
		player.Character,
		socket.Parent,
		defineSeatUFO(player),
	}
	return workspace:Raycast(socket.WorldPosition, direction, params)
end

local function buildProjectileFromSocket(player: Player, socket: Attachment, weapon: ActiveWeapon, fire: ActiveFire): ProjectileData?
	if not socket:IsA("Attachment") or not socket:HasTag(Tags.MuzzleSocket) then
		return nil
	end

	local origin = socket.WorldPosition
	local direction = fire.AimPoint - origin

	local result = raycastFromSocket(player, socket, direction)
	if result then
		applyHit(player, result, weapon.Config)

		return {
			Socket = socket,
			To = result.Position,
			Hit = true,
			HitInstance = result.Instance,
			HitPosition = result.Position,
		}
	end

	return {
		Socket = socket,
		To = origin + direction,
		Hit = false,
		HitInstance = nil,
		HitPosition = nil,
	}
end

--/ /-----------------------------------------------/ /--

function UWS.init(self: UWS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self._startFire,
		},
		{
			Handler = self._stopFire,
		},
		{
			Handler = self._updateAimPoint,
		},
	})
end

function UWS.start(self: UWS)
	RunService.Heartbeat:Connect(function(dt)
		for player, fire in pairs(self._activeFire) do
			if not fire.AimPoint then
				continue
			end

			for _, weapon in ipairs(fire.Weapons) do
				weapon.Cooldown -= dt

				if weapon.Cooldown <= 0 then
					weapon.Cooldown += 1 / weapon.Config.FireRate
					self:_fireFromSockets(player, weapon, fire)
				end
			end
		end
	end)
end

--/ /-----------------------------------------------/ /--

function UWS._updateAimPoint(self: UWS, player: Player, aimPoint: Vector3)
	if not aimPoint or not t.Vector3(aimPoint) then
		return
	end

	local fire = self._activeFire[player]
	if fire then
		fire.AimPoint = aimPoint
	end
end

function UWS._startFire(self: UWS, player: Player, weapons: { Model })
	local activeWeapons: { ActiveWeapon } = {}
	for _, weapon in ipairs(weapons) do
		local config = WeaponConfigs[weapon.Name]
		if not config then
			log:warn(`Missing weapon config of "{weapon.Name}"!`)
			continue
		end

		local sockets = WeaponUtils.collectSockets(weapon)
		if #sockets == 0 then
			continue
		end

		table.insert(activeWeapons, {
			Model = weapon,
			Config = config,
			Sockets = sockets,
			Cooldown = 0,
		})
	end

	if #activeWeapons == 0 then
		return
	end

	self._activeFire[player] = {
		AimPoint = nil,
		Weapons = activeWeapons,
	}
end

function UWS._stopFire(self: UWS, player: Player)
	self._activeFire[player] = nil
end

function UWS._fireFromSockets(self: UWS, player: Player, weapon: ActiveWeapon, fire: ActiveFire)
	local sockets = weapon.Sockets
	if #sockets <= 0 or not fire.AimPoint then
		return
	end

	local projectiles: { ProjectileData } = {}
	for _, socket in ipairs(sockets) do
		local projectile = buildProjectileFromSocket(player, socket, weapon, fire)
		if projectile then
			table.insert(projectiles, projectile)
		end
	end

	if #projectiles > 0 then
		self.networker:fireAllUnreliable("_spawnProjectiles", projectiles)
	end
end

return Service(script.Name, UWS) :: UWS
