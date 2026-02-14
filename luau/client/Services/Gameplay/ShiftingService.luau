local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Valids = require(ReplicatedStorage.Shared.Modules.Valids)

local SS = {}

export type SS = typeof(SS) & {
	networker: Networker.Client,
	enabled: boolean,
	actionBinded: boolean,
}

local SHIFT_ACTION_NAME = "Toggle shift"
local SHIFT_KEYBOARD_KEY = Enum.KeyCode.LeftShift
local SHIFT_GAMEPAD_KEY = Enum.KeyCode.ButtonA

--/ /-----------------------------------------------/ /--

local function canShift(): boolean
	return Valids.isHumanoidAlive()
end

--/ /-----------------------------------------------/ /--

function SS.init(self: SS)
	self.networker = Networker.Client.new(script.Name, self)
	self.enabled = false
	self.actionBinded = false
end

function SS.start(self: SS)
	Signals.Character.Died:Connect(function()
		self:stopShift()
	end)

	Signals.UFO.Entered:Connect(function()
		self:_unbindAction()
	end)

	Signals.UFO.Exited:Connect(function()
		self:_bindAction()
	end)

	self:_bindAction()
end

--/ /-----------------------------------------------/ /--

function SS.toggleShift(self: SS)
	if self.enabled then
		self:stopShift()
	elseif canShift() then
		self:startShift()
	end
end

function SS.startShift(self: SS)
	self.networker:fire("toggleShifting", true)
	self.enabled = true
end

function SS.stopShift(self: SS)
	self.networker:fire("toggleShifting", false)
	self.enabled = false
end

--/ /-----------------------------------------------/ /--

function SS._bindAction(self: SS)
	if not self.actionBinded then
		Action:bind(SHIFT_ACTION_NAME, function()
			self:toggleShift()
		end, SHIFT_KEYBOARD_KEY, SHIFT_GAMEPAD_KEY)
		self.actionBinded = true
	end
end

function SS._unbindAction(self: SS)
	if self.actionBinded then
		Action:unbind(SHIFT_ACTION_NAME)
		self.actionBinded = false
	end
end

return Service(script.Name, SS) :: SS
