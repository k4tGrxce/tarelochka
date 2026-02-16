local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseUI = require(ReplicatedStorage.Shared.UI.BaseUI)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)

local log = Logger.new(script.Name)

local localPlayer = Players.LocalPlayer
local playerGui = localPlayer and localPlayer:WaitForChild("PlayerGui")

local billboards = ReplicatedStorage:FindFirstChild("Assets"):FindFirstChild("UI"):FindFirstChild("BillboardGui") :: Folder

local BaseBillboard = setmetatable({}, BaseUI)
BaseBillboard.__index = BaseBillboard

type FrameInstance = Frame | CanvasGroup

type BaseUI<T> = BaseUI.BaseUI<T>

export type BaseBillboard = BaseUI<BillboardGui> & typeof(BaseBillboard) & {}

--/ /-----------------------------------------------/ /--

local function cloneBillboard(name: string): BillboardGui
	local billboard = billboards:FindFirstChild(name, true)
	if not billboard then
		return log:error(`Missing "{name}" billboard gui!`)
	end

	return billboard:Clone()
end

--/ /-----------------------------------------------/ /--

function BaseBillboard.constructor(self: BaseBillboard, name: string): BaseBillboard
	BaseUI.constructor(self, cloneBillboard(name))

	self.gui.Parent = playerGui or workspace.Terrain
	self.gui.ResetOnSpawn = false
	return self
end

function BaseBillboard.playerToHideFrom(self: BaseBillboard, player: Player?)
	self.gui.PlayerToHideFrom = player :: any
	return self
end

function BaseBillboard.setStudsOffset(self: BaseBillboard, offset: Vector3?)
	if not offset then
		return
	end

	self.gui.StudsOffset = offset
	return self
end

function BaseBillboard.setAdornee(self: BaseBillboard, inst: Instance)
	self.gui.Adornee = inst
	return self
end

function BaseBillboard.getStudsOffset(self: BaseBillboard): Vector3
	return self.gui.StudsOffset
end

return table.freeze(BaseBillboard) :: BaseBillboard
