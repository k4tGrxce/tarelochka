local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local log = Logger.new(script.Name)

local PS = {}
PS._panels = {} :: { [string]: BasePanel }

type BasePanel = {
	show: (self: BasePanel) -> (),
	hide: (self: BasePanel) -> (),
}

export type PS = typeof(PS) & {
	networker: Networker.Networker,
}

function PS.init(self: PS)
	--self.networker = Networker.new(script.Name, self, {})
end

--/ /-----------------------------------------------/ /--

function PS.show(self: PS, name: string)
	local panel = self._panels[name]
	if panel then
		self:hideAll(name)
		panel:show()
	end
end

function PS.hide(self: PS, name: string)
	local panel = self._panels[name]
	if panel then
		panel:hide()
	end
end

function PS.hideAll(self: PS, exceptName: string?)
	for name, panel in pairs(self._panels) do
		if name ~= exceptName then
			panel:hide()
		end
	end
end

function PS.toggle(self: PS, name: string)
	local panel = self._panels[name]
	if not panel then
		return
	end

	local willShow = not panel:isVisible()
	if willShow then
		self:hideAll(name)
	end

	panel:toggle(willShow)
end

--/ /-----------------------------------------------/ /--

function PS.register(self: PS, name: string, panel: BasePanel)
	if not name then
		log:warn(`Tried to register panel without name: {tostring(panel)}`)
		return
	end

	if self._panels[name] then
		log:warn(`Panel with name "{name}" already exist!`)
		return
	end
	self._panels[name] = panel
end

function PS.get(self: PS, name: string): BasePanel?
	return self._panels[name]
end

function PS.getAll(self: PS): { [string]: BasePanel }
	return self._panels
end

return Service(script.Name, PS) :: PS
