local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
local UFOResourceService = require(ServerScriptService.Server.Services.Domains.UFO.UFOResourceService)

local SS = {}
SS.__index = SS

export type ScrapSession = typeof(SS) & {
	_elapsed: number,
	_acc: number,
	_offset: CFrame,
	_rng: Random,
	_duration: number,
	_finished: boolean,

	_swayRadius: number,
	_maxTilt: number,
	_sinkDepth: number,

	ufoId: string,
	model: Model,
	point: BasePart,
}

local SESSION_DURATION_RANGE = { 2, 3 }
local STEP = 0.2

--/ /-----------------------------------------------/ /--

local function getExtentsY(model: Model): number
	local size = model:GetExtentsSize()
	return size and size.Y or 4
end

local function prepareModel(model: Model)
	Scanner.destroyDescendantsIsA(model, "ProximityPrompt", "Highlight")
	Tagger.removeTags(model)

	for _, d in ipairs(model:GetDescendants()) do
		if d:IsA("BasePart") then
			d.Anchored = true
			d.CanCollide = false
			d.CanQuery = false
			d.CanTouch = false
		end
	end
end

--/ /-----------------------------------------------/ /--

function SS.new(ufoId: string, model: Model, point: BasePart): ScrapSession
	local self = setmetatable({}, SS)
	self._elapsed = 0
	self._acc = 0
	self._offset = CFrame.new()
	self._rng = Random.new(math.floor(os.clock() * 1e6) % 1e6)
	self._duration = math.random(SESSION_DURATION_RANGE[1], SESSION_DURATION_RANGE[2])
	self._finished = false

	local ySize = getExtentsY(model)
	self._swayRadius = math.clamp(ySize * 0.08, 0.2, 1.5)
	self._maxTilt = math.rad(10)
	self._sinkDepth = math.max(2, ySize * 2)

	self.ufoId = ufoId
	self.model = model
	self.point = point

	prepareModel(self.model)

	return self :: ScrapSession
end

--/ /-----------------------------------------------/ /--

function SS.finish(self: ScrapSession)
	if self._finished then
		return
	end
	self._finished = true

	UFOResourceService:toResources(self.ufoId, self.model)
end

function SS.cancel(self: ScrapSession)
	if self._finished then
		return
	end

	self.model:Destroy()
end

--/ /-----------------------------------------------/ /--

function SS.step(self: ScrapSession, dt: number): boolean
	if self._finished then
		return true
	end

	self._elapsed += dt
	self._acc += dt

	while self._acc >= STEP do
		self._acc -= STEP
		self:_jerk()
	end

	local t = math.clamp(self._elapsed / self._duration, 0, 1)
	local sink = t * self._sinkDepth

	self.model:PivotTo(self.point.CFrame * self._offset * CFrame.new(0, -sink, 0))
	return self._elapsed >= self._duration
end

function SS._jerk(self: ScrapSession)
	local a = self._rng:NextNumber(0, math.pi * 2)
	local r = self._rng:NextNumber(0, self._swayRadius)
	local x = math.cos(a) * r
	local z = math.sin(a) * r

	local pitch = self._rng:NextNumber(-self._maxTilt, self._maxTilt)
	local yaw = self._rng:NextNumber(-self._maxTilt, self._maxTilt)

	self._offset = CFrame.new(x, 0, z) * CFrame.Angles(pitch, yaw, 0)
end

return table.freeze(SS) :: ScrapSession
