local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Math = require(ReplicatedStorage.Shared.Modules.Math)
local MountainSpawnService = require(ServerScriptService.Server.Services.Domains.MountainSpawning.MountainSpawnService)

local actor = script:GetActor()
if not actor then
	return
end

actor:BindToMessageParallel("BuildPlan", function(part: BasePart, config: MountainSpawnService.MountainSpawnConfig)
	local center = Math.getTopPosition(part)
	local radius = math.max(part.Size.Y, part.Size.Z) / 2
	local count = math.floor(radius * config.Density)
	local step = 2 * math.pi / count

	local heightVar = config.HeightVariance
	local rotVar = config.RotationVariance
	local scaleVar = config.ScaleVariance
	local edgeThickness = 2

	local plans: { MountainSpawnService.MountainSpawnPlan } = table.create(count)

	for i = 1, count do
		local angle = step * i
		local r = radius - math.random() * edgeThickness

		local x = math.cos(angle) * r
		local z = math.sin(angle) * r
		local pos = center + Vector3.new(x, 0, z) + config.Offset

		local yOffset = math.random(heightVar.X, heightVar.Y)
		local yaw = math.rad(math.random(-rotVar, rotVar))
		local cframe = CFrame.new(pos.X, pos.Y + yOffset, pos.Z) * CFrame.Angles(0, yaw, 0)

		plans[i] = {
			MountainName = config.MountainName,
			Scale = Math.randomScale(scaleVar),
			CFrame = cframe,
		}
	end

	actor:SendMessage("PlansReady", plans)
end)

actor:BindToMessage("PlansReady", function(plans)
	MountainSpawnService:onPlansBuilded(plans)
end)
