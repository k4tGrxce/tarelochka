local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local Auditor = require(ReplicatedStorage.Shared.Modules.Auditor)
local BaseScreen = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BaseScreen)
local CameraService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.CameraService)
local RodService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.Fishing.RodService)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local FM = setmetatable({}, BaseScreen)
FM.__index = FM

export type FM = typeof(FM) & BaseScreen.BaseScreen & {
	_catchProgress: number,
	_active: boolean,

	canvas: CanvasGroup,
	catchZone: Frame,
	progressBar: Frame,
	cursor: Frame,
}

local CATCH_ACTION_NAME = "Catch"
local CATCH_ACTION_KEYCODE = Enum.UserInputType.MouseButton1
local CATCH_ACTION_GAMEPAD = Enum.KeyCode.ButtonX

local CATCH_PROGRESS_STEP_RANGE = { 0.2, 0.4 }
local PROGRESS_OPTIONS = {
	time = 0.2,
	style = Enum.EasingStyle.Back,
	direction = Enum.EasingDirection.InOut,
}

function FM.init(self: FM)
	BaseScreen.constructor(self, script.Name)
	self.canvas = self.gui:FindFirstChildOfClass("CanvasGroup")
	self.catchZone = self.canvas:FindFirstChild("CatchZone", true)
	self.progressBar = self.canvas:FindFirstChild("Bar", true)
	self.cursor = self.canvas:FindFirstChild("Cursor", true)
end

function FM.start(self: FM)
	RodService.MinigameStarted:Connect(function(chance)
		self._catchProgress = 0
		self._active = true

		self:updateCatchZoneSize(chance)
		self:updateProgress()
		self:_listenClick()
		self:show()
	end)

	RodService.MinigameCanceled:Connect(function()
		self._catchProgress = 0
		self._active = false

		self:_stopListenClick()
		self:hide()
	end)

	self:startCursorMoving()
end

--/ /-----------------------------------------------/ /--

function FM.startCursorMoving(self: FM)
	local topPosition = UDim2.fromScale(0.5, 0.05)
	local bottomPosition = UDim2.fromScale(0.5, 0.95)

	self.cursor.Position = topPosition
	Tween.tween(self.cursor, { Position = bottomPosition }, {
		time = 0.5,
		style = Enum.EasingStyle.Linear,
		direction = Enum.EasingDirection.InOut,
		reverses = true,
		repeatCount = -1,
	})
end

--/ /-----------------------------------------------/ /--

function FM.updateProgress(self: FM)
	local clampedProgress = math.clamp(self._catchProgress, 0, 1)
	Tween.tween(self.progressBar, {
		Size = UDim2.fromScale(self.progressBar.Size.X.Scale, clampedProgress),
	}, PROGRESS_OPTIONS)
end

function FM.updateCatchZoneSize(self: FM, chance: number)
	local clampedSize = UDim2.fromScale(self.catchZone.Size.X.Scale, math.clamp(chance, 0.2, 0.8))
	Tween.tween(self.catchZone, { Size = clampedSize })
end

--/ /-----------------------------------------------/ /--

function FM.show(self: FM)
	Tween.tween(self.canvas, { GroupTransparency = 0 })
end

function FM.hide(self: FM)
	Tween.tween(self.canvas, { GroupTransparency = 1 })
end

--/ /-----------------------------------------------/ /--

function FM.addProgress(self: FM, progress: number)
	self._catchProgress += progress
	self:updateProgress()

	local currentProgress = self._catchProgress
	if currentProgress >= 1 then
		RodService:completeFishing()
	elseif currentProgress <= 0 then
		RodService:cancelFishingMinigame()
	end
end

function FM.cursorInZone(self: FM): boolean
	local czPos = self.catchZone.AbsolutePosition
	local czSize = self.catchZone.AbsoluteSize

	local cPos = self.cursor.AbsolutePosition
	local cSize = self.cursor.AbsoluteSize

	-- верх и низ зоны ловли
	local czTop = czPos.Y
	local czBottom = czPos.Y + czSize.Y

	-- центр курсора по Y
	local cCenterY = cPos.Y + cSize.Y / 2
	return cCenterY >= czTop and cCenterY <= czBottom
end

--/ /-----------------------------------------------/ /--

function FM._listenClick(self: FM)
	Action:bind(CATCH_ACTION_NAME, function()
		local p1 = CATCH_PROGRESS_STEP_RANGE[1] * 100
		local p2 = CATCH_PROGRESS_STEP_RANGE[2] * 100
		local progress = math.random(p1, p2) / 100

		local hitted = self:cursorInZone()
		if hitted then
			local volumeMultiplier = (self._catchProgress + progress) * 2
			Auditor.play("CatchHitted", volumeMultiplier)
			CameraService:punch()
		end

		local mark = hitted and 1 or -1
		self:addProgress(progress * mark)

		Auditor.play("FishingRodReel")
	end, CATCH_ACTION_KEYCODE, CATCH_ACTION_GAMEPAD)
end

function FM._stopListenClick(_: FM)
	Action:unbind(CATCH_ACTION_NAME)
end

return FM :: FM
