local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Scope = require(ReplicatedStorage.Shared.Packages.Scope)

local BaseUI = {}
BaseUI.__index = BaseUI

type BUI = BaseUI<ScreenGui & SurfaceGui & BillboardGui>

export type BaseUI<T> = typeof(BaseUI) & {
	gui: T,
	scope: Scope.Scope?,
}

function BaseUI.constructor<T>(self: BaseUI<T>, gui: T): BaseUI<T>
	self.gui = gui
	self.scope = Scope.new()
	return self :: BaseUI<T>
end

function BaseUI.get(self: BUI, name: string): Instance?
	return self.gui:FindFirstChild(name, true)
end

--/ /-----------------------------------------------/ /--

function BaseUI.toggle(self: BUI, enabled: boolean)
	self.gui.Enabled = enabled
	return self
end

function BaseUI.getName(self: BUI): string
	return self.gui.Name
end

function BaseUI.setName(self: BUI, name: string)
	self.gui.Name = name
end

function BaseUI.setParent(self: BUI, inst: Instance | BUI)
	if typeof(inst) == "Instance" then
		self.gui.Parent = inst
	elseif type(inst) == "table" then
		self.gui.Parent = inst.gui
	end
	return self
end

function BaseUI.destroy(self: BUI)
	if self.gui and self.gui.Parent ~= nil then
		self.gui:Destroy()
	end
end

return table.freeze(BaseUI) :: BUI
