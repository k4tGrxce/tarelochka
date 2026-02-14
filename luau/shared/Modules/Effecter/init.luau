local CharacterVFX = require(script.CharacterVFX)
local EmittersVFX = require(script.EmittersVFX)
local TrailsVFX = require(script.TrailsVFX)
local VFXRegistry = require(script.VFXRegistry)

local Effecter = {}

Effecter.cloneVFX = function(name: string): Instance?
	local vfx = VFXRegistry.find(VFXRegistry.VFX, name)
	if vfx then
		return vfx:Clone()
	end
	return vfx
end

--/ /-----------------------------------------------/ /--

Effecter.applyCharacterVFX = CharacterVFX.apply
Effecter.clearCharacterVFX = CharacterVFX.clear

--/ /-----------------------------------------------/ /--

Effecter.emitAllIn = EmittersVFX.emitAllIn
Effecter.emitAtCFrame = EmittersVFX.emitAtCFrame
Effecter.emitAtPosition = function(name: string, pos: Vector3)
	EmittersVFX.emitAtCFrame(name, CFrame.new(pos))
end

--/ /-----------------------------------------------/ /--

Effecter.attachTrailVFX = TrailsVFX.attach
Effecter.clearTrailVFX = TrailsVFX.clear

return table.freeze(Effecter)
