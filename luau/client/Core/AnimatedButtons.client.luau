local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Auditor = require(ReplicatedStorage.Shared.Modules.Auditor)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local HOVER_SIZE_MULTIPLIER = 1.1
local CLICK_SIZE_MULTIPLIER = 1.1

local HOVER_OPTIONS = {
	time = 0.15,
	style = Enum.EasingStyle.Back,
	direction = Enum.EasingDirection.Out,
}
local CLICK_OPTIONS = {
	time = 0.1,
	style = Enum.EasingStyle.Back,
	direction = Enum.EasingDirection.InOut,
}

local PARENTS = {
	workspace,
	Players.LocalPlayer,
}

local function connectButton(btn: GuiButton): () -> ()
	local uiscale = btn:FindFirstChildOfClass("UIScale")
	if uiscale then
		uiscale.Name = "UIScale [+Animations]"
	else
		uiscale = Instance.new("UIScale")
		uiscale.Name = "UIScale [Full Animated]"
		uiscale.Parent = btn
	end

	local onEnter = function()
		Auditor.play("Hover")
		Tween.tween(uiscale, { Scale = HOVER_SIZE_MULTIPLIER }, HOVER_OPTIONS)
	end
	local onLeave = function()
		Tween.tween(uiscale, { Scale = 1 }, HOVER_OPTIONS)
	end

	local onDown = function()
		Auditor.play("Click")
		Tween.tween(uiscale, { Scale = 1 / CLICK_SIZE_MULTIPLIER }, CLICK_OPTIONS)
	end
	local onUp = function()
		Tween.tween(uiscale, { Scale = HOVER_SIZE_MULTIPLIER }, CLICK_OPTIONS)
	end

	local scope = Scope.new()
	scope:add(btn.MouseEnter:Connect(onEnter))
	scope:add(btn.MouseLeave:Connect(onLeave))

	scope:add(btn.MouseButton1Down:Connect(onDown))
	scope:add(btn.MouseButton1Up:Connect(onUp))

	scope:add(btn.MouseButton2Down:Connect(onDown))
	scope:add(btn.MouseButton2Up:Connect(onUp))

	return function()
		scope:cleanup()
	end
end

local function init()
	for _, parent in ipairs(PARENTS) do
		Observers.observeDescendants(parent, function(inst)
			if not inst:IsA("GuiButton") then
				return
			end

			return connectButton(inst)
		end)
	end
end

task.spawn(init)
