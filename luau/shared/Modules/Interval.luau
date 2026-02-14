local RunService = game:GetService("RunService")

local Interval = {}

--/ /-----------------------------------------------/ /--

local function connect(signal: RBXScriptSignal, interval: number, callback: (number) -> ())
	assert(typeof(interval) == "number" and interval > 0, "[Interval] interval must be number and > 0")
	assert(type(callback) == "function", "[Interval] callback must be a function")

	local acc = 0

	return signal:Connect(function(dt)
		acc += dt
		if acc < interval then
			return
		end

		local elapsed = acc
		acc = 0
		callback(elapsed)
	end)
end

--/ /-----------------------------------------------/ /--

function Interval.onHeartbeat(interval: number, callback: (number) -> ())
	return connect(RunService.Heartbeat, interval, callback)
end

function Interval.onStepped(interval: number, callback: (number) -> ())
	return connect(RunService.Stepped, interval, callback)
end

function Interval.onRenderStepped(interval: number, callback: (number) -> ())
	assert(RunService:IsClient(), "[Interval] RenderStepped is client-only")
	return connect(RunService.RenderStepped, interval, callback)
end

return table.freeze(Interval)
