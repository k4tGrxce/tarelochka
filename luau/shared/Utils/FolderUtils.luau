local FU = {}

function FU.getOrCreateSection(parent: Instance, name: string): Folder
	name = `{name}'s`

	local folder = parent:FindFirstChild(name)
	if not folder or not folder:IsA("Folder") then
		folder = Instance.new("Folder")
		folder.Name = name
		folder.Parent = parent
	end
	return folder
end

return table.freeze(FU)
