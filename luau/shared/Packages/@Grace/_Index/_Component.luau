local CollectionService = game:GetService("CollectionService")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Signal = require(ReplicatedStorage.Shared.Packages.Signal)
local _ComponentUtils = require(script.Parent.Parent.ComponentUtils)

local _Component = {}
_Component.ComponentAdded = Signal.new() :: Signal.Signal<_ComponentUtils.Component<{}, Instance>>

local _watching: { [Instance]: RBXScriptConnection } = {}
local _components: { [Instance]: Component<{}, Instance> } = {}
local _connectedTags: { [string]: true } = {}

type Component<A, T> = _ComponentUtils.Component<A, T>

type ComponentOptions = {
	ancestorWhiteList: { Instance }?,
    ancestorBlackList: { Instance }?,
}

type ComponentConstructor<A, T> = {
	new: (inst: Instance) -> Component<A, T>,
	onStart: ((self: any) -> ())?,
}

export type _Component = typeof(_Component) & {}

--/ /-----------------------------------------------/ /--

local function validateAncestors(
	inst: Instance,
	ancestorWhiteList: { Instance }?,
	ancestorBlackList: { Instance }?
): boolean
	local wl = ancestorWhiteList or {}
	local bl = ancestorBlackList or {}

	-- ❌ BlackList имеет приоритет
	for _, anc in bl do
		if anc:IsAncestorOf(inst) then
			return false
		end
	end

	-- ✅ WhiteList
	if #wl == 0 then
		return true
	end

	for _, anc in wl do
		if anc:IsAncestorOf(inst) then
			return true
		end
	end

	return false
end

local function ensureComponent(inst: Instance, class: ComponentConstructor<any, any>, opts: ComponentOptions)
	local valid = validateAncestors(inst, opts.ancestorWhiteList, opts.ancestorBlackList)
	local existing = _components[inst]

	if valid then
		if existing then
			return
		end
		local component = class.new(inst)
		component.onStart = class.onStart
		_components[inst] = component
		_Component.ComponentAdded:Fire(component)
	else
		if existing then
			existing:destroy()
			_components[inst] = nil
		end
	end
end



local function onInstanceAdded(inst: Instance, class: ComponentConstructor<any, any>, opts: ComponentOptions)
	if _watching[inst] then
		return
	end

	ensureComponent(inst, class, opts)

	_watching[inst] = inst.AncestryChanged:Connect(function()
		ensureComponent(inst, class, opts)
	end)

	inst.Destroying:Once(function()
		local comp = _components[inst]
		if comp then
			comp:destroy()
			_components[inst] = nil
		end

		local conn = _watching[inst]
		if conn then
			conn:Disconnect()
			_watching[inst] = nil
		end
	end)
end


--/ /-----------------------------------------------/ /--

function _Component.getComponents(): typeof(_components)
    return _components
end

function _Component.createComponent<A, T>(
	tag: string,
	class: ComponentConstructor<A, T>,
	opts: ComponentOptions
): ComponentConstructor<A, T>
	if not _connectedTags[tag] then
		for _, inst in ipairs(CollectionService:GetTagged(tag)) do
			onInstanceAdded(inst, class, opts)
		end

		CollectionService:GetInstanceAddedSignal(tag):Connect(function(inst: Instance)
			onInstanceAdded(inst, class, opts)
		end)

		_connectedTags[tag] = true
	else
		warn(`[Component] Tag "{tag}" already connected!`)
	end

	return class
end

return table.freeze(_Component) :: _Component
