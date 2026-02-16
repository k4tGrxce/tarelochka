local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local DriverController = require(script.DriverController)
local GearInstaller = require(script.GearInstaller)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local UFOService = require(ServerScriptService.Server.Services.Domains.UFO.UFOService)

local U = setmetatable({}, BaseComponent)
U.__index = U

type Component<A, T> = ComponentUtils.Component<A, T>

export type U = typeof(U) & Component<{}, Model> & {
	_scope: Scope.Scope,
	_gearInstaller: GearInstaller.GI,
	_driverController: DriverController.DC,
}

--/ /-----------------------------------------------/ /--

local function findOrCreateAlign(ufo: Model): (AlignPosition, AlignOrientation)
	local root = ufo.PrimaryPart

	local alignPos: AlignPosition = root:FindFirstChildOfClass("AlignPosition")
	if not alignPos then
		local ap = Instance.new("AlignPosition")
		ap.Mode = Enum.PositionAlignmentMode.OneAttachment
		ap.Attachment0 = root:FindFirstChildOfClass("Attachment")
		ap.ApplyAtCenterOfMass = true
		ap.MaxVelocity = math.huge
		ap.MaxForce = math.huge
		ap.Responsiveness = 15
		ap.Position = root.Position
		ap.Parent = root

		alignPos = ap
	end

	local alignOri: AlignOrientation = root:FindFirstChildOfClass("AlignOrientation")
	if not alignOri then
		local ao = Instance.new("AlignOrientation")
		ao.Mode = Enum.OrientationAlignmentMode.OneAttachment
		ao.Attachment0 = root:FindFirstChildOfClass("Attachment")
		ao.MaxAngularVelocity = math.huge
		ao.MaxTorque = math.huge
		ao.Responsiveness = 15
		ao.CFrame = root.CFrame
		ao.Parent = root

		alignOri = ao
	end

	return alignPos, alignOri
end

--/ /-----------------------------------------------/ /--

function U.new(inst: Instance): U
	local self = setmetatable({}, U) :: U
	BaseComponent.constructor(self, inst)
	self._scope = Scope.new()
	self._gearInstaller = GearInstaller.new(self.instance, self._scope)
	self._driverController = DriverController.new(self.instance, self._scope)
	return self
end

function U.onStart(self: U)
	self._gearInstaller:onStart()
	self._driverController:onStart()

	findOrCreateAlign(self.instance)
	UFOService:registry(self._id, self.instance)
end

function U.destroy(self: U)
	self._scope:cleanup()
	UFOService:unregistry(self._id)

	BaseComponent.destroy(self)
end

return Component(script.Name, U, { ancestorWhiteList = { workspace.Game } })
