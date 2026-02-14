local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MerchantUtils = require(ReplicatedStorage.Shared.Utils.MerchantUtils)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)

local templater = Templater.new(ReplicatedStorage.Assets.Entities)

local parent = workspace.Game.Runtime.Things

local AS = {}
AS.Arrived = Signal.new()
AS.Leaved = Signal.new()

export type AS = typeof(AS) & {
	merchant: Model?,
	_spawnpoints: { CFrame },
	arriveTask: thread?,
	leaveTask: thread?,
}

function AS.init(self: AS)
	self.merchant = nil
	self._spawnpoints = {}
	self.arriveTask = nil
	self.leaveTask = nil

	self:_initSpawnpoints()
end

function AS.start(self: AS)
	--self:_scheduleArrival()
end

--/ /-----------------------------------------------/ /--

function AS._initSpawnpoints(self: AS)
	local points = workspace.Game.Map.Spawnpoints.Merchant :: Folder
	if not points or #points:GetChildren() <= 0 then
		return
	end

	for _, point in ipairs(points:GetChildren()) do
		if point:IsA("BasePart") then
			table.insert(self._spawnpoints, point.CFrame)
		end
	end
end

function AS._getSpawnpointCFrame(self: AS): CFrame?
	return self._spawnpoints[math.random(1, #self._spawnpoints)]
end

function AS._scheduleArrival(self: AS, interval: number?)
	if self.arriveTask then
		task.cancel(self.arriveTask)
	end

	self.arriveTask = task.delay(interval or MerchantUtils.MERCHANT_ARRIVING_INTERVAL, function()
		self.arriveTask = nil
		self:_arriveMerchant()
	end)
end

function AS._arriveMerchant(self: AS)
	if self.merchant then
		self.merchant:Destroy()
	end

	local model: Model? = templater:clone("Merchant")
	if not model then
		return
	end

	local cframe = self:_getSpawnpointCFrame() or model:GetPivot()
	model:PivotTo(cframe)
	model.Parent = parent

	Scanner.toggleSounds(model, true)

	self.merchant = model
	self:_startCountdown()

	self.Arrived:Fire()
end

function AS._startCountdown(self: AS)
	if self.leaveTask then
		task.cancel(self.leaveTask)
	end

	self.leaveTask = task.spawn(function()
		for remaining = MerchantUtils.MERCHANT_DURATION, 1, -1 do
			if self.merchant then
				self.merchant:SetAttribute("RemainingTime", remaining)
			end

			task.wait(1)
		end

		self.leaveTask = nil
		self:_leaveMerchant()
	end)
end

function AS._leaveMerchant(self: AS)
	if self.merchant then
		self.merchant:Destroy()
		self.merchant = nil
	end

	self:_scheduleArrival()

	self.Leaved:Fire()
end

return Service(script.Name, AS) :: AS
