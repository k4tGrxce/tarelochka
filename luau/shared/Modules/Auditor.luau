local Debris = game:GetService("Debris")
local SoundService = game:GetService("SoundService")

local parent = workspace.Game.Runtime.Things

local activeAmbient: Sound? = nil
local cached: { [string]: Sound } = {}

local Auditor = {}

local DEFAULT_AMBIENT_NAME = "DayAmbient"

--/ /-----------------------------------------------/ /--

local function getSound(name: string): Sound?
	if cached[name] then
		return cached[name]
	end

	local sound: Sound? = SoundService:FindFirstChild(name, true)
	if not sound then
		warn(`[{script.Name}] Sound with name "{name}" not found!`)
		return
	end

	cached[name] = sound
	return sound
end

local function cloneSound(name: string): Sound?
	local sound = getSound(name)
	return sound and sound:Clone() or nil
end

local function createTempPart(cframe: CFrame, ttl: number): BasePart
	local p = Instance.new("Part")
	p.Transparency = 1
	p.Anchored = true
	p.CanCollide = false
	p.CanQuery = false
	p.CanTouch = false
	p.AudioCanCollide = false
	p.Parent = parent
	p.CFrame = cframe
	Debris:AddItem(p, ttl + 0.1)
	return p
end

--/ /-----------------------------------------------/ /--

function Auditor.play(name: string, volumeMultiplier: number?)
	local sound = cloneSound(name :: string)
	if not sound then
		return
	end

	sound.Volume = sound.Volume * (volumeMultiplier or 1)
	sound.Parent = parent
	sound:Play()

	Debris:AddItem(sound, sound.TimeLength)
end

function Auditor.playAtPosition(name: string, position: Vector3)
	Auditor.playAtCFrame(name, CFrame.new(position))
end

function Auditor.playAtCFrame(name: string, cframe: CFrame)
	local sound = cloneSound(name)
	if not sound then
		return
	end

	local tempPart = createTempPart(cframe, sound.TimeLength)
	sound.Parent = tempPart
	sound:Play()
end

--/ /-----------------------------------------------/ /--

function Auditor.playAmbient(name: string?)
	name = name or DEFAULT_AMBIENT_NAME

	local sound = getSound(name :: string)
	if not sound then
		return
	end

	Auditor.stopAmbient()
	sound:Play()
	activeAmbient = sound
end

function Auditor.stopAmbient()
	if activeAmbient then
		activeAmbient:Stop()
		activeAmbient = nil
	end
end

return table.freeze(Auditor)
