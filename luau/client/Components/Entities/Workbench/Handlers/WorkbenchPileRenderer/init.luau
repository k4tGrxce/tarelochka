local HeightPileRenderer = require(script.Renders.HeightPileRenderer)
local PileConfigs = require(script.Data.PileConfigs)
local PileRenderer = require(script.Renders.PileRenderer)
local RollPileRenderer = require(script.Renders.RollPileRenderer)
local SegmentsPileRenderer = require(script.Renders.SegmentsPileRenderer)

local WPR = {}
WPR.__index = WPR

type PileRenderer = PileRenderer.PR

export type WPR = typeof(WPR) & {
	_renderers: { [string]: PileRenderer },
	workbench: Model,
}

function WPR.new(workbench: Model): WPR
	local self = setmetatable({}, WPR)
	self.workbench = workbench

	local root = workbench:WaitForChild("RootPart")
	self._renderers = {
		Wood = HeightPileRenderer.new(root, PileConfigs.Wood),
		Scrap = HeightPileRenderer.new(root, PileConfigs.Scrap),
		Fabric = RollPileRenderer.new(root, PileConfigs.Fabric),
		AlienComponent = SegmentsPileRenderer.new(root, PileConfigs.AlienComponent),
		RainbowComponent = SegmentsPileRenderer.new(root, PileConfigs.RainbowComponent),
	}

	return self :: WPR
end

--/ /-----------------------------------------------/ /--

function WPR.update(self: WPR, name: string, value: number)
	local r = self._renderers[name]
	if r then
		r:render(value)
	end
end

return table.freeze(WPR) :: WPR
