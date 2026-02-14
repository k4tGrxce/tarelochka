local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Axes = require(ReplicatedStorage.Shared.Data.Tools.Axes)
local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Math = require(ReplicatedStorage.Shared.Modules.Math)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local log = Logger.new(script.Name)

local things = workspace.Game.Runtime.Things

local CS = {}
CS._cooldown = -1

export type CS = typeof(CS) & {
	networker: Networker.Client,
}

local FLAMETHROWER_SPEED = 300

--/ /-----------------------------------------------/ /--

local function playRainbowEffect(char: Model, axe: Model, _: Axes.AxeConfig)
	if not char or not axe then
		return
	end

	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		return
	end

	local bottomPosition = Math.getBottomPosition(hrp)
	local targetPosition = bottomPosition - Vector3.new(0, hrp.Size.Y, 0)

	Effecter.emitAtPosition("Rainbow-Impact", targetPosition)
end

local function playAngelEffect(char: Model, axe: Model, config: Axes.AxeConfig)
	if not char or not axe then
		return
	end

	local hrp = char:FindFirstChild("HumanoidRootPart") :: BasePart?
	if not hrp then
		return
	end

	local bottomPosition = Math.getBottomPosition(hrp)
	local targetPosition = bottomPosition - Vector3.new(0, hrp.Size.Y, 0)

	Effecter.emitAtPosition("Angel-Impact", targetPosition)

	--/ /-----------------------------------------------/ /--

	local startCF = hrp.CFrame
	local startPos = startCF.Position
	local direction = startCF.LookVector

	local endPos = startPos + (direction * config.HitRange)

	local startLookCF = CFrame.lookAt(startPos, startPos + direction)
	local targetCFrame = CFrame.lookAt(endPos, endPos + direction)

	local flame = Effecter.cloneVFX("Flamethrower-01")
	flame.CFrame = startLookCF
	flame.Parent = things

	local duration = config.HitRange / FLAMETHROWER_SPEED
	Tween.tween(flame, { CFrame = targetCFrame }, {
		time = duration,
		style = Enum.EasingStyle.Quart,
		direction = Enum.EasingDirection.In,
	}, function()
		flame:Destroy()

		Effecter.emitAtCFrame("Flamethrower-Explosion", targetCFrame)
	end)
end

--/ /-----------------------------------------------/ /--

function CS.init(self: CS)
	self.networker = Networker.Client.new(script.Name, self, {
		{ Handler = self.playHitEffect },
	})
end

--/ /-----------------------------------------------/ /--

function CS.hit(self: CS, axe: Tool): boolean
	if self:_validateCooldown(axe) then
		self:playHitEffect(axe)
		self.networker:fire("hit", axe)
		return true
	end

	return false
end

function CS._validateCooldown(_: CS, axe: Tool): boolean
	local config = Axes[axe.Name]
	if not config then
		return false
	end

	local now = tick()
	local old = CS._cooldown
	if old and now - old >= config.Cooldown then
		CS._cooldown = now
		return true
	end

	return false
end

function CS.playHitEffect(_: CS, axe: Tool)
	local root = axe.PrimaryPart
	if not root then
		log:warn(`Missing root part of "{axe.Name}" axe!`)
		return
	end

	local axeConfig = Axes[axe.Name]
	local itemConfig = Items[axe.Name]
	if not axeConfig or not itemConfig then
		log:warn(`Missing {if axeConfig then "Item config" else "Axe config"} or  for "{axe.Name}" axe!`)
		return
	end

	Effecter.emitAtCFrame("Slash", root.CFrame)

	local char = axe.Parent
	if char then
		if itemConfig.Rarity == Rarities.Rainbow then
			playRainbowEffect(char, axe, axeConfig)
		elseif itemConfig.Rarity == Rarities.Angel then
			playAngelEffect(char, axe, axeConfig)
		end
	end
end

return Service(script.Name, CS) :: CS
