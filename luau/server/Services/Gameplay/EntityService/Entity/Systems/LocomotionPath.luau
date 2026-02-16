local PathfindingService = game:GetService("PathfindingService")

local LP = {}
LP.__index = LP

export type LocomotionPath = typeof(LP) & {
	humanoid: Humanoid,
	getPos: () -> Vector3,

	path: Path?,
	waypoints: { PathWaypoint }?,
	wpIndex: number,

	lastGoal: Vector3?,
	repathT: number,
	repathInterval: number,
	repathDistance: number,

	moving: boolean,
}

--/ /-----------------------------------------------/ /--

local function createDefaultPath(): Path
	return PathfindingService:CreatePath({
		AgentCanJump = true, -- FIX
		-- AgentRadius = ...,
		-- AgentHeight = ...,
		-- AgentCanClimb = ...,
	})
end

--/ /-----------------------------------------------/ /--

function LP.new(humanoid: Humanoid, getPos: () -> Vector3)
	return setmetatable({
		humanoid = humanoid,
		getPos = getPos,

		path = nil,
		waypoints = nil,
		wpIndex = 1,

		lastGoal = nil,
		repathT = 0,
		repathInterval = 1,
		repathDistance = 5,

		moving = false,
	}, LP)
end

--/ /-----------------------------------------------/ /--

function LP.shouldRepath(self: LocomotionPath, goal: Vector3)
	if not self.lastGoal then
		return true
	end
	if (goal - self.lastGoal).Magnitude >= self.repathDistance then
		return true
	end
	return false
end

function LP.compute(self: LocomotionPath, goal: Vector3)
	local start = self.getPos()
	local path = createDefaultPath()
	path:ComputeAsync(start, goal)

	if path.Status ~= Enum.PathStatus.Success then
		self.path, self.waypoints = nil, nil
		return false
	end

	self.path = path
	self.waypoints = path:GetWaypoints()
	self.wpIndex = 1
	self.lastGoal = goal
	return true
end

function LP.update(self: LocomotionPath, dt: number, goal: Vector3)
	if not self.humanoid then
		return
	end
	self.repathT += dt

	if self.repathT >= self.repathInterval and self:shouldRepath(goal) then
		self.repathT = 0
		self:compute(goal)
	end

	if not self.waypoints or #self.waypoints == 0 then
		-- fallback: простое MoveTo (без пути), иногда этого достаточно
		self.humanoid:MoveTo(goal)
		return
	end

	local wp = self.waypoints[self.wpIndex]
	if not wp then
		return
	end

	if wp.Action == Enum.PathWaypointAction.Jump then
		self.humanoid.Jump = true
	end

	self.humanoid:MoveTo(wp.Position)

	-- продвигаем waypoint, когда близко (без Wait())
	local pos = self.getPos()
	if (wp.Position - pos).Magnitude < 2.5 then
		self.wpIndex += 1
	end
end

return table.freeze(LP)
