local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Creator = require(ReplicatedStorage.Shared.Modules.Creator)
local PanelService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.PanelService)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local UFOReceiptService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.UFO.UFOReceiptService)
local UFOResourceService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Domains.UFO.UFOResourceService)

local WI = {}
WI.__index = WI

export type WI = typeof(WI) & {
	scope: Scope.Scope,
	workbench: Model,
	prompt: ProximityPrompt,
}

function WI.new(workbench: Model): WI
	local self = setmetatable({}, WI)
	self.scope = Scope.new()
	self.workbench = workbench

	local root = workbench:WaitForChild("RootPart")
	local parent = root:FindFirstChildWhichIsA("Attachment", true) or workbench

	self.prompt = Creator.createPrompt(parent, {
		ObjectText = "Workbench",
		ActionText = "Craft?",
		HoldDuration = 0.3,
		Style = Enum.ProximityPromptStyle.Custom,
	})

	return self :: WI
end

--/ /-----------------------------------------------/ /--

function WI.setup(self: WI, ufoId: string)
	self.scope:add(self.prompt.Triggered:Connect(function()
		UFOReceiptService:setActiveReceiptsOf(ufoId)
		UFOResourceService:setActiveResourcesOf(ufoId)

		PanelService:toggle("WorkbenchPanel")
	end))
end

function WI.destroy(self: WI)
	self.scope:cleanup()
	self.prompt:Destroy()
end

return table.freeze(WI) :: WI
