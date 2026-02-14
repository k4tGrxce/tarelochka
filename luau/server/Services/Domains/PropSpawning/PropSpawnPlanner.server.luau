local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Math = require(ReplicatedStorage.Shared.Modules.Math)
local PropSpawnService = require(ServerScriptService.Server.Services.Domains.PropSpawning.PropSpawnService)

local actor = script:GetActor()
if not actor then
	return
end

actor:BindToMessageParallel("BuildPlan", function(part: BasePart, config: PropSpawnService.PropSpawnConfig)
	local center = Math.getBottomPosition(part)
	local radius = math.max(part.Size.Y, part.Size.Z) / 2
	local count = math.floor(radius * config.Density)

	local rotVar = config.RotationVariance
	local scaleVar = config.ScaleVariance

	local plans: { PropSpawnService.PropSpawnPlan } = table.create(count)

	for i = 1, count do
		local angle = math.random() * math.pi * 2
		local r = radius * math.sqrt(math.random())

		local x = math.cos(angle) * r
		local z = math.sin(angle) * r
		local pos = center + Vector3.new(x, 0, z) + config.Offset

		local yaw = math.rad(math.random(-rotVar, rotVar))
		local cframe = CFrame.new(pos) * CFrame.Angles(0, yaw, 0)

		plans[i] = {
			PropName = config.PropName,
			IgnoreWater = config.IgnoreWater,
			Scale = Math.randomScale(scaleVar),
			CFrame = cframe,
		}
	end

	actor:SendMessage("PlansReady", plans)
end)

actor:BindToMessage("PlansReady", function(plans)
	PropSpawnService:onPlansBuilded(plans)
end)
