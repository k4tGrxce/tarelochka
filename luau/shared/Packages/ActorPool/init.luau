local AP = {}
AP.__index = AP

export type ActorPool = typeof(AP) & {
	_workers: { Actor },
}

--/ /-----------------------------------------------/ /--

local function getWorkersFolder(source: Instance): Instance
	if not source.Parent then
		return source
	end

	local name = `ActorWorkers [{source.Name}]`
	local workersFolder = source.Parent:FindFirstChild(name)
	if not workersFolder then
		workersFolder = Instance.new("Folder")
		workersFolder.Name = name
		workersFolder.Parent = source.Parent
	end
	return workersFolder
end

--/ /-----------------------------------------------/ /--

function AP.new(size: number, scriptSource: Script): ActorPool
	if not scriptSource:IsA("Script") then
		return error("Source script argument is not a 'Script' type!")
	end

	local self = setmetatable({}, AP)
	self._workers = {}

	for i = 1, size do
		local actor = Instance.new("Actor")
		actor.Name = `#{i}`
		actor.Parent = getWorkersFolder(scriptSource)

		local scriptWorker = scriptSource:Clone()
		scriptWorker.Name = ""
		scriptWorker.Enabled = true
		scriptWorker.Parent = actor

		table.insert(self._workers, actor)
	end

	task.defer(function()
		scriptSource:Destroy()
	end)

	return self
end

--/ /-----------------------------------------------/ /--

function AP.sendMessage(self: ActorPool, topic: string, ...: any)
	local index = math.random(1, #self._workers)
	local worker = self._workers[index]
	if not worker then
		warn(`[{script.Name}] Message "{topic}" not delivered! Worker not found.`)
		return
	end

	worker:SendMessage(topic, ...)
end

return table.freeze(AP) :: ActorPool
