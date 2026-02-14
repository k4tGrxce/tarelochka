local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local Raycaster = require(ReplicatedStorage.Shared.Packages.Raycaster)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local SS = {}

export type SS = typeof(SS) & {
	selectedModel: Model?,
	raycaster: Raycaster.Raycaster,
	_elapsed: number,
}

local MAX_SELECT_DISTANCE = 30
local RESELECT_INTERVAL = 0.05
local RAYCAST_PARAMS = RaycastParams.new()
RAYCAST_PARAMS.BruteForceAllSlow = true
RAYCAST_PARAMS.RespectCanCollide = true
RAYCAST_PARAMS.IgnoreWater = true
RAYCAST_PARAMS.CollisionGroup = "Selection"

--/ /-----------------------------------------------/ /--

local function getHRP()
	local char = Players.LocalPlayer.Character
	return char and char:FindFirstChild("HumanoidRootPart")
end

local function isNearPlayer(model)
	local hrp = getHRP()
	if not hrp or not model then
		return false
	end

	return (hrp.Position - model:GetPivot().Position).Magnitude <= MAX_SELECT_DISTANCE
end

--/ /-----------------------------------------------/ /--

function SS.init(self: SS)
	self.selectedModel = nil
	self.raycaster = Raycaster.new(RAYCAST_PARAMS)
	self._elapsed = 0
end

function SS.start(self: SS)
	RunService.RenderStepped:Connect(function(dt)
		self._elapsed += dt
		if self._elapsed < RESELECT_INTERVAL then
			return
		end
		self._elapsed = 0

		local result = self.raycaster:performRaycast(1000)

		local hitModel: Model?
		if result and result.Instance then
			hitModel = Scanner.getTopCarrier(result.Instance)
			if not isNearPlayer(hitModel) then
				hitModel = nil
			end
		else
			hitModel = nil
		end

		if hitModel ~= self.selectedModel then
			self:_updateModel(hitModel)
		end

		Signals.Selection.ResultComputed:Fire(result)
	end)
end

--/ /-----------------------------------------------/ /--

function SS.observeModel(_: SS, func: (model: Model) -> (() -> ())?): () -> ()
	local oldModel: Model? = nil
	local oldModelCleanup: (() -> ())? = nil

	local conn = Signals.Selection.ModelChanged:Connect(function(model: Model?)
		if oldModel ~= model then
			if oldModelCleanup then
				pcall(oldModelCleanup)
				oldModelCleanup = nil
			end

			oldModel = model

			if model then
				local ok, cleanup = pcall(func, model)
				if ok and type(cleanup) == "function" then
					oldModelCleanup = cleanup
				end
			end
		end
	end)

	return function()
		if conn and conn.Connected then
			conn:Disconnect()
		end
		conn = nil

		if oldModelCleanup then
			pcall(oldModelCleanup)
			oldModelCleanup = nil
		end
	end
end

--/ /-----------------------------------------------/ /--

function SS._updateModel(self: SS, model: Model?)
	self.selectedModel = model
	Signals.Selection.ModelChanged:Fire(model)
end

return Service(script.Name, SS) :: SS
