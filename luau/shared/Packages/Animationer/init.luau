local ReplicatedStorage = game:GetService("ReplicatedStorage")

local A = {}
A.__index = A

export type Animationer = typeof(A) & {
	_animator: Animator,
	_folder: Folder,
	_tracks: { [string]: AnimationTrack },
}

--/ /-----------------------------------------------/ /--

local function goToFolder(path: { string }): Folder
	local folder: Folder = ReplicatedStorage.Assets.Animations
	for _, name in ipairs(path) do
		local founded = folder:FindFirstChild(name)
		if not founded then
			error(`[Animationer] Missing part "{name}" of path to animation directory!`)
		end
		folder = founded
	end
	return folder
end

--/ /-----------------------------------------------/ /--

function A.new(animator: Animator, path: { string })
	local self = setmetatable({}, A)
	self._animator = animator
	self._folder = goToFolder(path)
	self._tracks = {}
	return self
end

function A.has(self: Animationer, name: string): boolean
	return self._tracks[name] ~= nil
end

function A.play(self: Animationer, name: string): AnimationTrack?
	local track = self._tracks[name]
	if track then
		track:Play()
		return track
	end

	local anim = self._folder:FindFirstChild(name, true)
	if anim then
		track = self._animator:LoadAnimation(anim)
		track:Play()
	else
		warn(`[{script.Name}] Animation with name "{name}" not found in "{self._folder:GetFullName()}"!`)
		return
	end

	self._tracks[name] = track
	return track
end

function A.switch(self: Animationer, name: string): AnimationTrack?
	for animName, track in pairs(self._tracks) do
		if animName ~= name and track.IsPlaying then
			track:Stop()
		end
	end

	return self:play(name)
end

function A.stop(self: Animationer, name: string)
	local track = self._tracks[name]
	if track and track.IsPlaying then
		track:Stop()
	end
end

function A.stopAll(self: Animationer)
	for _, track in pairs(self._tracks) do
		if track.IsPlaying then
			track:Stop()
		end
	end
end

function A.destroy(self: Animationer)
	if self._tracks then
		for _, track in pairs(self._tracks) do
			track:Destroy()
		end
	end
end

return table.freeze(A)
