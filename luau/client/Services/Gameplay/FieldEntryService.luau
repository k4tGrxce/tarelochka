local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local CameraService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.CameraService)
local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Math = require(ReplicatedStorage.Shared.Modules.Math)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local log = Logger.new(script.Name)

local player = Players.LocalPlayer

local FES = {}
FES._activated = false

export type FES = typeof(FES)

local CAMERA_FOV_BOOST = 20
local FAILSAFE_TIME = 3

--/ /-----------------------------------------------/ /--

local function getCharacter(): (Model, BasePart, Humanoid)
	local char = player.Character or player.CharacterAdded:Wait()
	local root = char:WaitForChild("HumanoidRootPart") :: BasePart
	local hum = char:FindFirstChildOfClass("Humanoid")
	return char, root, hum
end

--/ /-----------------------------------------------/ /--

local function boostCamera(baseFOV: number)
	CameraService:changeFOV(baseFOV + CAMERA_FOV_BOOST)
end

local function restoreCamera(baseFOV: number)
	local popupFOV = baseFOV - CAMERA_FOV_BOOST
	CameraService:popupFOV(popupFOV, 0.2, 1)
end

--/ /-----------------------------------------------/ /--

local function getLobbyFloor(): BasePart?
	local lobby = workspace.Game.Map:FindFirstChild("Lobby", true)
	if not lobby then
		log:warn("Lobby model not found to toggle collision!")
		return nil
	end
	return lobby:FindFirstChild("Floor", true) :: BasePart?
end

local function setLobbyCollision(enabled: boolean)
	local floor = getLobbyFloor()
	if floor then
		floor.CanCollide = enabled
	end
end

--/ /-----------------------------------------------/ /--

local function prepareLaunch(char: Model, hum: Humanoid)
	setLobbyCollision(false)
	Effecter.attachTrailVFX(char, "CometTrail")
	if hum then
		hum.PlatformStand = true
	end
end

local function cleanupLaunch(char: Model, root: BasePart, hum: Humanoid)
	setLobbyCollision(true)
	Effecter.clearTrailVFX(char)

	if hum then
		hum.PlatformStand = false
	end

	root.AssemblyLinearVelocity = Vector3.zero
	root.AssemblyAngularVelocity = Vector3.zero
end

local function placeOnGround(root: BasePart)
	local ray = workspace:Raycast(root.Position, Vector3.new(0, -500, 0))
	if ray then
		root.CFrame = CFrame.new(ray.Position + Vector3.new(0, 3, 0))
	else
		root.CFrame = CFrame.new(root.Position.X, 5, root.Position.Z)
	end

	Effecter.emitAtPosition("Electricity-Impact", Math.getBottomPosition(root))
end

--/ /-----------------------------------------------/ /--

local function onCharacterTouched(char: Model, callback: (hit: BasePart) -> ()): () -> ()
	local scope = Scope.new()
	for _, part in ipairs(char:GetChildren()) do
		if part:IsA("BasePart") then
			local conn = part.Touched:Connect(callback)
			scope:add(conn)
		end
	end

	return function()
		scope:cleanup()
	end
end

--/ /-----------------------------------------------/ /--

function FES.toField(self: FES)
	if not self:_canLaunch() then
		return
	end

	local char, root, hum = getCharacter()
	local baseFOV = CameraService.BaseFOV

	local landed = false
	local function land()
		if landed then
			return
		end
		landed = true

		cleanupLaunch(char, root, hum)
		restoreCamera(baseFOV)
		placeOnGround(root)
	end

	prepareLaunch(char, hum)
	boostCamera(baseFOV)

	local failsafe = task.delay(FAILSAFE_TIME, land)

	local cleanup: () -> ()?
	cleanup = onCharacterTouched(char, function(hit)
		if landed and cleanup then
			cleanup()
			return
		end

		if hit:FindFirstAncestor("Lobby") or hit:FindFirstAncestor("Campground") then
			return
		end

		if cleanup then
			cleanup()
		end

		task.cancel(failsafe)
		land()
	end)
end

--/ /-----------------------------------------------/ /--

function FES._canLaunch(self: FES): boolean
	if self._activated then
		return false
	end
	self._activated = true

	task.delay(3, function()
		self._activated = false
	end)

	return true
end

return Service(script.Name, FES) :: FES
