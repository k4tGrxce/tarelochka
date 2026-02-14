return function(parent: Instance, callback: (Instance) -> (() -> ())?)
	local cleanups = {} :: { [Instance]: () -> () }
	local attached = {} :: { [Instance]: true }

	local function attach(inst: Instance)
		if attached[inst] then
			return
		end
		attached[inst] = true

		local ok, result = xpcall(function()
			callback(inst)
		end, debug.traceback)

		if ok and result and typeof(result) == "function" then
			cleanups[inst] = function()
				result()
				attached[inst] = nil
			end
		elseif not ok and result then
			warn(`[{script.Name}] {result}`)
		end
	end

	local function detach(inst: Instance)
		local f = cleanups[inst]
		if f then
			task.defer(f)
			cleanups[inst] = nil
		end
	end

	for _, inst in ipairs(parent:GetDescendants()) do
		attach(inst)
	end

	local addedConn = parent.DescendantAdded:Connect(attach)
	local removedConn = parent.DescendantRemoving:Connect(detach)

	return function()
		addedConn:Disconnect()
		removedConn:Disconnect()

		task.spawn(function()
			for _, f in pairs(cleanups) do
				f()
			end
			table.clear(cleanups)
			table.clear(attached)
		end)
	end
end
