local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local ProfileService = require(ServerScriptService.ServerPackages.ProfileService)
local ProfileTemplate = require(script.ProfileTemplate)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local Signals = require(ServerScriptService.Server.Data.Signals)

local log = Logger.new(script.Name)

local Profiles = {}
local ProfileStore = ProfileService.GetProfileStore("PlayerData_v1", ProfileTemplate)

local DataService = {}
DataService.ProfileLoaded = Signal.new()
DataService.ProfileReleased = Signal.new() :: Signal.Signal<Player>

export type DataService = typeof(DataService) & {}

function DataService.init(self: DataService)
	Observers.observePlayer(function(player)
		task.spawn(self._loadProfile, self, player)

		return function()
			local profile = Profiles[player]
			if profile then
				profile:Release()
			end
		end
	end)
end

function DataService._loadProfile(self: DataService, player: Player)
	if Profiles[player] then
		return
	end

	local profile = ProfileStore:LoadProfileAsync("Player_" .. player.UserId, "ForceLoad")
	if not profile then
		player:Kick("The profile could not be uploaded. Try again later.")
		return
	end

	profile:AddUserId(player.UserId)
	profile:Reconcile()

	profile:ListenToRelease(function()
		Profiles[player] = nil
		player:Kick("Profile removed.")
	end)

	if not player:IsDescendantOf(Players) then
		profile:Release()
		self.ProfileReleased:Fire(player)
		return
	end

	Profiles[player] = profile

	self.ProfileLoaded:Fire(player, profile)
end

function DataService.getProfile(self: DataService, player: Player)
	return Profiles[player]
end

function DataService.waitProfile(self: DataService, player: Player)
	local profile = Profiles[player]
	if profile then
		return profile
	end

	local bind = Instance.new("BindableEvent")
	bind.Parent = script

	local cleanup = self:observeProfile(player, function(p)
		profile = p
		bind:Fire()
	end)

	bind.Event:Wait()
	bind:Destroy()

	cleanup()

	return profile
end

function DataService.observeProfile(
	self: DataService,
	player: Player,
	func: (profile: any) -> (() -> ())?
): () -> ()
	local conn: RBXScriptConnection?
	local cleanup: (() -> ())?

	local profile = Profiles[player]
	if profile then
		local ok, result = pcall(func, profile)
		if ok and typeof(result) == "function" then
			cleanup = result
		end
		if not ok then
			log:warn(`Already exist error: {result}`)
		end
	else
		conn = self.ProfileLoaded:Connect(function(owner, loadedProfile)
			if owner ~= player then
				return
			end

			local ok, result = pcall(func, loadedProfile)
			if ok and typeof(result) == "function" then
				cleanup = result
			end
			if not ok then
				log:warn(`Loaded profile error: {result}`)
			end

			if conn and conn.Connected then
				conn:Disconnect()
			end
			conn = nil
		end)
	end

	return function()
		if cleanup then
			pcall(cleanup)
			cleanup = nil
		end

		if conn and conn.Connected then
			conn:Disconnect()
		end
		conn = nil
	end
end

function DataService.listen(
	_: DataService,
	player: Player,
	key: string,
	onChanged: (value: any) -> ()
): RBXScriptConnection
	return Signals.Data.Changed:Connect(function(p, k, v)
		if p ~= player or k ~= key then
			return
		end

		onChanged(v)
	end)
end

--[[
    Safety getter by path (example, "Stats.Money")
]]
function DataService.get(_: DataService, player: Player, keyPath: string): any
	local profile = Profiles[player]
	if not profile then
		return nil
	end

	local current = profile.Data
	for segment in string.gmatch(keyPath, "[^%.]+") do
		current = current[segment]
		if current == nil then
			return nil
		end
	end
	return current
end

function DataService.set(_: DataService, player: Player, keyPath: string, value: any)
	local profile = Profiles[player]
	if not profile then
		return
	end

	local parts = {}
	for segment in string.gmatch(keyPath, "[^%.]+") do
		table.insert(parts, segment)
	end

	local current = profile.Data
	for i = 1, #parts - 1 do
		current = current[parts[i]]
	end

	local key = parts[#parts]
	current[key] = value

	Signals.Data.Changed:Fire(player, key, value)
end

function DataService.add(self: DataService, player: Player, keyPath: string, delta: number)
	local current = self:get(player, keyPath) or 0
	self:set(player, keyPath, current + delta)
end

function DataService.save(_: DataService, player: Player)
	local profile = Profiles[player]
	if profile then
		profile:Save()
	end
end

return DataService :: DataService
