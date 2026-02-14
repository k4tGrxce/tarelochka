local ReplicatedFirst = game:GetService("ReplicatedFirst")

local PileRenderer = require(script.Parent.PileRenderer)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)
local tweenFlash = require(script.Parent.Parent.Utils.tweenFlash)

local HPR = setmetatable({}, PileRenderer)
HPR.__index = HPR

type PileConfig = PileRenderer.PileConfig

export type HPR = PileRenderer.PR & typeof(HPR) & {
	resourcePiles: Folder,
}

function HPR.new(root: BasePart, config: PileConfig): HPR
	local self = setmetatable({}, HPR)
	PileRenderer.constructor(self, root, config)
	self.resourcePiles = (root.Parent :: Model):WaitForChild("ResourcePiles")
	return self :: HPR
end

--/ /-----------------------------------------------/ /--

function HPR.render(self: HPR, value: number)
	local pile = self.resourcePiles:FindFirstChild(self._config.PileName)
	if not pile or not pile:IsA("BasePart") then
		return
	end

	local clamped = math.clamp(value, self._config.RangeMin, self._config.RangeMax)
	local height = clamped * self._config.Per
	local newSize = Vector3.new(pile.Size.X, height, pile.Size.Z)

	Tween.tween(pile, {
		Size = newSize,
	})

	tweenFlash(pile)
end

return table.freeze(HPR) :: HPR
