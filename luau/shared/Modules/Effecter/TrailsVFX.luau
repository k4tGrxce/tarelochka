local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Math = require(ReplicatedStorage.Shared.Modules.Math)
local Registry = require(script.Parent.VFXRegistry)

local TrailsVFX = {}
TrailsVFX._active = setmetatable({}, { __mode = "k" })

function TrailsVFX.clear(inst: Instance)
	local trail = TrailsVFX._active[inst]
	if trail then
		trail:Destroy()
		TrailsVFX._active[inst] = nil
	end
end

function TrailsVFX.attach(inst: Instance, name: string)
	TrailsVFX.clear(inst)

	local proto = Registry.find(Registry.Trails, name)
	if not proto then
		return
	end

	local trail = proto:Clone()
	trail.Anchored = false
	trail.CFrame = Math.getCFrame(inst)
	trail.Parent = inst

	local weld = Instance.new("WeldConstraint")
	weld.Part0 = inst:FindFirstChildOfClass("BasePart")
	weld.Part1 = trail
	weld.Parent = trail

	TrailsVFX._active[inst] = trail
end

return table.freeze(TrailsVFX)
