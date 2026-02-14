local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")
local ServerStorage = game:GetService("ServerStorage")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Templater = require(ReplicatedStorage.Shared.Packages.Templater)
local TimeService = require(ServerScriptService.Server.Services.Core.TimeService)

local enemies = workspace.Game.Runtime.Entities :: Folder

local log = Logger.new(script.Name)
local templater = Templater.new(ServerStorage.Assets.Entities, true)

local ES = {}
ES.__index = ES

export type ES = typeof(ES) & {}

local BEHIND_SPAWN_DISTANCE = 50 -- дистанция за спиной игрока
local MAX_ENEMIES_PER_PLAYER = 3

--/ /-----------------------------------------------/ /--

local function applyAppearance(playerCharacter: Model, shadow: Model)
	local bc1 = shadow:FindFirstChildOfClass("BodyColors")
	local bc2 = playerCharacter:FindFirstChildOfClass("BodyColors")
	if bc1 and bc2 then
		bc1.HeadColor = bc2.HeadColor
		bc1.LeftArmColor = bc2.LeftArmColor
		bc1.RightArmColor = bc2.RightArmColor
		bc1.LeftLegColor = bc2.LeftLegColor
		bc1.RightLegColor = bc2.RightLegColor
		bc1.TorsoColor = bc2.TorsoColor
	end

	-- копируем аксессуары (шляпы, волосы и т.д.)
	for _, acc in ipairs(playerCharacter:GetChildren()) do
		if acc:IsA("Accessory") then
			local clone = acc:Clone()
			clone.Parent = shadow
		end
	end

	-- копируем одежду
	for _, obj in ipairs(playerCharacter:GetChildren()) do
		if obj:IsA("Shirt") or obj:IsA("Pants") or obj:IsA("ShirtGraphic") then
			local clone = obj:Clone()
			clone.Parent = shadow
		end
	end

	-- копируем face decal
	local head = playerCharacter:FindFirstChild("Head")
	local shadowHead = shadow:FindFirstChild("Head")
	if head and shadowHead then
		local face = head:FindFirstChild("face")
		if face then
			local clone = face:Clone()
			clone.Parent = shadowHead
		end
	end
end

local function spawnShadowcopy(player)
	local character = player.Character
	if not character then
		return
	end

	local clone = templater:clone("Shadowcopy")
	if not clone then
		return
	end

	applyAppearance(character, clone)

	-- ставим позицию за игроком
	local hrp = character:WaitForChild("HumanoidRootPart")
	local offset = Vector3.new(math.random(-5, 5), 0, math.random(BEHIND_SPAWN_DISTANCE, BEHIND_SPAWN_DISTANCE * 2))
	local back = hrp.CFrame * CFrame.new(offset)

	clone:PivotTo(back)
	clone.Parent = enemies
end

local function spawnEnemiesForPlayer(player: Player)
	for _ = 1, MAX_ENEMIES_PER_PLAYER do
		spawnShadowcopy(player)
	end
end

--/ /-----------------------------------------------/ /--

local function onNightStarted()
	log:info("Shadowcopies spawned!")

	for _, player in ipairs(Players:GetPlayers()) do
		if player:HasTag(Tags.InLobby) then
			continue
		end

		spawnEnemiesForPlayer(player)
	end
end

--/ /-----------------------------------------------/ /--

function ES.start(_: ES)
	TimeService.NightStarted:Connect(onNightStarted)
end

return ES :: ES
