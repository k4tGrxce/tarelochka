return function(parent: Instance, callback: (Instance) -> (() -> ())?)
	local cleanups = {} :: { [Instance]: () -> () }

	local function attach(inst: Instance)
		local f = callback(inst)
		if typeof(f) == "function" then
			cleanups[inst] = f
		end
	end

	local function detach(inst: Instance)
		local f = cleanups[inst]
		if f then
			cleanups[inst] = nil
			f()
		end
	end

	-- attach to existing children
	for _, inst in ipairs(parent:GetChildren()) do
		attach(inst)
	end

	-- listen for added / removed children
	local addedConn = parent.ChildAdded:Connect(attach)
	local removedConn = parent.ChildRemoved:Connect(detach)

	return function()
		addedConn:Disconnect()
		removedConn:Disconnect()

		for inst, f in pairs(cleanups) do
			cleanups[inst] = nil
			f()
		end

		table.clear(cleanups)
	end
end
