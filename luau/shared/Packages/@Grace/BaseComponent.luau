local HttpService = game:GetService("HttpService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local RunService = game:GetService("RunService")

local ComponentUtils = require(script.Parent.ComponentUtils)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)

type Component = ComponentUtils.Component<{}, Instance>

local BC = {}
BC.__index = BC

local ID_ATTR = "Id"

--/ /-----------------------------------------------/ /--

local function waitForChildByPath(parent: Instance, path: string, timeout: number?): (Instance?, string?)
	local currentParent = parent
	local pathSegments = string.split(path, ".")
	if #pathSegments == 0 then
		return nil, "Invalid path"
	end

	timeout = timeout or 10
	local startTime = tick()

	for _, segment in ipairs(pathSegments) do
		local child = currentParent:WaitForChild(segment, timeout)
		if child then
			currentParent = child
		else
			return nil, "Timed out while waiting for " .. segment
		end

		if tick() - startTime > timeout then
			return nil, "Timed out waiting for full path"
		end
	end

	return currentParent
end

--/ /-----------------------------------------------/ /--

function BC.constructor(self: { [any]: any }, inst: Instance): Component
	self.instance = inst
	self.conns = {}
	self.cleanups = {}
	self.attributes = setmetatable({}, {
		__index = function(_: Component, key)
			return inst:GetAttribute(key)
		end,
		__newindex = function(_: Component, key, value)
			inst:SetAttribute(key, value)
		end,
	})

	if RunService:IsServer() then
		local id = self.instance:GetAttribute(ID_ATTR)
		self._id = id or HttpService:GenerateGUID(false)
		if not id then
			self.instance:SetAttribute(ID_ATTR, self._id)
		end
	else
		self:attach(Observers.observeAttribute(self.instance, ID_ATTR, function(v)
			self._id = v
		end))
	end

	return self
end
--/ /-----------------------------------------------/ /--

function BC.getId(self: Component): string
	return self._id
end

function BC.get(self: Component, name: string, parent: Instance?): Instance?
	if not parent then
		return self.instance:FindFirstChild(name, true)
	else
		return parent:FindFirstChild(name, true)
	end
end

function BC.waitFor(self: Component, path: string): Instance?
	local inst, err = waitForChildByPath(self.instance, path)
	if not inst then
		warn(`[{script.Name}] {err}!`)
	end
	return inst
end

function BC.connect(self: Component, conn: RBXScriptConnection)
	table.insert(self.conns, conn)
end

function BC.attach(self: Component, cleanup: () -> ())
	table.insert(self.cleanups, cleanup)
end

function BC.destroy(self: Component)
	local ok, err = pcall(function()
		if self.conns then
			for _, conn in pairs(self.conns) do
				if conn.Connected then
					conn:Disconnect()
				end
			end
			table.clear(self.conns)
		end

		if self.cleanups then
			for _, cleanup in pairs(self.cleanups) do
				cleanup()
			end
			table.clear(self.conns)
		end

		for _, value in pairs(self) do
			if typeof(value) == "table" then
				if value.destroy then
					value:destroy()
				end
			end
		end
	end)

	if not ok then
		warn(`[{script.Name}/destroy] {err}`)
	end
end

return BC
