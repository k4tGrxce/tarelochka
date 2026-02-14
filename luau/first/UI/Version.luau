local ReplicatedFirst = game:GetService("ReplicatedFirst")

local ReplicatedFirst = game:GetService("ReplicatedFirst")
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local V = {}
V.__index = V

export type V = typeof(V) & {
	gui: ScreenGui,
	versionLabel: TextLabel,
	uiscale: UIScale,
}

function V.new(gui: ScreenGui): V
	local self = setmetatable({}, V)
	self.gui = gui
	self.versionLabel = self.gui:WaitForChild("VersionLabel")
	self.uiscale = self.versionLabel:WaitForChild("UIScale")
	return self :: V
end

--/ /-----------------------------------------------/ /--

function V.setScale(self: V, scale: number)
	Tween.tween(self.uiscale, { Scale = scale })
end

function V.setVersion(self: V, release: string)
	self.versionLabel.Text = `{release}`
end

function V.setParent(self: V, parent: Instance)
	self.gui.Parent = parent
end

return table.freeze(V) :: V
