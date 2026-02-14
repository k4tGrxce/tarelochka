local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")
local ServerScriptService = game:GetService("ServerScriptService")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signals = require(ServerScriptService.Server.Data.Signals)

local SS = {}
SS.active = {} :: { [Player]: RBXScriptConnection }

export type SS = typeof(SS) & {
	networker: Networker.Server,
}

local SHIFT_SPEED_MULTIPLIER = 1.6

--/ /-----------------------------------------------/ /--

function SS.init(self: SS)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self.toggleShifting,
		},
	})
end

--/ /-----------------------------------------------/ /--

function SS.startShift(self: SS, player: Player, humanoid: Humanoid)
	if self.active[player] or humanoid.Health <= 0 then
		return
	end

	local conn: RBXScriptConnection?
	conn = RunService.Heartbeat:Connect(function()
		if humanoid.Health <= 0 then
			self:stopShift(player, humanoid)
		end
	end)

	self.active[player] = conn
	humanoid.WalkSpeed = humanoid.WalkSpeed / SHIFT_SPEED_MULTIPLIER
	Signals.Shifting.Started:Fire(player)
end

function SS.stopShift(self: SS, player: Player, humanoid: Humanoid)
	local conn = self.active[player]
	if not conn then
		return
	end

	if conn.Connected then
		conn:Disconnect()
	end

	self.active[player] = nil
	humanoid.WalkSpeed = humanoid.WalkSpeed * SHIFT_SPEED_MULTIPLIER
	Signals.Shifting.Stopped:Fire(player)
end

--/ /-----------------------------------------------/ /--

function SS.toggleShifting(self: SS, player: Player, enabled: boolean)
	local hum = player.Character and player.Character:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end

	if enabled then
		self:startShift(player, hum)
	else
		self:stopShift(player, hum)
	end
end

return Service(script.Name, SS) :: SS
