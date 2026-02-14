local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")

local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local player = Players.LocalPlayer
local camera = workspace.CurrentCamera

local UTS = {}

export type UTS = typeof(UTS) & {
	scope: Scope.Scope,
	activeUFO: Model?,
	parts: { BasePart },
}

local FADE_TRANSPARENCY = 0.8

--/ /-----------------------------------------------/ /--

local function collectParts(model: Model): { BasePart }
	local parts = {}
	for _, inst in ipairs(model:GetDescendants()) do
		if inst:IsA("BasePart") then
			table.insert(parts, inst)
		end
	end
	return parts
end

local function isUFOBlockingView(ufo: Model): boolean
	local char = player.Character
	if not char then
		return false
	end

	local root = char:FindFirstChild("HumanoidRootPart")
	if not root then
		return false
	end

	local origin = camera.CFrame.Position
	local direction = root.Position - origin

	local params = RaycastParams.new()
	params.FilterType = Enum.RaycastFilterType.Exclude
	params.FilterDescendantsInstances = { char }

	local result = workspace:Raycast(origin, direction, params)
	if not result then
		return false
	end

	return result.Instance:IsDescendantOf(ufo)
end

local function setTransparency(parts: { BasePart }, value: number)
	for _, part in ipairs(parts) do
		part.LocalTransparencyModifier = value
	end
end

--/ /-----------------------------------------------/ /--

function UTS.init(self: UTS)
	self.scope = Scope.new()
	self.activeUFO = nil
	self.parts = {}
end

function UTS.start(self: UTS)
	Signals.UFO.Entered:Connect(function(ufo)
		self.activeUFO = ufo
		self.parts = collectParts(ufo)
		self:enable()
	end)

	Signals.UFO.Exited:Connect(function()
		self:disable()
		self.activeUFO = nil
		self.parts = {}
	end)
end

--/ /-----------------------------------------------/ /--

function UTS.enable(self: UTS)
	if not self.activeUFO or #self.parts <= 0 then
		return
	end

	self.scope:add(RunService.RenderStepped:Connect(function()
		if not self.activeUFO then
			return
		end

		if isUFOBlockingView(self.activeUFO) then
			setTransparency(self.parts, FADE_TRANSPARENCY)
		else
			setTransparency(self.parts, 0)
		end
	end))
end

function UTS.disable(self: UTS)
	self.scope:cleanup()

	if #self.parts > 0 then
		setTransparency(self.parts, 0)
	end
end

return Service(script.Name, UTS) :: UTS
