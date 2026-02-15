local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Tagger = require(ReplicatedStorage.Shared.Modules.Tagger)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)

local U = {}

local LAUNCH_POWER_X_RANGE = { -2, 2 }
local LAUNCH_POWER_Y_RANGE = { 40, 60 }
local LAUNCH_POWER_Z_RANGE = { 80, 100 }

--/ /-----------------------------------------------/ /--

local function rand(r)
	return math.random(r[1], r[2])
end

local function computeLaunchVelocity(direction: Vector3): Vector3
	direction = direction.Unit

	-- горизонтальная мощность (дальнобойность)
	local forwardPower = rand(LAUNCH_POWER_Z_RANGE)
	local sidePower = rand(LAUNCH_POWER_X_RANGE)
	local upPower = rand(LAUNCH_POWER_Y_RANGE)

	-- получаем два вектора: вдоль, вбок, вверх
	local forward = direction * forwardPower
	-- боковой вектор = любое перпендикулярное направление
	local side = direction:Cross(Vector3.yAxis).Unit * sidePower
	-- итоговая скорость
	return forward + side + Vector3.new(0, upPower, 0)
end

local function prepareToLaunch(item: Model, owner: Player?)
	local hum = item:FindFirstChildOfClass("Humanoid")
	if hum then
		hum.Health = 0
	end

	Tagger.removeTags(item, Tags.Catchable)
	Utils.setNetworkOwner(item, owner)
end

--/ /-----------------------------------------------/ /--

function U.launchItem(item: Model, player: Player?, dir: Vector3?)
	local root = item.PrimaryPart
	if not root then
		warn(`[{script.Name}] Missing primary part: {item.Name}`)
		return
	end

	prepareToLaunch(item, player)

	local direction = dir
	if not direction and player and player.Character and player.Character.PrimaryPart then
		direction = (player.Character.PrimaryPart.Position - root.Position).Unit
	end

	local baseLaunchVel = Vector3.new(rand(LAUNCH_POWER_X_RANGE), rand(LAUNCH_POWER_Y_RANGE), 0)
	local launchVel = direction and computeLaunchVelocity(direction) or baseLaunchVel
	root.AssemblyLinearVelocity = launchVel
end

return table.freeze(U)
