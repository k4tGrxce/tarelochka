local Lighting = game:GetService("Lighting")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local CS = {}
CS.BaseFOV = 70
CS.BaseBlur = 0

export type CS = typeof(CS) & {
	_breathingEnabled: boolean,
	_breathTime: number,

	_shakeT: number,
	_shakeDuration: number,
	_shakeAmplitude: number,

	_camConn: RBXScriptConnection?,
	camera: Camera,
}

local BREATH_AMPLITUDE = 0.25
local BREATH_SPEED = 1.5

local SHAKE_AMPLITUDE = 0.3
local SHAKE_DURATION = 0.1

local PUNCH_FOV = -10 -- сила удара (минус = зум внутрь)
local PUNCH_IN = 0.07
local PUNCH_RETURN = 0.28
local PUNCH_SHAKE_TIME = 0.18

function CS.init(self: CS)
	self._breathingEnabled = false
	self._breathTime = 0
	self._shakeT = 0
	self._shakeDuration = 0
	self._shakeAmplitude = 0
	self._camConn = nil

	self.camera = workspace.CurrentCamera
	self.camera.FieldOfView = self.BaseFOV
end

function CS.start(self: CS)
	Observers.observeProperty(workspace, "CurrentCamera", function(camera)
		if camera then
			self.camera = camera
		end
	end)

	self._camConn = RunService.RenderStepped:Connect(function(dt)
		local cam = self.camera
		if not cam then
			return
		end

		-- база текущего кадра (до эффектов)
		local base = cam.CFrame

		-- breathing offset
		local breath = Vector3.zero
		if self._breathingEnabled then
			self._breathTime += dt * BREATH_SPEED
			local x = math.sin(self._breathTime * 1.2) * BREATH_AMPLITUDE * 0.5
			local y = math.cos(self._breathTime) * BREATH_AMPLITUDE
			breath = Vector3.new(x, y, 0)
		end

		-- shake offset (затухающий)
		local shake = Vector3.zero
		if self._shakeT < self._shakeDuration and self._shakeDuration > 0 then
			self._shakeT += dt
			local t = math.clamp(self._shakeT / self._shakeDuration, 0, 1)
			local fade = 1 - t
			local ax = (math.random() - 0.5) * 2 * self._shakeAmplitude * fade
			local ay = (math.random() - 0.5) * 2 * self._shakeAmplitude * fade
			shake = Vector3.new(ax, ay, 0)
		end

		cam.CFrame = base * CFrame.new(breath + shake)
	end)
end

--/ /-----------------------------------------------/ /--

function CS.applyBlur(self: CS, blurAmount: number?, duration: number?)
	local blur = Lighting:FindFirstChildOfClass("BlurEffect")
	if blur then
		Tween.tween(blur, {
			Size = blurAmount or self.BaseBlur,
		}, {
			time = duration,
		})
	end
end

--/ /-----------------------------------------------/ /--

function CS.changeFOV(self: CS, fov: number?, duration: number?)
	Tween.tween(self.camera, { FieldOfView = fov or self.BaseFOV }, {
		time = duration,
		style = Enum.EasingStyle.Quad,
		direction = Enum.EasingDirection.InOut,
	})
end

function CS.popupFOV(self: CS, popupFOV: number, durationIn: number?, durationOut: number?)
	Tween.popup(workspace.CurrentCamera, "FieldOfView", self.BaseFOV, popupFOV, {
		time = durationIn,
		style = Enum.EasingStyle.Back,
		direction = Enum.EasingDirection.In,
	}, {
		time = durationOut,
		style = Enum.EasingStyle.Back,
		direction = Enum.EasingDirection.Out,
	})
end

--/ /-----------------------------------------------/ /--

function CS.enableBreathing(self: CS)
	self._breathingEnabled = true
	self._breathTime = 0
end

function CS.disableBreathing(self: CS)
	self._breathingEnabled = false
end

--/ /-----------------------------------------------/ /--

function CS.applyShake(self: CS, amplitude: number?, duration: number?)
	self._shakeAmplitude = amplitude or SHAKE_AMPLITUDE
	self._shakeDuration = duration or SHAKE_DURATION
	self._shakeT = 0
end

--/ /-----------------------------------------------/ /--

function CS.punch(self: CS)
	local punchFov = math.clamp(self.BaseFOV + PUNCH_FOV, 30, 120)
	self:changeFOV(punchFov, PUNCH_IN)
	self:applyShake(nil, PUNCH_SHAKE_TIME)

	task.delay(PUNCH_IN, function()
		self:changeFOV(nil, PUNCH_RETURN)
	end)
end

return Service(script.Name, CS) :: CS
