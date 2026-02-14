local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)

local log = Logger.new(script.Name)
local templater = Templater.new(ReplicatedStorage:FindFirstChild("Assets"):FindFirstChild("UI"):FindFirstChild("UIGradients"), true)

local Colorator = {}
Colorator.__index = Colorator

local BASE_COLORS = {
	[1] = Color3.fromRGB(140, 255, 0),
	[2] = Color3.fromRGB(255, 222, 0),
	[3] = Color3.fromRGB(255, 46, 0),
}

--/ /-----------------------------------------------/ /--

local function performColor(progress: number, c1: Color3, c2: Color3, c3: Color3): Color3
	progress = math.clamp(progress, 0, 1)

	if progress <= 0.5 then
		-- первая половина: от c1 к c2
		local t = progress / 0.5
		return c1:Lerp(c2, t)
	else
		-- вторая половина: от c2 к c3
		local t = (progress - 0.5) / 0.5
		return c2:Lerp(c3, t)
	end
end

--/ /-----------------------------------------------/ /--

function Colorator.performColor(progress: number): Color3
	return performColor(progress, BASE_COLORS[3], BASE_COLORS[2], BASE_COLORS[1])
end

function Colorator.createGradient(colors: { Color3 }, rotation: number?, offset: Vector2?): UIGradient
	local gradient = Instance.new("UIGradient")

	-- keypoints равномерно по [0..1]
	local n = #colors
	if n == 0 then
		-- дефолт: белый
		gradient.Color = ColorSequence.new(Color3.new(1, 1, 1))
	else
		local keypoints = table.create(math.max(n, 2))
		if n == 1 then
			keypoints[1] = ColorSequenceKeypoint.new(0, colors[1])
			keypoints[2] = ColorSequenceKeypoint.new(1, colors[1])
		else
			for i = 1, n do
				local t = (i - 1) / (n - 1)
				keypoints[i] = ColorSequenceKeypoint.new(t, colors[i])
			end
		end
		gradient.Color = ColorSequence.new(keypoints)
	end

	gradient.Transparency = NumberSequence.new(0)
	if rotation ~= nil then
		gradient.Rotation = rotation
	end
	if offset ~= nil then
		gradient.Offset = offset
	end

	return gradient
end

function Colorator.findGradient(target: Instance): UIGradient?
	return target:FindFirstChildOfClass("UIGradient") :: UIGradient?
end

function Colorator.replaceGradientWithClone(target: Instance, sourceGradient: UIGradient): UIGradient
	local clone = sourceGradient:Clone()
	local old = Colorator.findGradient(target)
	if old then
		old:Destroy()
	end
	clone.Parent = target
	return clone
end

function Colorator.replaceGradientFrom(source: Instance, target: Instance): UIGradient?
	local template = Colorator.findGradient(source)
	if not template then
		return nil
	end
	return Colorator.replaceGradientWithClone(target, template)
end

function Colorator.replaceGradientWithColors(target: Instance, colors: { Color3 }, rotation: number?, offset: Vector2?): UIGradient
	local grad = Colorator.createGradient(colors, rotation, offset)
	local old = Colorator.findGradient(target)
	if old then
		old:Destroy()
	end
	grad.Parent = target
	return grad
end

function Colorator.applyGradient(target: Instance, name: string): UIGradient?
	if not target then
		log:warn("Target is nil!")
		return nil
	end

	local template = templater:clone(name)
	if not template or not template:IsA("UIGradient") then
		return nil
	end

	local old = target:FindFirstChildOfClass("UIGradient")
	if old then
		old:Destroy()
	end

	local clone = template:Clone()
	clone.Parent = target
	return clone
end

function Colorator.applyTaggedGradient(target: Instance, tag: string): UIGradient?
	return Colorator.applyGradient(target, `UIGradient [{tag}]`)
end

--/ /-----------------------------------------------/ /--

function Colorator.new(c1: Color3, c2: Color3, c3: Color3)
	local self = setmetatable({}, Colorator)
	self._c1 = c1
	self._c2 = c2
	self._c3 = c3
	return self
end

function Colorator:perform(progress: number): Color3
	return performColor(progress, self._c3, self._c2, self._c1)
end

return table.freeze(Colorator)
