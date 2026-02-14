local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local DataService = require(ServerScriptService.Server.Services.Core.DataService)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local PlayerName = require(ReplicatedStorage.Shared.UI.Billboards.PlayerName)
local PlayerTops = require(ReplicatedStorage.Shared.UI.Billboards.PlayerTops)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local TagManager = require(script.TagManager)

local CTS = {}
CTS._playerTopsConns = {} :: { [Player]: { RBXScriptConnection } }

export type CTS = typeof(CTS) & {}

--/ /-----------------------------------------------/ /--

local function setupHumanoid(character: Model)
	local hum = character:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end

	hum.HealthDisplayType = Enum.HumanoidHealthDisplayType.AlwaysOff
	hum.DisplayDistanceType = Enum.HumanoidDisplayDistanceType.None
end

local function attachTag(class, player: Player, character: Model, onDestroy: () -> ())
	local root = character:WaitForChild("HumanoidRootPart")
	local tag = class.new()

	tag:setParent(root)
	tag:setAdornee(root)
	tag:setStudsOffset(Vector3.new(0, root.Size.Y, 0) + tag:getStudsOffset())

	TagManager.overwrite(player, tag:getName(), tag, onDestroy)
	return tag
end

local function setupNameTag(player: Player, character: Model)
	local tag = attachTag(PlayerName, player, character, function() end)
	tag:configure(player.Name)
	tag:playerToHideFrom(player)
end

--/ /-----------------------------------------------/ /--

function CTS.start(self: CTS)
	Players.PlayerRemoving:Connect(TagManager.delete)

	Observers.observeCharacter(function(player, character)
		setupHumanoid(character)
		setupNameTag(player, character)
		self:_setupTopsTag(player, character)
	end)
end

--/ /-----------------------------------------------/ /--

function CTS._cleanupTops(self: CTS, player: Player)
	local conns = self._playerTopsConns[player]
	if not conns then
		return
	end

	for _, conn in ipairs(conns) do
		conn:Disconnect()
	end
	self._playerTopsConns[player] = nil
end

function CTS._setupTopsTag(self: CTS, player: Player, character: Model)
	local tag = attachTag(PlayerTops, player, character, function()
		self:_cleanupTops(player)
	end)

	tag:configure()
	tag:playerToHideFrom(player)

	local conns = {}
	self._playerTopsConns[player] = conns

	for _, frame in ipairs(tag:getTopFrames()) do
		local key = frame.Name
		tag:updateTop(key, DataService:get(player, `Stats.{key}`) or 0)

		table.insert(
			conns,
			DataService:listen(player, key, function(value)
				tag:updateTop(key, value)
			end)
		)
	end
end

return Service(script.Name, CTS) :: CTS
