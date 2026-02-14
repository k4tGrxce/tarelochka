local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local ActionController = require(script.Parent.ActionController)
local Auditor = require(ReplicatedStorage.Shared.Modules.Auditor)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local player = Players.LocalPlayer
local selectedModel: Model? = nil

local SS = {}
SS.ItemsChanged = Signal.new() :: Signal.Signal<number>
SS.SackChanged = Signal.new() :: Signal.Signal<string>

export type SS = typeof(SS) & {
	networker: Networker.Client,
	actionBinded: boolean,
}

local PICKUP_SACK_ACTION_NAME = "Pickup Sack"
local PICKUP_SACK_ACTION_KEYCODE = Enum.KeyCode.E
local PICKUP_SACK_ACTION_GAMEPAD = Enum.KeyCode.ButtonB

function SS.init(self: SS)
	self.networker = Networker.Client.new(script.Name, self)
	self.actionBinded = false
end

function SS.start(self: SS)
	Observers.observeAttribute(player, "_SackId", function(sackId)
		self.SackChanged:Fire(sackId)
	end)

	Observers.observeAttribute(player, "_SackStored", function(stored)
		self.ItemsChanged:Fire(stored)
		return function()
			self.ItemsChanged:Fire(0)
		end
	end)

	ActionController.Collect:Connect(function(model)
		local ok = self.networker:fetch("collect", model)
		if ok then
			Auditor.play("PickUp")
		end
	end)

	ActionController.Drop:Connect(function()
		local ok = self.networker:fetch("drop")
		if ok then
			Auditor.play("PickDown")
		end
	end)

	Signals.Selection.ModelChanged:Connect(function(model)
		if model and model:HasTag(Tags.Sack) then
			selectedModel = model
			self:_bindAction()
		else
			selectedModel = nil
			self:_unbindAction()
		end
	end)
end

--/ /-----------------------------------------------/ /--

function SS.getSackId(_: SS): string
	return player:GetAttribute("_SackId")
end

function SS.getStoredCount(_: SS): number
	return tonumber(player:GetAttribute("_SackStored")) or 0
end

--/ /-----------------------------------------------/ /--

function SS._pickupSack(self: SS)
	if not selectedModel then
		return
	end

	self.networker:fire("changeSack", selectedModel)
end

--/ /-----------------------------------------------/ /--

function SS._bindAction(self: SS)
	if not self.actionBinded then
		Action:bind(PICKUP_SACK_ACTION_NAME, function()
			self:_pickupSack()
		end, PICKUP_SACK_ACTION_KEYCODE, PICKUP_SACK_ACTION_GAMEPAD)
		self.actionBinded = true
	end
end

function SS._unbindAction(self: SS)
	if self.actionBinded then
		Action:unbind(PICKUP_SACK_ACTION_NAME)
		self.actionBinded = false
	end
end

return Service(script.Name, SS) :: SS
