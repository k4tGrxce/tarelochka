local Players = game:GetService("Players")

local T = {}
T.__index = T

export type Targeting = typeof(T) & {
	getEnemyPos: () -> Vector3,
	t: number,
	targetPlayer: Player?,
}

local UPDATE_TARGET_INTERVAL = 0.5

function T.new(getEnemyPos: () -> Vector3)
	return setmetatable({
		getEnemyPos = getEnemyPos,
		t = 0,
		targetPlayer = nil,
	}, T)
end

--/ /-----------------------------------------------/ /--

function T.update(self: Targeting, dt: number, range: number): Player?
	self.t += dt
	if self.t < UPDATE_TARGET_INTERVAL then
		return self.targetPlayer
	end
	self.t = 0

	local pos = self.getEnemyPos()
	local bestPlayer = nil
	local bestDist = math.huge

	for _, plr in ipairs(Players:GetPlayers()) do
		local ch = plr.Character
		local pp = ch and ch.PrimaryPart
		if pp then
			local d = (pp.Position - pos).Magnitude
			if d < range and d < bestDist then
				bestDist = d
				bestPlayer = plr
			end
		end
	end

	self.targetPlayer = bestPlayer
	return bestPlayer
end

return T
