local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local UFOResourceService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.UFO.UFOResourceService)

local WRC = {}
WRC.__index = WRC

export type WRC = typeof(WRC) & {
	_cache: { [string]: number },
	scope: Scope.Scope,
	UnitChanged: Signal.Signal<string, number, number>,
}

function WRC.new(): WRC
	local self = setmetatable({}, WRC)
	self._cache = {}
	self.scope = Scope.new()
	self.UnitChanged = Signal.new()
	return self :: WRC
end

--/ /-----------------------------------------------/ /--

function WRC.setup(self: WRC, ufoId: string)
	for name, value in pairs(UFOResourceService:getResources(ufoId)) do
		self:_applyChange(name, value)
	end

	self.scope:add(UFOResourceService.UnitChanged:Connect(function(uId, name, newValue)
		if ufoId == uId then
			self:_applyChange(name, newValue)
		end
	end))
end

--/ /-----------------------------------------------/ /--

function WRC._applyChange(self, name: string, value: number)
	local old = self._cache[name] or 0
	if old == value then
		return
	end

	self._cache[name] = value
	self.UnitChanged:Fire(name, value, old)
end

return table.freeze(WRC) :: WRC
