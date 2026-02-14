local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local BaseZone = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseZone)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local Merchant = setmetatable({}, BaseComponent)
Merchant.__index = Merchant

export type Merchant = typeof(Merchant) & ComponentUtils.Component<{}, Instance> & {
	zone: BaseZone.BaseZone,
}

local MERCHANT_PANEL_NAME = "MerchantPanel"

function Merchant.new(inst: Instance): Merchant
	local self = setmetatable({}, Merchant) :: Merchant
	BaseComponent.constructor(self, inst)

	self.zone = BaseZone.new(self.instance:WaitForChild("PadZone"))
	self:connect(self.zone.localPlayerEntered:Connect(function()
		Signals.Merchant.PlayerEntered:Fire()
		Signals.Panel.Show:Fire(MERCHANT_PANEL_NAME)
	end))
	self:connect(self.zone.localPlayerExited:Connect(function()
		Signals.Merchant.PlayerExited:Fire()
		Signals.Panel.Hide:Fire(MERCHANT_PANEL_NAME)
	end))

	self:attach(Observers.observeAttribute(self.instance, "RemainingTime", function(seconds)
		Signals.Merchant.RemainingTimeChanged:Fire(seconds)
	end))

	return self
end

function Merchant.destroy(self: Merchant)
	self.zone.localPlayerExited:Fire()
	self.zone:destroy()

	BaseComponent.destroy(self)
end

return Component(script.Name, Merchant, { ancestorWhiteList = { workspace.Game } })
