local Debris = game:GetService("Debris")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TweenService = game:GetService("TweenService")

local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)

local templater = Templater.new(ReplicatedStorage.Assets.Objects, true)

local things = workspace.Game.Runtime.Things

local PU = {}

export type ProjectileData = {
	Socket: Attachment,
	To: Vector3,
	Hit: boolean,
	HitInstance: Instance?,
	HitPosition: Vector3?,
}

local PROJECTILE_SPEED = 500 -- studs / second
local PROJECTILE_LIFETIME_PADDING = 0.05

--/ /-----------------------------------------------/ /--

local function computeTravelTime(from: Vector3, to: Vector3): number
	local distance = (to - from).Magnitude
	return distance / PROJECTILE_SPEED
end

local function playVFX(data: ProjectileData)
	if data.HitPosition then
		Effecter.emitAtPosition("Weapon-Impact", data.HitPosition)
	end
end

local function playProjectile(data: ProjectileData)
	local model: Model? = templater:clone("Projectile")
	if not model then
		return
	end

	local from = data.Socket.WorldPosition
	model:PivotTo(CFrame.new(from))
	model.Parent = things

	local part1 = model:WaitForChild("Part1") :: BasePart
	local part2 = model:WaitForChild("Part2") :: BasePart
	if not part1 or not part2 then
		model:Destroy()
	end

	part1.CFrame = CFrame.new(from)
	part2.CFrame = CFrame.new(data.To)

	local travelTime = computeTravelTime(from, data.To)
	local tween = TweenService:Create(part1, TweenInfo.new(travelTime, Enum.EasingStyle.Linear, Enum.EasingDirection.Out), {
		CFrame = part2.CFrame,
	})
	tween:Play()

	Debris:AddItem(model, travelTime + PROJECTILE_LIFETIME_PADDING)
end

--/ /-----------------------------------------------/ /--

function PU.spawn(data: ProjectileData)
	playVFX(data)
	playProjectile(data)
end

return table.freeze(PU)
