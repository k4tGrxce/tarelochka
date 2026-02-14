local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

local AS = {}
AS._globalAlertQueue = {} :: { AlertData }
AS._messageAlerts = {} :: { AlertData }
AS._messageAlertTasks = {} :: { [string]: thread }

AS.ShowGlobalAlert = Signal.new() :: Signal.Signal<AlertData>
AS.HideGlobalAlert = Signal.new() :: Signal.Signal<AlertData>
AS.ShowMessageAlert = Signal.new() :: Signal.Signal<AlertData, Color3>
AS.HideMessageAlert = Signal.new() :: Signal.Signal<AlertData>

type AlertData = {
	Id: string,
	Text: string,
	Type: string,
}

export type AS = typeof(AS) & {
	networker: Networker.Networker,
}

local GLOBAL_ALERT_DURATION = 5
local MESSAGE_ALERT_DURATION = 3
local MESSAGE_ALERT_SIZE = 5
local MESSAGE_ALERT_COLOR = {
	Info = Color3.fromRGB(255, 255, 255),
	Warn = Color3.fromRGB(255, 125, 0),
	Error = Color3.fromRGB(255, 0, 0),
}

--/ /-----------------------------------------------/ /--

local function createAlertData(text: string, alertType: string): AlertData
	return {
		Id = HttpService:GenerateGUID(false),
		Text = text,
		Type = alertType,
	}
end

--/ /-----------------------------------------------/ /--

function AS.init(self: AS)
	self.networker = Networker.new(script.Name, self, {
		{ Handler = self.global },
		{ Handler = self.info },
		{ Handler = self.warn },
		{ Handler = self.error },
	})
end

function AS.start(self: AS)
	self.ShowMessageAlert:Connect(function(alertData)
		table.insert(self._messageAlerts, alertData)
		self:_checkMessageAlertSize()
		self:_scheduleHideAlert(alertData)
	end)
end

--/ /-----------------------------------------------/ /--

function AS.global(self: AS, text: string)
	local data = createAlertData(text, "Global")
	self:_scheduleGlobalAlert(data)
end

function AS._scheduleGlobalAlert(self: AS, alertData: AlertData)
	table.insert(self._globalAlertQueue, alertData)
	self:_processGlobalAlert()
end

function AS._processGlobalAlert(self: AS)
	local size = #self._globalAlertQueue
	if size > 1 or size <= 0 then
		return
	end

	local alertData = self._globalAlertQueue[1]
	self.ShowGlobalAlert:Fire(alertData)

	task.delay(GLOBAL_ALERT_DURATION, function()
		alertData = table.remove(self._globalAlertQueue, 1)
		self.HideGlobalAlert:Fire(alertData)
		self:_processGlobalAlert()
	end)
end

--/ /-----------------------------------------------/ /--

function AS.info(self: AS, text: string)
	self.ShowMessageAlert:Fire(createAlertData(text, "Info"), MESSAGE_ALERT_COLOR.Info)
end

function AS.warn(self: AS, text: string)
	self.ShowMessageAlert:Fire(createAlertData(text, "Warn"), MESSAGE_ALERT_COLOR.Warn)
end

function AS.error(self: AS, text: string)
	self.ShowMessageAlert:Fire(createAlertData(text, "Error"), MESSAGE_ALERT_COLOR.Error)
end

function AS._checkMessageAlertSize(self: AS)
	local size = #self._messageAlerts
	if size >= 0 and size <= MESSAGE_ALERT_SIZE then
		return
	end

	local oldAlertData = table.remove(self._messageAlerts, 1)
	self.HideMessageAlert:Fire(oldAlertData)
	self:_cancelAlertTask(oldAlertData)
end

function AS._scheduleHideAlert(self: AS, alertData: AlertData)
	if self._messageAlertTasks[alertData.Id] then
		return
	end
	self._messageAlertTasks[alertData.Id] = task.delay(MESSAGE_ALERT_DURATION, function()
		local index = table.find(self._messageAlerts, alertData)
		if index then
			table.remove(self._messageAlerts, index)
		end

		self.HideMessageAlert:Fire(alertData)
		self._messageAlertTasks[alertData.Id] = nil
	end)
end

function AS._cancelAlertTask(self: AS, alertData: AlertData)
	local thread = self._messageAlertTasks[alertData.Id]
	if not thread then
		return
	end
	task.cancel(thread)
	self._messageAlertTasks[alertData.Id] = nil
end

return Service(script.Name, AS) :: AS
