local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Creator = require(ReplicatedStorage.Shared.Modules.Creator)
local HoverInfo = require(StarterPlayer.StarterPlayerScripts.Client.UI.Billboards.HoverInfo)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local HS = {}

export type HS = typeof(HS) & {
	hoverInfo: HoverInfo.HoverInfo,
	highlight: Highlight,
}

function HS.init(self: HS)
	self.hoverInfo = HoverInfo.new()
	self.highlight = Creator.createHighlight(script, {})
end

function HS.start(self: HS)
	Signals.Selection.ModelChanged:Connect(function(model: Model?)
		if model and model:HasTag(Tags.Highlightable) then
			self.hoverInfo:setAdornee(model)
			self.highlight.Parent = model
		else
			self.hoverInfo:setAdornee(nil)
			self.highlight.Parent = script
		end
	end)
end

return Service(script.Name, HS) :: HS
