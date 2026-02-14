local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local PanelService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.PanelService)

local PB = setmetatable({}, BaseComponent)
PB.__index = PB

export type PB = typeof(PB) & ComponentUtils.Component<{ Mode: "Toggle" | "Show" | "Hide", Panel: string }, GuiButton> & {}

function PB.new(inst: Instance): PB
	local self = setmetatable({}, PB) :: PB
	BaseComponent.constructor(self, inst)
	return self
end

function PB.onStart(self: PB)
	self:connect(self.instance.Activated:Connect(function()
		local mode = self.attributes.Mode
		local panel = `{self.attributes.Panel}Panel`

		if mode == "Toggle" then
			PanelService:toggle(panel)
		elseif mode == "Show" then
			PanelService:show(panel)
		elseif mode == "Open" then
			PanelService:hide(panel)
		end
	end))
end

return Component(script.Name, PB, { ancestorWhiteList = { Players.LocalPlayer } })
