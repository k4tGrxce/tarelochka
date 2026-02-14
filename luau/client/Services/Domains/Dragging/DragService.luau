local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local StarterPlayer = game:GetService("StarterPlayer")
local UserInputService = game:GetService("UserInputService")

local AlignPos = require(script.Parent.Aligns.AlignPos)
local AlignRot = require(script.Parent.Aligns.AlignRot)
local DragAttachment = require(script.Parent.DragAttachment)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Raycaster = require(ReplicatedStorage.Shared.Packages.Raycaster)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local player = Players.LocalPlayer
local mouse = player:GetMouse()
local camera = workspace.CurrentCamera

local DS = {}
DS._enabled = true

export type DS = typeof(DS) & {
	_selectedModel: Model?,
	_draggedObject: Model?,
	_grabDistance: number,

	networker: Networker.Client,
	dragAttach: DragAttachment.DragAttachment,
	alignPos: AlignPos.AlignPos,
	alignRot: AlignRot.AlignRot,
}

local FIRST_PERSON_GRAB_DISTANCE = 10
local THIRD_PERSON_GRAB_DISTANCE = 20

--/ /-----------------------------------------------/ /--

local function isDraggable(model: Model?): boolean
	return model ~= nil and model:HasTag(Tags.Draggable)
end

local function isFirstPerson(): boolean
	local camCF = camera and camera.CFrame
	local char = player.Character
	local head = char and char:FindFirstChild("Head")
	if not (camCF and head) then
		return false
	end
	return (camCF.Position - head.Position).Magnitude < 1
end

local function isValidInput(input: InputObject): boolean
	return (input.UserInputType == Enum.UserInputType.MouseButton1 or input.UserInputType == Enum.UserInputType.Touch)
end

--/ /-----------------------------------------------/ /--

function DS.init(self: DS)
	self._selectedModel = nil
	self._draggedObject = nil
	self._grabDistance = 1

	self.networker = Networker.Client.new(script.Name)
	self.dragAttach = DragAttachment.new()
	self.alignPos = AlignPos.new(self.dragAttach)
	self.alignRot = AlignRot.new(self.dragAttach)
end

function DS.start(self: DS)
	local inputBegan = function(input: InputObject)
		if isValidInput(input) then
			self:_startDrag()
		end
	end

	local inputEnded = function(input: InputObject)
		if isValidInput(input) then
			self:_stopDrag()
		end
	end

	UserInputService.InputBegan:Connect(inputBegan)
	UserInputService.InputEnded:Connect(inputEnded)

	Signals.Selection.ModelChanged:Connect(function(model)
		self:_onModelSelected(model)
	end)

	Signals.Selection.ResultComputed:Connect(function(result)
		self:_updateGrabDistance(result)
	end)

	Signals.Tool.Equipped:Connect(function()
		self._enabled = false
		self:_stopDrag()
	end)

	Signals.Tool.Unequipped:Connect(function()
		self._enabled = true
	end)

	RunService.RenderStepped:Connect(function()
		self:_onRender()
	end)
end

--/ /-----------------------------------------------/ /--

function DS._onRender(self: DS)
	self:_updateDragAttachment()
	self:_updateAlignCFrame()
end

function DS._updateDragAttachment(self: DS)
	self.dragAttach:to(self._draggedObject)
end

function DS._updateAlignCFrame(self: DS)
	local cframe = self:_computeCFrame()
	if not cframe then
		return
	end

	self.alignPos:set(cframe.Position)
	self.alignRot:set(cframe)
end

function DS._computeCFrame(self: DS): CFrame?
	if not (self._draggedObject and camera and mouse) then
		return nil
	end

	local targetPos = mouse.Hit.Position
	local dir = (targetPos - camera.CFrame.Position).Unit
	local finalPos = camera.CFrame.Position + dir * self._grabDistance
	return CFrame.new(finalPos)
end

--/ /-----------------------------------------------/ /--

function DS._startDrag(self: DS)
	if not self._enabled then
		return
	end

	local model = self._selectedModel
	if not isDraggable(model) or self._draggedObject then
		return
	end

	local ok = self.networker:fetch("drag", model, true)
	if not ok then
		return
	end

	self._draggedObject = model

	Signals.Drag.Started:Fire(model)
end

function DS._stopDrag(self: DS)
	if not self._draggedObject then
		return
	end

	self.networker:fire("drag", self._draggedObject, false)
	self._draggedObject = nil

	Signals.Drag.Stopped:Fire()
end

--/ /-----------------------------------------------/ /--

function DS._updateGrabDistance(self: DS, result: Raycaster.ExtendedRaycastResult)
	local maxDist = if isFirstPerson() then FIRST_PERSON_GRAB_DISTANCE else THIRD_PERSON_GRAB_DISTANCE
	self._grabDistance = math.clamp((result.Origin - result.Position).Magnitude, 1, maxDist)
end

function DS._onModelSelected(self: DS, model: Model?)
	if model ~= self._selectedModel then
		self._selectedModel = model
	end
end

return Service(script.Name, DS) :: DS
