local CollectionService = game:GetService("CollectionService")
local RunService = game:GetService("RunService")

if not RunService:IsClient() then
	return {}
end

type Connections = { RBXScriptConnection }

local AC = {}

local DEFAULT_TAG = script.Name

--/ /-----------------------------------------------/ /--

local function setupAutoResize(scrolling: ScrollingFrame)
	local layout = scrolling:FindFirstChildWhichIsA("UIListLayout") or scrolling:FindFirstChildWhichIsA("UIGridLayout") :: UIListLayout | UIGridLayout | nil
	local padding = scrolling:FindFirstChildWhichIsA("UIPadding")

	if not layout then
		warn(`[{script.Name}] Layout not found in {scrolling:GetFullName()}!`)
		return
	end

	local function updateCanvas()
		local contentSize: Vector2 = layout.AbsoluteContentSize
		local offsetX = 0
		local offsetY = 0

		if padding then
			offsetX += padding.PaddingLeft.Offset + padding.PaddingRight.Offset
			offsetY += padding.PaddingTop.Offset + padding.PaddingBottom.Offset
		end

		-- +10 — небольшой запас, чтобы не обрезало
		local dir = scrolling.ScrollingDirection
		if dir == Enum.ScrollingDirection.X then
			scrolling.CanvasSize = UDim2.fromOffset(contentSize.X + offsetX + 10, 0)
		elseif dir == Enum.ScrollingDirection.Y then
			scrolling.CanvasSize = UDim2.fromOffset(0, contentSize.Y + offsetY + 10)
		else -- Enum.ScrollingDirection.XY (на всякий случай поддержим оба)
			scrolling.CanvasSize = UDim2.fromOffset(contentSize.X + offsetX + 10, contentSize.Y + offsetY + 10)
		end
	end

	updateCanvas()

	local connections: Connections = {}

	table.insert(connections, layout:GetPropertyChangedSignal("AbsoluteContentSize"):Connect(updateCanvas))

	if padding then
		table.insert(connections, padding:GetPropertyChangedSignal("PaddingLeft"):Connect(updateCanvas))
		table.insert(connections, padding:GetPropertyChangedSignal("PaddingRight"):Connect(updateCanvas))
		table.insert(connections, padding:GetPropertyChangedSignal("PaddingTop"):Connect(updateCanvas))
		table.insert(connections, padding:GetPropertyChangedSignal("PaddingBottom"):Connect(updateCanvas))
	end

	-- если вдруг поменяли направление скролла в рантайме — пересчитаем
	table.insert(connections, scrolling:GetPropertyChangedSignal("ScrollingDirection"):Connect(updateCanvas))

	-- очистка при удалении скролла из иерархии
	-- (когда parent стал nil)
	local ancConn = scrolling.AncestryChanged:Connect(function(_child, parent)
		if parent == nil then
			for _, c in connections do
				if c.Connected then
					c:Disconnect()
				end
			end
			table.clear(connections)
		end
	end)
	table.insert(connections, ancConn)
end

--/ /-----------------------------------------------/ /--

function AC.initialize()
	for _, instance in CollectionService:GetTagged(DEFAULT_TAG) do
		if instance:IsA("ScrollingFrame") then
			setupAutoResize(instance)
		end
	end

	CollectionService:GetInstanceAddedSignal(DEFAULT_TAG):Connect(function(instance: Instance)
		if instance:IsA("ScrollingFrame") then
			setupAutoResize(instance)
		end
	end)
end

--/ /-----------------------------------------------/ /--

AC.initialize()

return table.freeze(AC)
