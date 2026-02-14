local T = {}
T.__index = T

export type Templater<T> = typeof(T) & {
	_cached: { [string]: Instance },
	_warnIfNotFound: boolean,
	path: Instance,
	recursive: boolean,
}

function T.new<T>(path: Instance, recursive: boolean?, warnIfNotFound: boolean?): Templater<T>
	local self = setmetatable({}, T)
	self._cached = {}
	self._warnIfNotFound = warnIfNotFound or true
	self.path = path
	self.recursive = recursive or false
	return self
end

--/ /-----------------------------------------------/ /--

function T.getTemplate<T>(self: Templater<T>, name: string): T?
	if self._cached[name] then
		return self._cached[name] :: any
	end

	local template = self.path:FindFirstChild(name, self.recursive)
	if not template and self._warnIfNotFound then
		return warn(`[Templater] Template "{name}" not found in: {self.path:GetFullName()}!`)
	end

	self._cached[name] = template
	return template
end

function T.clone<T>(self: Templater<T>, name: string): T?
	local template = self:getTemplate(name)
	return template and template:Clone() or nil
end

return table.freeze(T)
