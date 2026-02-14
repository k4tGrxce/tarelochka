local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local CS = {}
CS.CharacterChanged = Signal.new() :: Signal.Signal<Model>
CS.HealthChanged = Signal.new() :: Signal.Signal<number, number, number>

export type CS = typeof(CS) & {
	character: Model?,
	humanoid: Humanoid?,
	_connections: { RBXScriptConnection },
	_observers: { () -> () },
}

--/ /-----------------------------------------------/ /--

function CS.init(self: CS)
	self.character = nil
	self.humanoid = nil
	self._connections = {}
	self._observers = {}

	Observers.observeCharacter(function(_: Player, character: Model)
		self:_onCharacterAdded(character)
		return function()
			self:_onCharacterRemoving()
		end
	end)
end

function CS.getCharacter(self: CS): Model?
	return self.character
end

function CS.getHealth(self: CS): (number, number, number)
	if not self.humanoid then
		return 100, 100, 1
	end

	return self.humanoid.Health, self.humanoid.MaxHealth, math.clamp(self.humanoid.Health / self.humanoid.MaxHealth, 0, 1)
end

function CS._addConnection(self: CS, conn: RBXScriptConnection)
	table.insert(self._connections, conn)
end

function CS._clearConnections(self: CS)
	for _, conn in ipairs(self._connections) do
		conn:Disconnect()
	end
end

function CS._addObserver(self: CS, observer: () -> ()): CS
	table.insert(self._observers, observer)
	return self
end

function CS._cleanupObservers(self: CS)
	for _, cleanup in ipairs(self._observers) do
		cleanup()
	end
	self._observers = {}
end

function CS._onCharacterRemoving(self: CS)
	self:_cleanupObservers()
	self:_clearConnections()
end

function CS._onCharacterAdded(self: CS, character: Model)
	local hum = character:FindFirstChildOfClass("Humanoid")
	if hum then
		local onHpChanged = function()
			local hp, max, procent = self:getHealth()
			if hp <= 0 then
				Signals.Character.Died:Fire()
			end

			self.HealthChanged:Fire(hp, max, procent)
		end

		self:_addObserver(Observers.observeProperty(hum, "Health", onHpChanged)):_addObserver(Observers.observeProperty(hum, "MaxHealth", onHpChanged))
	end

	self.humanoid = hum
	self.character = character

	self.CharacterChanged:Fire(character)
end

return Service(script.Name, CS) :: CS
