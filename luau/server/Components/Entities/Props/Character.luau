local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)

local Character = setmetatable({}, BaseComponent)
Character.__index = Character

export type Character = typeof(Character) & ComponentUtils.Component<{}, Model> & {
	_confusionTask: thread?,
	root: BasePart,
	humanoid: Humanoid,
}

function Character.new(inst: Instance): Character
	local self = setmetatable({}, Character) :: Character
	BaseComponent.constructor(self, inst)

	self.root = self.instance.PrimaryPart :: BasePart
	self.humanoid = self.instance:FindFirstChild("Humanoid")

	self:attach(Observers.observeAttribute(self.instance, "_Confused", function(endTime)
		if self._confusionTask then
			task.cancel(self._confusionTask)
		end

		self:applyConfusion()

		local duration = math.max(endTime - os.time(), 0)
		self._confusionTask = task.delay(duration, function()
			self.instance:SetAttribute("_Confused", nil)
			self._confusionTask = nil
		end)

		return function()
			if self._confusionTask then
				task.cancel(self._confusionTask)
				self._confusionTask = nil
			end

			self:removeConfusion()
		end
	end))

	return self
end

function Character.applyConfusion(self: Character)
	self.humanoid.PlatformStand = true

	Effecter.applyCharacterVFX(self.instance, "Confused-01")
end

function Character.removeConfusion(self: Character)
	self.humanoid.PlatformStand = false

	Effecter.clearCharacterVFX(self.instance)
end

return Component(script.Name, Character, { ancestorWhiteList = { workspace.Game } })
