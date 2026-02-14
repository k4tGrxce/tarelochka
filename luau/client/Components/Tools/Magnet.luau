local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local Action = require(ReplicatedStorage.Shared.Packages.Action)
local BaseToolComponent = require(StarterPlayer.StarterPlayerScripts.Client.Classes.BaseToolComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local MagnetService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Gameplay.MagnetService)

local M = setmetatable({}, BaseToolComponent)
M.__index = M

export type M = typeof(M) & BaseToolComponent.BaseToolComponent<{}> & {
	_magnetBinded: boolean,
	_magnetEnabled: boolean,
}

local MAGNET_ACTION_NAME = "Magnet"
local MAGNET_ACTION_KEYCODE = Enum.UserInputType.MouseButton1
local MAGNET_ACTION_GAMEPAD = Enum.KeyCode.ButtonA

function M.new(inst: Instance): M
	local self = setmetatable({}, M) :: M
	BaseToolComponent.constructor(self, inst)
	self._magnetBinded = false
	self._magnetEnabled = false
	return self
end

--/ /-----------------------------------------------/ /--

function M.startMagneting(self: M)
	self._magnetEnabled = true
	self.animationer:play("Magneting")
	MagnetService:startMagneting(self.instance)
end

function M.stopMagneting(self: M)
	self._magnetEnabled = false
	self.animationer:stop("Magneting")
	MagnetService:stopMagneting()
end

--/ /-----------------------------------------------/ /--

function M.onEquipped(self: M)
	if self._magnetBinded then
		return
	end
	self._magnetBinded = true

	Action:bind(
		MAGNET_ACTION_NAME,
		function()
			self:startMagneting()
		end,
		MAGNET_ACTION_KEYCODE,
		MAGNET_ACTION_GAMEPAD,
		function()
			self:stopMagneting()
		end
	)
end

function M.onUnequipped(self: M)
	if not self._magnetBinded then
		return
	end
	self._magnetBinded = false

	Action:unbind(MAGNET_ACTION_NAME)
	self:stopMagneting()
end

return Component(script.Name, M, { ancestorBlackList = { ReplicatedStorage } })
