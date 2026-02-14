local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local LootService = require(ServerScriptService.Server.Services.Core.LootService)

local CS = setmetatable({}, BaseComponent)
CS.__index = CS

export type CS = typeof(CS) & ComponentUtils.Component<{
	Interval: number,
}, BasePart> & {
	model: Model?,
	_ancChangedConn: RBXScriptConnection?,
}

local DEFAULT_INTERVAL = 30

function CS.new(inst: Model): CS
	local self = setmetatable({}, CS) :: CS
	BaseComponent.constructor(self, inst)
	self.instance.Transparency = 1
	return self
end

function CS.onStart(self: CS)
	self:spawnCurrency()
end

--/ /-----------------------------------------------/ /--

function CS.spawnCurrency(self: CS)
	local model = LootService:spawn(self.instance.Name, self.instance.CFrame)
	if not model then
		return
	end

	self.model = model
	self._ancChangedConn = model.AncestryChanged:Connect(function(_, newParent)
		if newParent == nil then
			self.model = nil

			if self._ancChangedConn then
				self._ancChangedConn:Disconnect()
				self._ancChangedConn = nil
			end

			task.delay(self.attributes.Interval or DEFAULT_INTERVAL, self.spawnCurrency, self)
		end
	end)
end

return Component(script.Name, CS, { ancestorWhiteList = { workspace.Game } })
