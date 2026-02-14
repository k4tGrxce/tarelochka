local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local SS = {}

export type SS = typeof(SS) & {
	networker: Networker.Client,
	actionBinded: boolean,
	_selectedModel: Model?,
}

local PLANT_ACTION_NAME = "Plant"
local PLANT_ACTION_KEYCODE = Enum.KeyCode.E
local PLANT_ACTION_GAMEPAD = Enum.KeyCode.ButtonB

function SS.init(self: SS)
	self.networker = Networker.Client.new(script.Name, self)
	self.actionBinded = false
end

function SS.start(self: SS)
	Signals.Selection.ModelChanged:Connect(function(model)
		if model and model:HasTag(Tags.Sapling) then
			self._selectedModel = model
			self:_bindAction()
		else
			self._selectedModel = nil
			self:_unbindAction()
		end
	end)
end

--/ /-----------------------------------------------/ /--

function SS._plant(self: SS)
	if not self._selectedModel then
		return
	end
	self.networker:fire("plant", self._selectedModel)
end

function SS._bindAction(self: SS)
	if not self.actionBinded then
		Action:bind(PLANT_ACTION_NAME, function()
			self:_plant()
		end, PLANT_ACTION_KEYCODE, PLANT_ACTION_GAMEPAD)
		self.actionBinded = true
	end
end

function SS._unbindAction(self: SS)
	if self.actionBinded then
		Action:unbind(PLANT_ACTION_NAME)
		self.actionBinded = false
	end
end
return Service(script.Name, SS) :: SS
