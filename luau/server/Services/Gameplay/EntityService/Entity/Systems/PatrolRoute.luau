local PR = {}
PR.__index = PR

export type RoutePatrol = {
	Mode: "Route",
	Points: { Vector3 },
	ArriveDistance: number?,
}

export type CenterPatrol = {
	Mode: "Center",
	Center: Vector3,
	Radius: number,
	GoalInterval: number?, -- как часто менять цель (сек)
	ArriveDistance: number?, -- когда считаем "дошли"
}

export type PatrolSpec = RoutePatrol | CenterPatrol

export type PatrolRoute = typeof(PR) & {
	spec: PatrolSpec,
	target: Vector3?,
	t: number,
	i: number,
}

--/ /-----------------------------------------------/ /--

-- равномерно по площади круга
local function randomPointInCircle(center: Vector3, radius: number): Vector3
	local a = math.random() * math.pi * 2
	local r = math.sqrt(math.random()) * radius
	return center + Vector3.new(math.cos(a) * r, 0, math.sin(a) * r)
end

--/ /-----------------------------------------------/ /--

function PR.new(spec: PatrolSpec)
	return setmetatable({
		spec = spec,
		target = nil,
		t = 0,
		i = 1,
	}, PR)
end

--/ /-----------------------------------------------/ /--

function PR.getGoal(self: PatrolRoute, currentPos: Vector3, dt: number): Vector3
	local spec = self.spec
	if spec.Mode == "Route" then
		local points = spec.Points
		assert(points and #points > 0, "Route patrol points is empty")

		if not self.target then
			self.target = points[self.i]
		end

		local arrive = spec.ArriveDistance or 2
		if (self.target :: Vector3 - currentPos).Magnitude < arrive then
			self.i = (self.i % #points) + 1
			self.target = points[self.i]
		end

		return self.target :: Vector3
	end

	-- Center
	self.t += (dt or 0)

	local targetPos = self.target
	local arrive = spec.ArriveDistance or 8
	local interval = spec.GoalInterval or 2.0

	-- если дошли — сбрасываем цель
	if targetPos and ((targetPos - currentPos).Magnitude < arrive) then
		self.target = nil
	end

	-- если нет цели или пора обновить — выдаём новую
	if (not self.target) or (self.t >= interval) then
		self.t = 0
		self.target = randomPointInCircle(spec.Center, spec.Radius)
	end

	return self.target :: Vector3
end

return table.freeze(PR) :: PatrolRoute
