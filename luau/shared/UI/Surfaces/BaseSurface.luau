local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseUI = require(ReplicatedStorage.Shared.UI.BaseUI)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer and localPlayer:WaitForChild("PlayerGui")

local log = Logger.new(script.Name)

local surfaces = ReplicatedStorage:FindFirstChild("Assets"):FindFirstChild("UI"):FindFirstChild("SurfaceGui")

local BaseSurface = setmetatable({}, BaseUI)
BaseSurface.__index = BaseSurface

type FrameInstance = Frame | CanvasGroup

type BaseUI<T> = BaseUI.BaseUI<T>

export type BaseSurface = BaseUI<SurfaceGui> & typeof(BaseSurface) & {}

--/ /-----------------------------------------------/ /--

local function cloneSurfaceGui(name: string): SurfaceGui
	local surface = surfaces:FindFirstChild(name, true)
	if not surface then
		return log:error(`Missing "{name}" surface gui!`)
	end

	return surface:Clone()
end

--/ /-----------------------------------------------/ /--

function BaseSurface.constructor(self: BaseSurface, name: string): BaseSurface
	BaseUI.constructor(self, cloneSurfaceGui(name))

	self.gui.Parent = playerGui or workspace.Terrain
	self.gui.ResetOnSpawn = false
	return self
end

function BaseSurface.setAdornee(self: BaseSurface, inst: Instance)
	self.gui.Adornee = inst
	return self
end

function BaseSurface.getName(self: BaseSurface): string
	return self.gui.Name
end

return table.freeze(BaseSurface) :: BaseSurface
