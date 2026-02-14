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

local DEFAULT_INTERVAL = 60

--/ /-----------------------------------------------/ /--

function CS.new(inst: BasePart): CS
	local self = setmetatable({}, CS) :: CS
	BaseComponent.constructor(self, inst)
	return self
end

function CS.onStart(self: CS)
	self.instance.Transparency = 1
	self.instance.CanCollide = false
	self.instance.CanQuery = false
	self.instance.CanTouch = false
	self:spawnChest()
end

--/ /-----------------------------------------------/ /--

function CS.spawnChest(self: CS)
	if self.model then
		return
	end

	local chest = LootService:spawn(self.instance.Name, self.instance.CFrame)
	if not chest then
		return
	end

	self.model = chest

	self._ancChangedConn = chest.AncestryChanged:Connect(function(_, newParent)
		if newParent ~= nil then
			return
		end

		-- сундук исчез (открыт / уничтожен)
		self.model = nil

		if self._ancChangedConn then
			self._ancChangedConn:Disconnect()
			self._ancChangedConn = nil
		end

		task.delay(self.attributes.Interval or DEFAULT_INTERVAL, self.spawnChest, self)
	end)
end

return Component(script.Name, CS, {
	ancestorWhiteList = { workspace.Game },
})
