local FRC = {}
FRC.__index = FRC

export type FRC = typeof(FRC) & {
	_interval: number,
	_accumulator: number,
}

function FRC.new(interval: number): FRC
	local self = setmetatable({}, FRC)
	self._interval = interval
	self._accumulator = 0
	return self
end

function FRC.update(self: FRC, dt: number): boolean
	self._accumulator += dt

	if self._accumulator >= self._interval then
		self._accumulator -= self._interval
		return true
	end

	return false
end

function FRC.reset(self: FRC)
	if self._accumulator == 0 then
		return
	end

	self._accumulator = 0
end

return table.freeze(FRC) :: FRC
