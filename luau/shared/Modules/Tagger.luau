local Tagger = {}

--/ /-----------------------------------------------/ /--

local function forEachTag(predicate: (tag: string) -> (), ...: string)
	local tags = { ... }
	for _, tag in ipairs(tags) do
		if typeof(tag) ~= "string" and tag ~= "" then
			continue
		end

		predicate(tag)
	end
end

--/ /-----------------------------------------------/ /--

function Tagger.addTags(inst: Instance, ...: string)
	forEachTag(function(tag: string)
		inst:AddTag(tag)
	end, ...)
end

function Tagger.removeTags(inst: Instance, ...: string)
	local function handler(tag: string)
		inst:RemoveTag(tag)
	end

	local tags = { ... }
	if #tags <= 0 then
		forEachTag(handler, table.unpack(inst:GetTags()))
	else
		forEachTag(handler, ...)
	end
end

function Tagger.hasAny(inst: Instance, ...: string): boolean
	local checkTags = { ... }
	if #checkTags == 0 then
		return false
	end

	local instTags = inst:GetTags()
	for _, tag in ipairs(checkTags) do
		if typeof(tag) == "string" and tag ~= "" then
			for _, instTag in ipairs(instTags) do
				if instTag == tag then
					return true
				end
			end
		end
	end

	return false
end

return table.freeze(Tagger)
