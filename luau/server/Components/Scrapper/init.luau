local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local BaseComponent = require(ReplicatedStorage.Shared.Packages["@Grace"].BaseComponent)
local Component = require(ReplicatedStorage.Shared.Packages["@Grace"].Component)
local ComponentUtils = require(ReplicatedStorage.Shared.Packages["@Grace"].ComponentUtils)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Scanner = require(ReplicatedStorage.Shared.Modules.Scanner)
local ScrapSession = require(script.ScrapSession)
local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local log = Logger.new(script.Name)

local S = setmetatable({}, BaseComponent)
S.__index = S

type Component<A, T> = ComponentUtils.Component<A, T>

export type S = typeof(S) & Component<{}, Model> & {
	_sessions: { ScrapSession.ScrapSession },
	_ufoId: string,
	scrapPoint: BasePart,
	leftMover: Model,
	rightMover: Model,
	detector: BasePart,
}

local IS_SCRAPPING_ATTR = "IsScrapping"
local MOVER_STEP_ROT_SPEED = math.rad(10)

--/ /-----------------------------------------------/ /--

local function isScrapping(model: Model): boolean
	return model:GetAttribute(IS_SCRAPPING_ATTR) == true
end

local function setScrapping(model: Model)
	model:SetAttribute(IS_SCRAPPING_ATTR, true)
end

--/ /-----------------------------------------------/ /--

local function validateAccess(model: Model): boolean
	if Tagger.hasAny(model, Tags.Stored, Tags.Magneted) then
		return false
	end

	local ownPlayer = Players:GetPlayerFromCharacter(model.Parent)
	if ownPlayer then
		return false
	end

	return true
end

--/ /-----------------------------------------------/ /--

function S.new(inst: Instance): S
	local self = setmetatable({}, S) :: S
	BaseComponent.constructor(self, inst)
	self._sessions = {}
	self._ufoId = UFOUtils.findUfoId(self.instance)

	self.leftMover = self:get("LeftMover")
	self.rightMover = self:get("RightMover")
	self.scrapPoint = self:get("ScrappingPoint")
	self.detector = self:get("Detector")
	return self
end

function S.onStart(self: S)
	self:connect(self.detector.Touched:Connect(function(hitPart)
		self:_onTouched(hitPart)
	end))

	self:connect(RunService.Heartbeat:Connect(function(dt)
		self:_onUpdate(dt)
	end))
end

--/ /-----------------------------------------------/ /--

function S.scrap(self: S, model: Model)
	if not self._ufoId then
		log:warn(`Scrapper "{self.instance:GetFullName()}" missing UFO Id!`)
		return
	end

	if isScrapping(model) then
		return
	end
	setScrapping(model)

	self:startSession(model)
end

function S.startSession(self: S, model: Model)
	local session = ScrapSession.new(self._ufoId, model, self.scrapPoint)
	table.insert(self._sessions, session)
end

--/ /-----------------------------------------------/ /--

function S.spinMovers(self: S, dt: number)
	local hasSessions = #self._sessions > 0
	local speed = MOVER_STEP_ROT_SPEED * (hasSessions and 5 or 1)
	local angle = speed * dt

	if self.leftMover then
		self.leftMover:PivotTo(self.leftMover:GetPivot() * CFrame.Angles(-angle, 0, 0))
	end

	if self.rightMover then
		self.rightMover:PivotTo(self.rightMover:GetPivot() * CFrame.Angles(angle, 0, 0))
	end
end

function S.destroy(self: S)
	for _, s in ipairs(self._sessions) do
		s:cancel()
	end
end

--/ /-----------------------------------------------/ /--

function S._onTouched(self: S, hitPart: BasePart)
	local model = Scanner.getTopCarrier(hitPart)
	if not model or not model:HasTag(Tags.Scrappable) then
		return
	end
	if not validateAccess(model) then
		return
	end

	self:scrap(model)
end

function S._onUpdate(self: S, dt: number)
	self:spinMovers(dt)

	for i = #self._sessions, 1, -1 do
		local session = (self._sessions :: any)[i]
		local finished = session:step(dt)

		if finished then
			session:finish()
			table.remove(self._sessions, i)
		end
	end
end

return Component(script.Name, S, { ancestorWhiteList = { workspace.Game } })
