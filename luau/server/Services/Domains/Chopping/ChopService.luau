local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Axes = require(ReplicatedStorage.Shared.Data.Tools.Axes)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)

local log = Logger.new(script.Name)

local cooldowns: { [Player]: number } = {}

local CS = {}

type AxeConfig = Axes.AxeConfig

export type CS = typeof(CS) & {
	networker: Networker.Server,
}

local MIN_HIT_RANGE = 10
local MIN_HIT_RADIUS = 0.5
local MAX_TARGETS_COUNT = 16

--/ /-----------------------------------------------/ /--

local function validateCooldown(player: Player, axe: Tool): boolean
	local config = Axes[axe.Name]
	if not config then
		return false
	end

	local now = tick()
	local old = cooldowns[player] or -1
	if now - old >= config.Cooldown then
		cooldowns[player] = now
		return true
	end

	return false
end

local function validateAxe(player: Player, axe: Tool): (boolean, string?)
	if not player or not axe then
		return false, "Not player or not axe"
	end
	if not axe.Parent or axe.Parent.Name ~= player.Name then
		return false, "Axe not equipped"
	end
	if not axe:HasTag("Axe") then
		return false, 'Missing "Axe" tag'
	end
	if not Axes[axe.Name] then
		return false, "Axe is not have config"
	end

	return true
end
--/ /-----------------------------------------------/ /--

function CS.init(self: CS)
	self.networker = Networker.Server.new(script.Name, self, { {
		Handler = self.hit,
		Debounce = 0.1,
	} })
end

--/ /-----------------------------------------------/ /--

function CS.hit(self: CS, player: Player, axe: Tool)
	local ok, why = validateAxe(player, axe)
	if not ok then
		log:warn(`Invalid "{axe.Name}" axe: {why}`)
		return
	end
	if not validateCooldown(player, axe) then
		log:warn(`Axe is cooldowning!`)
		return
	end

	self:_handleHit(player, axe)

	self.networker:fireExcept(player, "playHitEffect", axe)
end

function CS._handleHit(self: CS, player: Player, axe: Tool)
	local config = Axes[axe.Name]
	local models = self:_getPartsForHit(axe.Parent :: Model, config)
	if #models == 0 then
		return
	end

	local originPos = axe:GetPivot().Position

	local hits = 0
	local maxHits = MAX_TARGETS_COUNT

	for _, model in ipairs(models) do
		local pivotPos = model:GetPivot().Position
		if (originPos - pivotPos).Magnitude <= config.HitRadius then
			self:_applyHit(player, model, axe, config)
			hits += 1

			if hits >= maxHits then
				break
			end
		end
	end
end

--/ /-----------------------------------------------/ /--

local function collectSplashTargets(originPos: Vector3, radius: number, models: { Model }): { Model }
	local result = {}
	for _, m in models do
		local pos = m:GetPivot().Position
		if (pos - originPos).Magnitude <= radius then
			table.insert(result, m)
		end
	end
	return result
end

local function collectShootTargets(originCF: CFrame, range: number, width: number, models: { Model }): { Model }
	local origin = originCF.Position
	local forward = originCF.LookVector

	local result = {}

	for _, m in models do
		local pos = m:GetPivot().Position
		local rel = pos - origin
		local forwardDist = rel:Dot(forward)

		if forwardDist > 0 and forwardDist <= range then
			-- проверка на ширину
			local sideDist = (rel - forward * forwardDist).Magnitude
			if sideDist <= width then
				table.insert(result, m)
			end
		end
	end

	return result
end

local function collectMixTargets(origin: CFrame, range: number, radius: number, models: { Model }): { Model }
	local splash = collectSplashTargets(origin.Position, radius, models)
	local shoot = collectShootTargets(origin, range, radius, models)

	local result = {}
	for _, m in ipairs(splash) do
		result[m] = true
	end
	for _, m in ipairs(shoot) do
		result[m] = true
	end

	local arr = {}
	for m, _ in pairs(result) do
		table.insert(arr, m)
	end

	return arr
end

local function getAllPotentialModels(exceptCharacter: Model): { Model }
	local result = {}

	local function append(tag)
		for _, m in ipairs(CollectionService:GetTagged(tag)) do
			if m ~= exceptCharacter then
				table.insert(result, m)
			end
		end
	end

	append(Tags.Entity)
	append(Tags.Choppable)
	append(Tags.Character)

	return result
end

--/ /-----------------------------------------------/ /--

function CS._getPartsForHit(_: CS, character: Model, config: Axes.AxeConfig): { Model }
	local hrp = character:FindFirstChild("HumanoidRootPart")
	if not hrp then
		return {}
	end

	local hitMode = config.HitMode
	local radius = math.max(config.HitRadius, MIN_HIT_RADIUS)
	local range = math.max(config.HitRange or 0, MIN_HIT_RANGE)
	local width = radius * 2

	local models = getAllPotentialModels(character)

	if hitMode == "Splash" then
		return collectSplashTargets(hrp.Position, radius, models)
	elseif hitMode == "Shoot" then
		return collectShootTargets(hrp.CFrame, range, width, models)
	elseif hitMode == "Mix" then
		return collectMixTargets(hrp.CFrame, range, radius, models)
	else
		log:warn(`Undefined hit mode of axe: "{hitMode}"!`)
		return {}
	end
end

--/ /-----------------------------------------------/ /--

local function hitHumanoid(humanoid: Humanoid, damage: number)
	if humanoid.Health <= 0 then
		return
	end

	humanoid:TakeDamage(damage)
end

local function hitChoppable(model: Model, damage: number): boolean
	local health = model:GetAttribute("Health") or 0
	if health <= 0 then
		return false
	end

	model:SetAttribute("Health", health - damage)

	return (health - damage) <= 0
end

local function confuseCharacter(character: Model, duration: number?): boolean
	character:SetAttribute("_Confused", os.time() + (duration or 1))
	return true
end

--/ /-----------------------------------------------/ /--

function CS._applyHit(self: CS, player: Player, model: Model, axe: Tool, config: Axes.AxeConfig)
	if not model or not config then
		return
	end

	if not model:HasTag(Tags.Character) then
		local hum = model:FindFirstChild("Humanoid")
		if hum then
			hitHumanoid(hum, config.Damage)
		end
	else
		if model ~= axe.Parent then
			local confused = confuseCharacter(model, config.ConfuseDuration)
			if confused then
				Signals.Achievement.Progress:Fire(player, "ConfusePlayer", 1)
				Signals.Quest.Progress:Fire(player, "ConfusePlayer", 1)
			end
		end
	end

	self:chopModel(player, model, config.Damage)
end

function CS.chopModel(_: CS, player: Player, model: Model, damage: number): boolean
	if not model:HasTag(Tags.Choppable) then
		return false
	end

	local chopped = hitChoppable(model, damage)
	if chopped then
		Signals.Achievement.Progress:Fire(player, "CutTree", 1)
		Signals.Quest.Progress:Fire(player, "CutTree", 1)
	end

	return chopped
end

return Service(script.Name, CS) :: CS
