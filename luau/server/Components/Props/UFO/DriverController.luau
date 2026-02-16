local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local UFOControlService = require(ServerScriptService.Server.Services.Domains.UFO.UFOControlService)
local DC = {}
DC.__index = DC

export type DC = typeof(DC) & {
	_scope: Scope.Scope,
	_driver: Player?,
	ufo: Model,
	seat: VehicleSeat,
}

function DC.new(ufo: Model, scope: Scope.Scope): DC
	local self = setmetatable({}, DC)
	self._scope = scope
	self._driver = nil
	self.ufo = ufo
	self.seat = ufo:FindFirstChild("VehicleSeat", true)
	return self :: DC
end

function DC.onStart(self: DC)
	self._scope:add(Observers.observeProperty(self.seat, "Occupant", function(hum)
		if hum then
			local char = hum.Parent
			local player = char and Players:GetPlayerFromCharacter(char)

			if player then
				self._driver = player
				self:_onDriverEntered(player)
			end
		else
			if self._driver then
				self:_onDriverExited()
				self._driver = nil
			end
		end
	end))
end

function DC._onDriverEntered(self: DC, player: Player)
	UFOControlService:control(self.ufo, player)
end

function DC._onDriverExited(self: DC)
	UFOControlService:release(self.ufo)
end

return table.freeze(DC) :: DC
