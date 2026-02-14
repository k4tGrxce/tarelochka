local StarterPlayer = game:GetService("StarterPlayer")

local ActiveReceipt = require(script.Containers.ActiveReceipt)
local ActiveReceiptContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveReceiptContext)
local ActiveReceiptsContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveReceiptsContext)
local ActiveResourcesContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveResourcesContext)
local AvailableResources = require(script.Containers.AvailableResources)
local BasePanel = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BasePanel)
local ReceiptContainer = require(script.Containers.ReceiptContainer)

local WP = setmetatable({}, BasePanel)

type AvailableResources = AvailableResources.AR

type ReceiptContainer = ReceiptContainer.RC

type ActiveReceipt = ActiveReceipt.AR

export type WP = typeof(WP) & BasePanel.BasePanel & {
	activeReceipt: ActiveReceipt,
	availableResources: AvailableResources,
	receiptContainer: ReceiptContainer,
}

function WP.init(self: WP)
	BasePanel.constructor(self, script.Name)
	self.activeReceipt = ActiveReceipt.new(self:get("ActiveReceipt"))
	self.availableResources = AvailableResources.new(self:get("AvailableResources"))
	self.receiptContainer = ReceiptContainer.new(self:get("ReceiptContainer"))
end

function WP.start(self: WP)
	self.activeReceipt:configure()
	self.availableResources:configure()
	self.receiptContainer:configure()

	ActiveResourcesContext.Changed:Connect(function(resources)
		self.availableResources:updateResources(resources)
	end)

	ActiveReceiptsContext.Changed:Connect(function(context)
		if context then
			self.receiptContainer:updateStates(context.States)
		end
	end)

	ActiveReceiptContext.Changed:Connect(function(context)
		self.activeReceipt:updateState(context and context.Id, context and context.State)
	end)
end

return WP :: WP
