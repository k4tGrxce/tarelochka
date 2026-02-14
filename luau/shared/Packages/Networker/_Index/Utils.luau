local RunService = game:GetService("RunService")

-- player -> tag -> key -> debounce
local debounceMap: { [Player]: { [string]: { [string]: number } } }
if RunService:IsServer() then
	debounceMap = setmetatable({}, { __mode = "k" }) :: any
end

export type Method = {
	Handler: (...any) -> ...any,
}

export type RemotesContainer = Folder & {
	Event: RemoteEvent,
	Function: RemoteFunction,
}

local EVENT_HIDDEN_NAME = "^%2&/."
local UNRELIABLE_EVENT_HIDDEN_NAME = "&^@*#@!"
local FUNC_HIDDEN_NAME = "2&*%@!"
local REMOTES_FOLDER_NAME = "_remotes"
local REMOTES_PARENT = script.Parent

local U = {}

--/ /-----------------------------------------------/ /--

local function toKey(tag: string): string
	return `{REMOTES_FOLDER_NAME} [{tag}]`
end

--/ /-----------------------------------------------/ /--

function U.isDebounced(player: Player, tag: string, key: string, debounce: number): boolean
	local playerDebounces = debounceMap[player] or {}
	local tagSection = playerDebounces[tag] or {}
	local last = tagSection[key]
	if last and os.clock() - last < debounce then
		return true
	end

	tagSection[key] = os.clock()
	playerDebounces[tag] = tagSection
	debounceMap[player] = playerDebounces
	return false
end

function U.createRemotes(tag: string): (RemoteEvent, UnreliableRemoteEvent, RemoteFunction)
	local remotes = Instance.new("Folder")
	remotes.Name = toKey(tag)
	remotes.Parent = REMOTES_PARENT

	local event = Instance.new("RemoteEvent")
	event.Name = EVENT_HIDDEN_NAME
	event.Parent = remotes

	local unreliableEvent = Instance.new("UnreliableRemoteEvent")
	unreliableEvent.Name = UNRELIABLE_EVENT_HIDDEN_NAME
	unreliableEvent.Parent = remotes

	local func = Instance.new("RemoteFunction")
	func.Name = FUNC_HIDDEN_NAME
	func.Parent = remotes

	return event, unreliableEvent, func
end

function U.waitRemotes(tag: string): (RemoteEvent, RemoteFunction)
	local remotes = REMOTES_PARENT:WaitForChild(toKey(tag))
	local event = remotes:WaitForChild(EVENT_HIDDEN_NAME)
	local unreliableEvent = remotes:WaitForChild(UNRELIABLE_EVENT_HIDDEN_NAME)
	local func = remotes:WaitForChild(FUNC_HIDDEN_NAME)

	if RunService:IsClient() then
		remotes.Name = ""
		event.Name = ""
		unreliableEvent.Name = ""
		func.Name = ""
	end

	return event, unreliableEvent, func
end

return table.freeze(U)
