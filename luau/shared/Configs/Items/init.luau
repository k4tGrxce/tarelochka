local ItemTypes = require(script.ItemTypes)

export type Unit = ItemTypes.Unit

export type ItemConfig = ItemTypes.ItemConfig

local function merge(): { [string]: ItemConfig }
	local items: { [string]: ItemConfig } = {}
	for _, module in ipairs(script:GetDescendants()) do
		if module:IsA("ModuleScript") and module.Name ~= "ItemTypes" then
			for k, v in pairs(require(module)) do
				items[k] = v
			end
		end
	end
	return items
end

return table.freeze(merge())
