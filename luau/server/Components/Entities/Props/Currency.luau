local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Creator = require(ReplicatedStorage.Shared.Modules.Creator)
local CurrencyService = require(ServerScriptService.Server.Services.Core.CurrencyService)

local C = setmetatable({}, BaseComponent)
C.__index = C

export type C = typeof(C) & ComponentUtils.Component<{
	C: string,
	Value: number,
}, Instance> & {
	_collected: boolean,
	prompt: ProximityPrompt,
}

--/ /-----------------------------------------------/ /--

function C.new(inst: Instance): C
	local self = setmetatable({}, C) :: C
	BaseComponent.constructor(self, inst)
	self._collected = false
	self.prompt = Creator.createPrompt(self.instance, {
		ObjectText = `{self.attributes.Currency}`,
		ActionText = "Collect?",
		HoldDuration = 0,
		Style = Enum.ProximityPromptStyle.Custom,
	})
	return self
end

function C.onStart(self: C)
	self:connect(self.prompt.Triggered:Connect(function(player: Player)
		self:_onTriggered(player)
	end))
end

--/ /-----------------------------------------------/ /--

function C._onTriggered(self: C, player: Player)
	if self._collected then
		return
	end
	self._collected = true

	CurrencyService:collect(player, self.instance)
end

return Component(script.Name, C, { ancestorWhiteList = { workspace.Game } })
