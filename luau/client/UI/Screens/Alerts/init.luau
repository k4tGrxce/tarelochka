local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local AlertService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.AlertService)
local Auditor = require(ReplicatedStorage.Shared.Modules.Auditor)
local BaseScreen = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BaseScreen)
local GlobalAlert = require(script.Elements.GlobalAlert)
local MessageAlert = require(script.Elements.MessageAlert)

local A = setmetatable({}, BaseScreen)
A.__index = A

export type A = typeof(A) & BaseScreen.BaseScreen & {
	_alerts: { [string]: { hide: () -> () } },
	globalAlerts: Frame,
	messageAlerts: Frame,
}

local ALERT_SOUND_NAMES = {
	Global = "GlobalAlert",
	Info = "InfoAlert",
	Warn = "WarnAlert",
	Error = "ErrorAlert",
}

--/ /-----------------------------------------------/ /--

local function playAlertSound(alertType)
	local soundName = ALERT_SOUND_NAMES[alertType]
	if soundName then
		Auditor.play(soundName)
	end
end

--/ /-----------------------------------------------/ /--

function A.init(self: A)
	BaseScreen.constructor(self, script.Name)
	self._alerts = {}
	self.globalAlerts = self:get("GlobalAlerts")
	self.messageAlerts = self:get("MessageAlerts")
end

function A.start(self: A)
	local alerts = self._alerts

	local function showAlert(alert, parent)
		alert:setParent(parent)
		alert:show()
	end

	local function hideAlert(alertData)
		local alert = alerts[alertData.Id]
		if alert then
			alert:hide()
			alerts[alertData.Id] = nil
		end
	end

	AlertService.ShowGlobalAlert:Connect(function(alertData)
		local alert = GlobalAlert.new(alertData.Text)
		alerts[alertData.Id] = alert
		showAlert(alert, self.globalAlerts)
		playAlertSound(alertData.Type)
	end)

	AlertService.ShowMessageAlert:Connect(function(alertData, color)
		local alert = MessageAlert.new(alertData.Text, color)
		alerts[alertData.Id] = alert
		showAlert(alert, self.messageAlerts)
		playAlertSound(alertData.Type)
	end)

	AlertService.HideMessageAlert:Connect(hideAlert)
	AlertService.HideGlobalAlert:Connect(hideAlert)
end

return A :: A
