local U = {}

function U.getRandomPatrolPoint(origin: Vector3): Vector3
	local radius = 30
	local offset = Vector3.new(math.random(-radius, radius), 0, math.random(-radius, radius))
	return origin + offset
end

return table.freeze(U)
