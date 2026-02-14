local Players = game:GetService("Players")
local RunService = game:GetService("RunService")

local _Component = require(script._Index._Component)
local _Service = require(script._Index._Service)

local blackListMap: { [Instance]: true } = {}
local _paths: { [Instance]: true } = {}
local _conns: { RBXScriptConnection } = {}
local _modules: { [string]: Module } = {}

local Grace = {}
Grace._assembled = false
Grace._settings = {
	ancestorBlackList = {},
} :: Settings

type Module = { [any]: any }

type Settings = {
	ancestorBlackList: { Instance },
}

export type Grace = typeof(Grace)

local CLIENT_SOURCE_NAME = "Client"

--/ /-----------------------------------------------/ /--

local function createBlackListMap()
	local ancBlackList: { Instance } = Grace._settings.ancestorBlackList or {}
	for _, anc in ipairs(ancBlackList) do
		blackListMap[anc] = true
	end
end

local function isOwnAncInBlackList(inst: Instance): boolean
	for anc in pairs(blackListMap) do
		if anc:IsAncestorOf(inst) then
			return true
		end
	end
	return false
end

--/ /-----------------------------------------------/ /--

local function handleModule(inst: Instance)
	if not inst:IsA("ModuleScript") or isOwnAncInBlackList(inst) then
		return
	end

	local ok, result = xpcall(function()
		return require(inst)
	end, debug.traceback)
	if not ok then
		warn(`[Grace] Module "{inst:GetFullName()}" failed loaded! Error: {result}`)
		return
	end

	initModule(result)
	startModule(result)

	_modules[inst.Name] = result
end

local function connectPath(path: Instance)
	local conn = path.DescendantAdded:Connect(handleModule)
	table.insert(_conns, conn)
end

local function handlePath(path: Instance)
	for _, inst in ipairs(path:GetDescendants()) do
		handleModule(inst)
	end

	connectPath(path)
end

local function requireModules()
	for path in pairs(_paths) do
		if blackListMap[path] then
			continue
		end

		handlePath(path)
	end
end

--/ /-----------------------------------------------/ /--

function initModule(module: Module): (boolean, string?)
	if typeof(module) ~= "table" then
		return true
	end

	if module.init and typeof(module.init) == "function" then
		local ok, err = pcall(function()
			module:init()
			module.init = nil
		end)
		if not ok then
			return false, err
		end
	end

	return true
end

function startModule(module: Module): (boolean, string?)
	if typeof(module) ~= "table" then
		return true
	end

	if module.start and typeof(module.start) == "function" then
		local ok, err = pcall(function()
			module:start()
			module.start = nil
		end)
		if not ok then
			return false, err
		end
	end

	return true
end

--/ /-----------------------------------------------/ /--

local function initSimpleModules()
	for name, module in pairs(_modules) do
		local ok, err = initModule(module)
		if not ok then
			warn(`[Grace] ⚠️ Failed to init module {name}: {err}!`)
		end
	end
end

local function startSimpleModules()
	for name, module in pairs(_modules) do
		local ok, err = startModule(module)
		if not ok then
			warn(`[Grace] ⚠️ Failed to start module {name}: {err}!`)
		end
	end
end

--/ /-----------------------------------------------/ /--

local function getSortedServices(): { Module }
	local services = _Service.getServices()

	local sorted = {}
	for _, module in pairs(services) do
		table.insert(sorted, module)
	end

	table.sort(sorted, function(a, b): boolean
		return (a.__priority or 0) > (b.__priority or 0)
	end)

	return sorted
end

local function initServices()
	local services = getSortedServices()
	for _, module in ipairs(services) do
		initModule(module)
	end
end

local function startServices()
	local services = getSortedServices()
	for _, module in ipairs(services) do
		startModule(module)
	end
end

--/ /-----------------------------------------------/ /--

local function startComponent(module: { [any]: any })
	if type(module) ~= "table" then
		return
	end

	if module.onStart and type(module.onStart) == "function" then
		module:onStart()
		module.onStart = nil
	end
end

local function startComponents()
	local components = _Component.getComponents()
	local array = {}

	for _, module in pairs(components) do
		table.insert(array, module)
	end

	for _, module in ipairs(array) do
		task.spawn(startComponent, module)
	end
end

--/ /-----------------------------------------------/ /--

local function destroyClonedClientModules()
	if not RunService:IsClient() then
		return
	end

	local player = Players.LocalPlayer
	if not player then
		return
	end

	local scripts = player:WaitForChild("PlayerScripts")
	local client = scripts:WaitForChild(CLIENT_SOURCE_NAME)

	for _, inst in ipairs(client:GetDescendants()) do
		if inst:IsA("ModuleScript") and not inst:FindFirstAncestorOfClass("LocalScript") then
			inst:Destroy()
		end
	end

	-- clear empty folders
	task.delay(5, function()
		for _, inst in ipairs(client:GetDescendants()) do
			if inst:IsA("Folder") then
				local count = 0
				for _, child in ipairs(inst:GetChildren()) do
					if not child:IsA("Folder") then
						count += 1
					end
				end

				if count <= 0 then
					inst:Destroy()
				end
			end
		end
	end)
end

--/ /-----------------------------------------------/ /--

local function listenNewServices()
	local conn = _Service.ServiceAdded:Connect(function(service)
		initModule(service)
		startModule(service)
	end)
	table.insert(_conns, conn)
end

local function listenNewComponents()
	local conn = _Component.ComponentAdded:Connect(function(comp)
		startComponent(comp)
	end)
	table.insert(_conns, conn)
end

--/ /-----------------------------------------------/ /--

function Grace.setSettings(self: Grace, _settings: Settings)
	if self._assembled then
		return
	end

	self._settings = _settings
end

function Grace.addPath(self: Grace, path: Instance)
	if self._assembled or _paths[path] then
		return
	end

	_paths[path] = true
end

function Grace.assembly(self: Grace): boolean
	if self._assembled then
		return false
	end
	self._assembled = true

	destroyClonedClientModules()
	createBlackListMap()

	--/ /-----------------------------------------------/ /--

	requireModules()
	initSimpleModules()
	startSimpleModules()

	listenNewServices()
	listenNewComponents()

	initServices()
	startServices()
	startComponents()

	return true
end

function Grace.teardown(_self: Grace)
	for _, conn in pairs(_conns) do
		conn:Disconnect()
	end
	table.clear(_conns)
end

return Grace :: Grace
