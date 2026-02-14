local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Animationer = require(ReplicatedStorage.Shared.Packages.Animationer)
local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local E = setmetatable({}, BaseComponent)
E.__index = E

type Component<A, T> = ComponentUtils.Component<A, T>

export type E = typeof(E) & Component<{
	DeleteOnDied: boolean?,
	Type: string,
	Mode: string,
}, Model> & {
	humanoid: Humanoid,
	animationer: Animationer.Animationer,
}

function E.new(inst: Instance): E
	local self = setmetatable({}, E) :: E
	BaseComponent.constructor(self, inst)
	self.humanoid = self.instance:WaitForChild("Humanoid")
	local animator = self.humanoid:WaitForChild("Animator")
	self.animationer = Animationer.new(animator, { script.Name, self.attributes.Type })
	return self
end

function E.onStart(self: E)
	self:attach(Observers.observeAttribute(self.instance, "Mode", function(mode)
		local track = self.animationer:play(mode)

		local speed = 1
		if mode == "Run" or mode == "Walk" then
			speed = track.Length / self.humanoid.WalkSpeed
		end

		if track then
			track:AdjustSpeed(speed)
		end
	end))

	self:connect(self.humanoid.Died:Once(function()
		if self.attributes.DeleteOnDied then
			Tween.tweenAllParts(self.instance, { Transparency = 1 }, { includeRoot = false })
		end
		self.animationer:stopAll()
	end))
end

return Component(script.Name, E, { ancestorWhiteList = { workspace.Game } })
