local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local RAINBOW_COLORS = {
	Color3.fromRGB(255, 0, 0), -- красный
	Color3.fromRGB(255, 127, 0), -- оранжевый
	Color3.fromRGB(255, 255, 0), -- жёлтый
	Color3.fromRGB(0, 255, 0), -- зелёный
	Color3.fromRGB(0, 255, 255), -- бирюзовый
	Color3.fromRGB(0, 0, 255), -- синий
	Color3.fromRGB(139, 0, 255), -- фиолетовый
}

local TWEEN_INFO = TweenInfo.new(
	0.6, -- длительность одного перехода
	Enum.EasingStyle.Sine,
	Enum.EasingDirection.InOut,
	0,
	false,
	0
)

--/ /-----------------------------------------------/ /--

local function initialize()
	Observers.observeTag(Tags.Rainbowable, function(inst)
		if not inst:IsA("BasePart") then
			return
		end

		local active = true
		local colorIndex = 1

		local sa = inst:FindFirstChildOfClass("SurfaceAppearance")

		-- что будем твинингаем?
		local targetObject
		local targetProperty

		if sa then
			-- SurfaceAppearance имеет Color3 атрибут: Color
			targetObject = sa
			targetProperty = "Color"
		else
			-- fallback — обычный BasePart.Color
			targetObject = inst
			targetProperty = "Color"
		end

		local function tweenNext()
			if not active or not targetObject or not targetObject.Parent then
				return
			end

			-- переход к следующему цвету
			colorIndex += 1
			if colorIndex > #RAINBOW_COLORS then
				colorIndex = 1
			end

			local tween = TweenService:Create(targetObject, TWEEN_INFO, {
				[targetProperty] = RAINBOW_COLORS[colorIndex],
			})

			tween.Completed:Connect(function()
				tween:Destroy()
				if active then
					tweenNext()
				end
			end)

			tween:Play()
		end

		tweenNext()

		return function()
			active = false
		end
	end)
end

--/ /-----------------------------------------------/ /--

task.spawn(initialize)
