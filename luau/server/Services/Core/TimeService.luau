local Lighting = game:GetService("Lighting")
local Players = game:GetService("Players")
local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local AlertService = require(script.Parent.AlertService)
local DataService = require(script.Parent.DataService)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local TS = {}
TS._timeLocks = {} :: { [string]: true }

TS.DayChanged = Signal.new() :: Signal.Signal<number>
TS.DayStarted = Signal.new() :: Signal.Signal<>
TS.NightStarted = Signal.new() :: Signal.Signal<>

export type TS = typeof(TS) & {
	_day: number,
	_dayLengthMultiplier: number,
	_period: "Day" | "Night",
	_clockTime: number,
	_clockTask: thread?,
}

local START_CLOCK_TIME = 16
local BASE_DAY_LENGTH = 200
local BASE_NIGHT_LENGTH = 50

--/ /-----------------------------------------------/ /--

function TS.init(self: TS)
	self._day = self:_incrementDay()
	self._dayLengthMultiplier = 1
	self._period = "Day"
	self._clockTime = START_CLOCK_TIME
	self._clockTask = nil
end

function TS.start(self: TS)
	self:_run()

	self.DayStarted:Connect(function()
		AlertService:globalAll("A new day has begun..")
	end)

	self.NightStarted:Connect(function()
		AlertService:globalAll("The night is approaching.")
	end)
end

--/ /-----------------------------------------------/ /--

function TS.isPaused(self: TS): boolean
	return self._clockTask == nil
end

function TS.acquireTimeLock(self: TS, key: string)
	if self._timeLocks[key] then
		return
	end

	self._timeLocks[key] = true

	-- если это первый лок — стопаем ход времени
	if next(self._timeLocks) ~= nil then
		self:_stop()
		-- фиксируем текущее значение, чтобы перебить возможный tween
		Lighting.ClockTime = self._clockTime
	end
end

function TS.releaseTimeLock(self: TS, key: string)
	if not self._timeLocks[key] then
		return
	end

	self._timeLocks[key] = nil

	-- локов больше нет — запускаем снова
	if next(self._timeLocks) == nil then
		self:_run()
	end
end

--/ /-----------------------------------------------/ /--

function TS.getDay(self: TS): number
	return self._day
end

function TS.nowDay(self: TS): boolean
	return self._period == "Day"
end

function TS.nowNight(self: TS): boolean
	return self._period == "Night"
end

--/ /-----------------------------------------------/ /--

function TS._updatePeriod(self: TS)
	local oldPeriod = self._period

	if self._clockTime >= 18 or self._clockTime < 6 then
		self._period = "Night"
	else
		self._period = "Day"
	end

	-- сигнал наступления ночи
	if oldPeriod ~= self._period and self._period == "Night" then
		task.defer(function()
			self.NightStarted:Fire()
		end)
	end

	-- сигнал наступления дня
	if oldPeriod ~= self._period and self._period == "Day" then
		task.defer(function()
			self.DayStarted:Fire()
		end)
	end
end

--/ /-----------------------------------------------/ /--

function TS._run(self: TS)
	if self._clockTask then
		return
	end

	self._clockTask = task.spawn(function()
		while true do
			if next(self._timeLocks) ~= nil then
				break
			end

			self._clockTime = (self._clockTime + 1) % 24
			if self._clockTime == 0 then
				self:_incrementDay()
			end

			self:_updatePeriod()

			local length = (self:_getBaseLength() * self:_getLengthMultiplier()) / 24
			Tween.tween(Lighting, { ClockTime = self._clockTime }, {
				time = length,
				style = Enum.EasingStyle.Linear,
			})

			task.wait(length)
		end

		if self._clockTask == coroutine.running() then
			self._clockTask = nil
		end
	end)
end

function TS._stop(self: TS)
	local t = self._clockTask
	if not t then
		return
	end

	if coroutine.running() == t then
		return
	end
	if coroutine.status(t) ~= "dead" then
		task.cancel(t)
	end

	self._clockTask = nil
end

--/ /-----------------------------------------------/ /--

function TS._incrementDay(self: TS): number
	self._day = (self._day or 0) + 1
	self.DayChanged:Fire(self._day)

	Lighting:SetAttribute("Day", self._day)

	for _, player in ipairs(Players:GetPlayers()) do
		DataService:add(player, "Stats.DaysLived", 1)
	end

	return self._day
end

function TS._getBaseLength(self: TS): number
	return self:nowDay() and BASE_DAY_LENGTH or BASE_NIGHT_LENGTH
end

function TS._getLengthMultiplier(self: TS): number
	return self:nowDay() and self._dayLengthMultiplier or 1
end

return Service(script.Name, TS) :: TS
