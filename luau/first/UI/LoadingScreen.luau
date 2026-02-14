local ReplicatedFirst = game:GetService("ReplicatedFirst")

local Shimmer = require(ReplicatedFirst.Scripts.Packages.Shimmer)
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local LS = {}
LS.__index = LS

export type LS = typeof(LS) & {
	_oldProgress: number,

	gui: ScreenGui,
	canvas: CanvasGroup,
	progressBar: Frame,
	texture: ImageLabel,
	logoFrame: Frame,
	rawLogo: ImageLabel,
	colorfulLogo: ImageLabel,
	logoGradient: UIGradient,
	logoScale: UIScale,
}

function LS.new(gui: ScreenGui): LS
	local self = setmetatable({}, LS)
	self.gui = gui
	self.canvas = gui:WaitForChild("Main")
	self.progressBar = self.canvas:WaitForChild("LoadingProgress"):WaitForChild("Bar")
	self.texture = self.canvas:WaitForChild("Texture")
	self.logoFrame = self.canvas:WaitForChild("LogoFrame")
	self.rawLogo = self.logoFrame:WaitForChild("RawLogo")
	self.colorfulLogo = self.logoFrame:WaitForChild("ColorfulLogo")
	self.logoGradient = self.colorfulLogo:WaitForChild("UIGradient")
	self.logoScale = self.logoFrame:WaitForChild("UIScale")

	self._oldProgress = 0
	return self :: LS
end

--/ /-----------------------------------------------/ /--

function LS.setProgress(self: LS, progress: number)
	self:_updateBar(progress)
	self:_updateLogo(progress)
	self._oldProgress = progress
end

function LS.setLogoScale(self: LS, scale: number)
	Tween.tween(self.logoScale, { Scale = scale }, {
		time = 1,
		style = Enum.EasingStyle.Back,
		direction = Enum.EasingDirection.Out,
	})
end

function LS.setGroupTransparency(self: LS, transp: number)
	Tween.tween(self.canvas, { GroupTransparency = transp }, { time = 1 })
end

function LS.setParent(self: LS, parent: Instance)
	self.gui.Parent = parent
end

function LS.setTextureTransparency(self: LS, transp: number)
	Tween.tween(self.texture, { ImageTransparency = transp }, {
		time = 1,
		style = Enum.EasingStyle.Linear,
	})
end

function LS.popupLogo(self: LS)
	Tween.popup(self.logoScale, "Scale", 1, 1.25, {
		time = 0.5,
		style = Enum.EasingStyle.Back,
		direction = Enum.EasingDirection.In,
	}, {
		time = 0.5,
		style = Enum.EasingStyle.Back,
		direction = Enum.EasingDirection.Out,
	})
end

function LS.shime(self: LS)
	Shimmer.once(self.progressBar, { time = 1 })
end

--/ /-----------------------------------------------/ /--

function LS._updateBar(self: LS, progress: number)
	self.progressBar.Size = UDim2.fromScale(progress, self.progressBar.Size.Y.Scale)
end

function LS._updateLogo(self: LS, progress: number)
	progress = math.clamp(progress, 0, 1)
	local left = math.clamp(progress - 0.001, 0, 1)

	self.logoGradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 0),
		NumberSequenceKeypoint.new(left, 0),
		NumberSequenceKeypoint.new(progress, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
end

return table.freeze(LS) :: LS
