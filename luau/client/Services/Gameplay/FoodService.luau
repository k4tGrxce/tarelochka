local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local FS = {}

export type FS = typeof(FS) & {
	networker: Networker.Client,
	actionBinded: boolean,
	_selectedModel: Model?,
}

local EAT_ACTION_NAME = "Eat"
local EAT_ACTION_KEYCODE = Enum.KeyCode.E
local EAT_ACTION_GAMEPAD = Enum.KeyCode.ButtonB

function FS.init(self: FS)
	self.networker = Networker.Client.new(script.Name, self)
	self.actionBinded = false

	Signals.Selection.ModelChanged:Connect(function(model)
		if model and model:HasTag(Tags.Eatable) then
			self._selectedModel = model
			self:_bindAction()
		else
			self._selectedModel = nil
			self:_unbindAction()
		end
	end)
end

--/ /-----------------------------------------------/ /--

function FS._eat(self: FS)
	if not self._selectedModel then
		return
	end

	self.networker:fire("eat", self._selectedModel)
end

--/ /-----------------------------------------------/ /--

function FS._bindAction(self: FS)
	if not self.actionBinded then
		Action:bind(EAT_ACTION_NAME, function()
			self:_eat()
		end, EAT_ACTION_KEYCODE, EAT_ACTION_GAMEPAD)
		self.actionBinded = true
	end
end

function FS._unbindAction(self: FS)
	if self.actionBinded then
		Action:unbind(EAT_ACTION_NAME)
		self.actionBinded = false
	end
end

return Service(script.Name, FS) :: FS
