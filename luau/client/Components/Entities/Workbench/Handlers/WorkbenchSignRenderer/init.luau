local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Formatting = require(ReplicatedStorage.Shared.Packages.Formatting)
local ResourceSignPanel = require(script.UI.ResourceSignPanel)
local Scope = require(ReplicatedStorage.Shared.Packages.Scope)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local WSR = {}
WSR.__index = WSR

export type WSR = typeof(WSR) & {
	scope: Scope.Scope,
	workbench: Model,
	signs: Folder,
	panel: ResourceSignPanel.RSP,
}

function WSR.new(workbench: Model): WSR
	local self = setmetatable({}, WSR)
	self.scope = Scope.new()
	self.workbench = workbench
	self.signs = workbench:WaitForChild("Signs")
	self.panel = ResourceSignPanel.new()
	return self :: WSR
end

--/ /-----------------------------------------------/ /--

function WSR.setup(self: WSR)
	local signPart = self.workbench:WaitForChild("ResourceSign")
	self.panel:setAdornee(signPart)
	self.panel:setParent(signPart)
end

function WSR.update(self: WSR, name: string, value: number, oldValue: number)
	self.panel:updateResource(name, value)
	self:_updateSign(name, value, oldValue)
end

function WSR.destroy(self: WSR)
	self.scope:cleanup()
end

--/ /-----------------------------------------------/ /--

function WSR._updateSign(self: WSR, name: string, value: number, oldValue: number)
	local signPart = self.signs:FindFirstChild(string.format("%sSign", name))
	if not signPart then
		return
	end

	local counter: TextLabel? = signPart:FindFirstChild("Counter", true)
	if not counter then
		return
	end

	Tween.tweenByValue(Instance.new("IntValue"), oldValue, value, function(v)
		counter.Text = Formatting.abbreviate(v)
	end)
end

return table.freeze(WSR) :: WSR
