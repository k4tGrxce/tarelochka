local Debris = game:GetService("Debris")
local ReplicatedFirst = game:GetService("ReplicatedFirst")

local Registry = require(script.Parent.VFXRegistry)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local things = workspace.Game.Runtime.Things

local EmittersVFX = {}

--/ /-----------------------------------------------/ /--

local function defineTTL(root: Instance): number
	local ttl = 0
	for _, inst in ipairs(root:GetDescendants()) do
		if inst:IsA("ParticleEmitter") then
			ttl = math.max(ttl, inst.Lifetime.Max)
		end
	end
	return ttl
end

local function emitAllIn(emitter: Instance, ttl: number?)
	ttl = ttl or defineTTL(emitter)
	local halfTTL = (ttl :: number) / 2

	for _, inst in ipairs(emitter:GetDescendants()) do
		if inst:IsA("ParticleEmitter") then
			inst:Emit(inst:GetAttribute("EmitCount") or 1)
		elseif inst:IsA("Sound") then
			inst:Play()
		elseif inst:IsA("PointLight") then
			Tween.popup(inst, "Brightness", 0, inst.Brightness, {
				time = halfTTL,
			}, {
				time = halfTTL,
			})
		end
	end
end

--/ /-----------------------------------------------/ /--

function EmittersVFX.emitAtCFrame(name: string, cf: CFrame)
	local proto = Registry.find(Registry.Emitters, name)
	if not proto then
		return
	end

	local emitter = proto:Clone()
	emitter.Parent = things
	emitter.CFrame = cf

	local ttl = defineTTL(emitter)
	emitAllIn(emitter, ttl)

	Debris:AddItem(emitter, ttl)
end

function EmittersVFX.emitAllIn(emitter: Instance)
	emitAllIn(emitter)
end

return table.freeze(EmittersVFX)
