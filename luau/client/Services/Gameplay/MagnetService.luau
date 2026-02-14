local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local MS = {}
MS._magneting = false
MS._processing = false

export type MS = typeof(MS) & {
	networker: Networker.Client,
}

function MS.init(self: MS)
	self.networker = Networker.Client.new(script.Name, self, {})
end

function MS.start(self: MS)
	Observers.observeLocalCharacter(function()
		return function()
			self:stopMagneting()
		end
	end)
end

--/ /-----------------------------------------------/ /--

function MS.startMagneting(self: MS, magnet: Tool)
	if self._magneting or self._processing then
		return
	end

	self._processing = true
	self._magneting = true

	task.spawn(function()
		while self._magneting do
			self.networker:fire("startMagneting", magnet)
			task.wait(0.1)
		end
		self._processing = false
	end)
end

function MS.stopMagneting(self: MS)
	if not self._magneting then
		return
	end

	self._processing = true
	self._magneting = false

	self.networker:fire("stopMagneting")

	-- небольшой тик, чтобы не словить повторное нажатие
	task.delay(0.05, function()
		self._processing = false
	end)
end

return Service(script.Name, MS) :: MS
