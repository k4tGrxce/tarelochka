local ReplicatedStorage = game:GetService("ReplicatedStorage")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)
local WorkbenchInteraction = require(script.Handlers.WorkbenchInteraction)
local WorkbenchPileRenderer = require(script.Handlers.WorkbenchPileRenderer)
local WorkbenchResourceController = require(script.Handlers.WorkbenchResourceController)
local WorkbenchSignRenderer = require(script.Handlers.WorkbenchSignRenderer)

local W = setmetatable({}, BaseComponent)
W.__index = W

type Component<A, T> = ComponentUtils.Component<A, T>

type WorkbenchResourceController = WorkbenchResourceController.WRC

type WorkbenchPileRenderer = WorkbenchPileRenderer.WPR

type WorkbenchSignRenderer = WorkbenchSignRenderer.WSR

type WorkbenchInteraction = WorkbenchInteraction.WI

export type W = typeof(W) & Component<{}, Model> & {
	_ufoId: string,

	resources: WorkbenchResourceController,
	piles: WorkbenchPileRenderer,
	signs: WorkbenchSignRenderer,
	interaction: WorkbenchInteraction,
}

function W.new(inst: Instance): W
	local self = setmetatable({}, W) :: W
	BaseComponent.constructor(self, inst)
	self._ufoId = UFOUtils.findUfoId(self.instance)

	self.resources = WorkbenchResourceController.new()
	self.interaction = WorkbenchInteraction.new(self.instance)
	self.piles = WorkbenchPileRenderer.new(self.instance)
	self.signs = WorkbenchSignRenderer.new(self.instance)
	return self
end

--/ /-----------------------------------------------/ /--

function W.onStart(self: W)
	self:connect(self.resources.UnitChanged:Connect(function(name, value, oldValue)
		self.piles:update(name, value, oldValue)
		self.signs:update(name, value, oldValue)
	end))

	self.resources:setup(self._ufoId)
	self.interaction:setup(self._ufoId)
	self.signs:setup(self._ufoId)
end

function W.destroy(self: W)
	self.resources:destroy()
	self.interaction:destroy()
	self.signs:destroy()

	BaseComponent.destroy(self)
end

return Component(script.Name, W, { ancestorWhiteList = { workspace.Game } })
