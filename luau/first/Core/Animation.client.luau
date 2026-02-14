local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local RunService = game:GetService("RunService")

local LoadingScreen = require(ReplicatedFirst.Scripts.UI.LoadingScreen)
local Version = require(ReplicatedFirst.Scripts.UI.Version)

local assets = ReplicatedFirst:WaitForChild("Assets")
local ui = assets:WaitForChild("UI")

local V = Version.new(ui:WaitForChild("Version"))
local LS = LoadingScreen.new(ui:WaitForChild("LoadingScreen"))

local _passedRanges: { [string]: true } = {}

local fakeProgress = 0
local running = true

local VERSION = "2.3"
local DURATION = 6

--/ /-----------------------------------------------/ /--

local function runOnceInRange(from: number, to: number, progress: number, fn: () -> ())
	if progress < from or progress > to then
		return
	end

	local key = from .. ":" .. to
	if _passedRanges[key] then
		return
	end

	_passedRanges[key] = true
	fn()
end

--/ /-----------------------------------------------/ /--

local function easeOutCubic(t)
	return 1 - (1 - t) ^ 3
end

local function updateProgress(progress: number)
	LS:setProgress(progress)

	runOnceInRange(0.1, 1, progress, function()
		LS:setLogoScale(1)
	end)

	runOnceInRange(0.90, 1, progress, function()
		LS:shime()
		LS:popupLogo()
		LS:setTextureTransparency(1)
	end)

	runOnceInRange(0.99, 1, progress, function()
		LS:setGroupTransparency(1)
		V:setScale(0.5)
	end)
end

local function startAutoLoading()
	local startTime = tick()

	task.spawn(function()
		while running do
			local elapsed = tick() - startTime
			local t = math.clamp(elapsed / DURATION, 0, 1)

			if t >= 1 then
				running = false
				break
			end

			local target = easeOutCubic(t) * 0.95
			fakeProgress += (target - fakeProgress) * 0.18

			updateProgress(fakeProgress)
			RunService.RenderStepped:Wait()
		end

		local p = fakeProgress
		while p < 1 do
			p = math.min(p + 0.03, 1)
			updateProgress(p)
			task.wait(0.01)
		end
	end)
end

--/ /-----------------------------------------------/ /--

local function initGuis()
	local playerGui = Players.LocalPlayer:WaitForChild("PlayerGui")

	LS:setGroupTransparency(0)
	LS:setParent(playerGui)

	V:setVersion(VERSION)
	V:setScale(1)
	V:setParent(playerGui)
end

local function start()
	initGuis()
	startAutoLoading()
end

if not RunService:IsStudio() then
	task.spawn(start)
end
