local ReplicatedFirst = game:GetService("ReplicatedFirst")

local PileRenderer = require(script.Parent.PileRenderer)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)
local tweenFlash = require(script.Parent.Parent.Utils.tweenFlash)

local RPR = setmetatable({}, PileRenderer)
RPR.__index = RPR

type PileConfig = PileRenderer.PileConfig

export type RPR = PileRenderer.PR & typeof(RPR) & {
	resourcePiles: Folder,
}

function RPR.new(root: BasePart, config: PileConfig): RPR
	local self = setmetatable({}, RPR)
	PileRenderer.constructor(self, root, config)
	self.resourcePiles = (root.Parent :: Model):WaitForChild("ResourcePiles")
	return self :: RPR
end

function RPR.render(self: RPR, value: number)
	local modelName = self._config.ModelName
	local partName = self._config.PartName
	local per = self._config.Per
	local minV = self._config.RangeMin
	local maxV = self._config.RangeMax

	local model = self.resourcePiles:FindFirstChild(modelName)
	if not model then
		return
	end
	local roll: BasePart? = model:FindFirstChild(partName)
	if not roll or not roll:IsA("BasePart") then
		return
	end

	local clamped = math.clamp(value, minV, maxV)
	local baseX = roll.Size.X
	local newY = math.max(0.05, clamped * per)
	local newZ = math.max(0.05, clamped * per)

	Tween.tween(roll, { Size = Vector3.new(baseX, newY, newZ) })
	tweenFlash(roll)
end

return table.freeze(RPR) :: RPR
