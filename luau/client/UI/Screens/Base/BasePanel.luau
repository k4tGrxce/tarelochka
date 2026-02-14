local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Auditor = require(ReplicatedStorage.Shared.Modules.Auditor)
local BaseScreen = require(script.Parent.BaseScreen)
local CameraService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.CameraService)
local PanelService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.PanelService)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local BP = setmetatable({}, BaseScreen)
BP.__index = BP

export type BasePanel = typeof(BP) & BaseScreen.BaseScreen & {
	_startSize: UDim2,
	_startPosition: UDim2,
	_showing: boolean?,
	_hiding: boolean?,
	panel: Frame | CanvasGroup,
	exit: GuiButton,
}

local BLUR_AMOUNT = 20
local FOV_AMOUNT = 40

local SHOW_DURATION = 0.3
local SHOW_STYLE = Enum.EasingStyle.Back
local SHOW_DIRECTION = Enum.EasingDirection.Out

local HIDE_DURATION = 0.2
local HIDE_STYLE = Enum.EasingStyle.Back
local HIDE_DIRECTION = Enum.EasingDirection.In

function BP.constructor(self: BasePanel, name: string)
	BaseScreen.constructor(self, name)
	self.panel = self.gui:WaitForChild("Panel")
	self.panel.Visible = false

	self._startSize = self.panel.Size
	self._startPosition = self.panel.Position
	self.panel.Position = self:_calcHiddenPos()

	self.exit = self.panel:FindFirstChild("Exit", true)
	if self.exit then
		self.exit.Activated:Connect(function()
			self:hide()
		end)
	end

	PanelService:register(name, self)
end

--/ /-----------------------------------------------/ /--

function BP.isVisible(self: BasePanel): boolean
	return self.panel.Visible
end

function BP.show(self: BasePanel)
	if self.panel.Visible then
		return
	end

	if self._showing then
		return
	end
	self._showing = true

	self.panel.Visible = true

	Tween.tween(self.panel, {
		Position = self._startPosition,
	}, {
		time = SHOW_DURATION,
		style = SHOW_STYLE,
		direction = SHOW_DIRECTION,
	}, function()
		self._showing = false
	end)

	Auditor.play("PanelShowing")
	CameraService:applyBlur(BLUR_AMOUNT, SHOW_DURATION)
	CameraService:changeFOV(FOV_AMOUNT, SHOW_DURATION)
end

function BP.hide(self: BasePanel)
	if not self.panel.Visible then
		return
	end

	if self._hiding then
		return
	end
	self._hiding = true

	Tween.tween(self.panel, {
		Position = self:_calcHiddenPos(),
	}, {
		time = HIDE_DURATION,
		style = HIDE_STYLE,
		direction = HIDE_DIRECTION,
	}, function()
		self.panel.Visible = false
		self._hiding = false
	end)

	Auditor.play("PanelHiding")
	CameraService:applyBlur(nil, HIDE_DURATION)
	CameraService:changeFOV(nil, HIDE_DURATION)
end

function BP.toggle(self: BasePanel, enabled: boolean)
	if enabled then
		self:show()
	else
		self:hide()
	end
end

--/ /-----------------------------------------------/ /--

function BP._calcHiddenPos(self: BasePanel): UDim2
	return UDim2.fromScale(self._startPosition.X.Scale, 1 + self._startSize.Y.Scale)
end

return table.freeze(BP) :: BasePanel
