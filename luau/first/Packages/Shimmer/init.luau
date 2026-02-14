local TweenService = game:GetService("TweenService")

local Constructor, Shimmer = {}, {}
Shimmer.__index = Shimmer

type Constructor = typeof(Constructor)

export type ShimmerOptions = {
	time: number?,
	style: Enum.EasingStyle?,
	direction: Enum.EasingDirection?,
	repeatCount: number?,
	reverses: boolean?,
	delayTime: number?,
}

export type ShimmerOnceOptions = {
	time: number?,
	style: Enum.EasingStyle?,
	direction: Enum.EasingDirection?,
}

export type Shimmer = typeof(Shimmer) & {
	_tween: Tween?,
	_frame: Frame?,
	_gradient: UIGradient?,
	_corner: UICorner?,
}

--[[
Playback state of the shimmer
]]
--
Shimmer.PlaybackState = nil

local DEFAULTS = {
	time = 1.5,
	delayTime = 0,
}

--/ /-----------------------------------------------/ /--

local function createShimmer(parent: GuiObject): Frame
	-- Create a new frame to hold the shimmer
	local frame = Instance.new("Frame")
	frame.Name = "UIShimmer"
	frame.BackgroundColor3 = Color3.fromRGB(255, 255, 255)
	frame.BackgroundTransparency = 0
	frame.ClipsDescendants = true
	frame.ZIndex = parent.ZIndex
	frame.Size = UDim2.fromScale(1, 1)
	frame.AnchorPoint = Vector2.new(0.5, 0.5)
	frame.Position = UDim2.fromScale(0.5, 0.5)
	frame.BorderSizePixel = 0
	frame.Visible = false
	frame.Parent = parent

	-- Update the corner radius of the frame when the UICorner or Parent changes
	local function updateCornerRadius()
		local parentCorner = frame.Parent and frame.Parent:FindFirstChildOfClass("UICorner")
		if parentCorner then
			local corner = Instance.new("UICorner")
			corner.CornerRadius = parentCorner.CornerRadius
			corner.Parent = frame

			-- Update the corner radius of the frame when the UICorner changes
			corner:GetPropertyChangedSignal("CornerRadius"):Connect(updateCornerRadius)
		end
	end
	frame:GetPropertyChangedSignal("Parent"):Connect(updateCornerRadius)
	updateCornerRadius()

	-- Update the size of the frame when the UIPadding changes
	local function updatePaddingOffset()
		local padding = frame.Parent and frame.Parent:FindFirstChildOfClass("UIPadding")
		if padding then
			local widthScale = padding.PaddingLeft.Scale + padding.PaddingRight.Scale
			local heightScale = padding.PaddingTop.Scale + padding.PaddingBottom.Scale
			local widthOffset = padding.PaddingLeft.Offset + padding.PaddingRight.Offset
			local heightOffset = padding.PaddingTop.Offset + padding.PaddingBottom.Offset
			local heightDiffOffset = padding.PaddingTop.Offset - padding.PaddingBottom.Offset
			local widthDiffOffset = padding.PaddingLeft.Offset - padding.PaddingRight.Offset
			local widthSize = 1 / (1 - widthScale)
			local heightSize = 1 / (1 - heightScale)

			frame.Size = UDim2.new(widthSize, widthOffset, heightSize, heightOffset)

			-- Update the position of the frame so it is centered
			frame.Position = UDim2.new(0.5, -widthDiffOffset / 2, 0.5, -heightDiffOffset / 2)

			-- Update the padding offset when the UIPadding changes
			padding:GetPropertyChangedSignal("PaddingLeft"):Connect(updatePaddingOffset)
			padding:GetPropertyChangedSignal("PaddingRight"):Connect(updatePaddingOffset)
			padding:GetPropertyChangedSignal("PaddingTop"):Connect(updatePaddingOffset)
			padding:GetPropertyChangedSignal("PaddingBottom"):Connect(updatePaddingOffset)
		end
	end
	frame:GetPropertyChangedSignal("Parent"):Connect(updatePaddingOffset)
	updatePaddingOffset()

	-- Create a new gradient for the frame
	local gradient = Instance.new("UIGradient")
	gradient.Rotation = 15
	gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
	gradient.Transparency = NumberSequence.new({
		NumberSequenceKeypoint.new(0, 1),
		NumberSequenceKeypoint.new(0.15, 1),
		NumberSequenceKeypoint.new(0.5, 0.55),
		NumberSequenceKeypoint.new(0.85, 1),
		NumberSequenceKeypoint.new(1, 1),
	})
	gradient.Offset = Vector2.new(-1, 0)
	gradient.Parent = frame

	return frame
end

--/ /-----------------------------------------------/ /--

function Constructor.new(parent: GuiObject, opts: ShimmerOptions?): Shimmer
	local o: ShimmerOptions = opts or {}
	assert(typeof(parent) == "Instance" and parent:IsA("GuiObject"), "Invalid parent argument. Expected GuiObject.")

	local time = o.time or DEFAULTS.time
	assert(typeof(time) == "number", "Invalid time argument. Expected number.")

	local style = o.style or Enum.EasingStyle.Linear
	assert(typeof(style) == "EnumItem" and style.EnumType == Enum.EasingStyle, "Invalid style argument. Expected EasingStyle enum.")

	local direction = o.direction or Enum.EasingDirection.InOut
	assert(typeof(direction) == "EnumItem" and direction.EnumType == Enum.EasingDirection, "Invalid direction argument. Expected EasingDirection enum.")

	local repeatCount = o.repeatCount or -1
	assert(typeof(repeatCount) == "number", "Invalid repeatCount argument. Expected number.")

	local reverses = o.reverses or false
	assert(typeof(reverses) == "boolean", "Invalid reverses argument. Expected boolean.")

	local delayTime = o.delayTime or DEFAULTS.delayTime
	assert(typeof(delayTime) == "number", "Invalid delayTime argument. Expected number.")

	local self = setmetatable({}, Shimmer) :: any

	-- Create the shimmer frame and animation
	local shimmer = createShimmer(parent)
	self._frame = shimmer
	self._gradient = shimmer:FindFirstChildOfClass("UIGradient")
	self._corner = shimmer:FindFirstChildOfClass("UICorner")

	-- Create the tween
	self._tween = TweenService:Create(self._gradient, TweenInfo.new(time, style :: Enum.EasingStyle, direction :: Enum.EasingDirection, repeatCount, reverses, delayTime), {
		Offset = Vector2.new(1, 0),
	})

	-- Setup tween completion callback. Under default constants this will never be called as the tween will repeat infinitely
	self._tween.Completed:Connect(function()
		self:_TweenCompleted()
	end)

	return self :: Shimmer
end

function Constructor.once(parent: GuiObject, opts: ShimmerOnceOptions?)
	local o: ShimmerOnceOptions = opts or {}
	local shimmer = Constructor.new(parent, {
		time = o.time,
		style = o.style,
		direction = o.direction,
	})
	shimmer:Play()

	task.delay(o.time or (DEFAULTS.time + DEFAULTS.delayTime), function()
		shimmer:Destroy()
	end)
end

--/ /-----------------------------------------------/ /--

-- Get the shimmer frame
function Shimmer.GetFrame(self: Shimmer): Frame
	return self._frame :: Frame
end

-- Get the shimmer gradient
function Shimmer.GetGradient(self: Shimmer): UIGradient
	return self._gradient :: UIGradient
end

-- Get the ui corner of the shimmer frame
function Shimmer.GetCorner(self: Shimmer): UICorner
	return self._corner :: UICorner
end

-- Start shimmering
function Shimmer.Play(self: Shimmer)
	self.PlaybackState = Enum.PlaybackState.Begin
	if self._frame then
		self._frame.Visible = true
	end
	if self._tween then
		self._tween:Play()
	end
	self.PlaybackState = Enum.PlaybackState.Playing
end

--[[
Pause shimmering
]]
--
function Shimmer.Pause(self: Shimmer)
	if self.PlaybackState == Enum.PlaybackState.Playing then
		if self._tween then
			self._tween:Pause()
		end
		self.PlaybackState = Enum.PlaybackState.Paused
	end
end

--[[
Cancel shimmering
]]
--
function Shimmer.Cancel(self: Shimmer)
	if self._tween then
		self._tween:Cancel()
	end
	if self._frame then
		self._frame.Visible = false
	end
	self.PlaybackState = Enum.PlaybackState.Cancelled
end

--[[ 
Destroy shimmer and cleanup all resources
]]
function Shimmer.Destroy(self: Shimmer)
	-- stop animation
	if self._tween then
		pcall(function()
			self._tween:Cancel()
		end)
	end

	-- remove frame
	if self._frame then
		self._frame:Destroy()
	end

	-- cleanup references
	self._tween = nil
	self._gradient = nil
	self._corner = nil
	self._frame = nil

	self.PlaybackState = Enum.PlaybackState.Cancelled
end

--/ /-----------------------------------------------/ /--

function Shimmer._TweenCompleted(self: Shimmer)
	if self._frame then
		self._frame.Visible = false
	end
	self.PlaybackState = Enum.PlaybackState.Completed
end

return table.freeze(Constructor) :: Constructor
