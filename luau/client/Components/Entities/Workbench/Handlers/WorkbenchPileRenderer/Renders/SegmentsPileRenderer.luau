local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local PileRenderer = require(script.Parent.PileRenderer)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)
local tweenFlash = require(script.Parent.Parent.Utils.tweenFlash)

local SPR = setmetatable({}, PileRenderer)
SPR.__index = SPR

type PileConfig = PileRenderer.PileConfig

export type SPR = PileRenderer.PR & typeof(SPR) & {
	resourcePiles: Folder,
}

--/ /-----------------------------------------------/ /--

local function getNumericChildrenSorted(folder: Instance): { Instance }
	local t = {}
	for _, ch in ipairs(folder:GetChildren()) do
		local n = tonumber(ch.Name)
		if n then
			table.insert(t, { n = n, inst = ch })
		end
	end
	table.sort(t, function(a, b)
		return a.n < b.n
	end)
	local out = {}
	for _, v in ipairs(t) do
		table.insert(out, v.inst)
	end
	return out
end

--/ /-----------------------------------------------/ /--

function SPR.new(root: BasePart, config: PileConfig): SPR
	local self = setmetatable({}, SPR)
	PileRenderer.constructor(self, root, config)
	self.resourcePiles = (root.Parent :: Model):WaitForChild("ResourcePiles")
	return self :: SPR
end

--/ /-----------------------------------------------/ /--

function SPR.render(self: SPR, value: number)
	local folderName = self._config.FolderName
	local minV = self._config.RangeMin
	local maxV = self._config.RangeMax

	local folder: Folder? = self.resourcePiles:FindFirstChild(folderName)
	if not folder or not folder:IsA("Folder") then
		return
	end

	local segments = getNumericChildrenSorted(folder)
	local count = #segments
	if count == 0 then
		return
	end

	local visibleCount = 0
	if value >= minV then
		local t = math.clamp((value - minV) / math.max(1, (maxV - minV)), 0, 1)
		visibleCount = math.max(1, math.ceil(t * count))
	end
	visibleCount = math.clamp(visibleCount, 0, count)

	for i, seg in ipairs(segments) do
		local isVisible = i <= visibleCount
		Scanner.toggleEmitters(seg, isVisible)
		Scanner.toggleLights(seg, isVisible)

		local transp = isVisible and 0 or 1
		Tween.tweenAllParts(seg, { Transparency = transp }, { includeRoot = true })

		tweenFlash(seg)
	end
end

return table.freeze(SPR) :: SPR
