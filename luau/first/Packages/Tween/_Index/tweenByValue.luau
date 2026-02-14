local TweenUtils = require(script.Parent.Parent.TweenUtils)
local tween = require(script.Parent.tween)

type ValueObject = IntValue | NumberValue | CFrameValue | Vector3Value | Color3Value

type Value = number | CFrame | Vector3 | Color3

--/ /-----------------------------------------------/ /--

local function validate(valueObject: Instance): boolean
	return valueObject:IsA("IntValue") or valueObject:IsA("NumberValue") or valueObject:IsA("CFrameValue") or valueObject:IsA("Vector3Value") or valueObject:IsA("Color3Value")
end

--/ /-----------------------------------------------/ /--

return function(valueObject: ValueObject, startValue: Value, targetValue: Value, onChanged: (value: Value) -> (), opts: TweenUtils.TweenOptions?)
	if not validate(valueObject) then
		error(`[{script.Name}] Assigned not a value object!`)
		return
	end
	(valueObject :: any).Value = startValue

	local conn = valueObject:GetPropertyChangedSignal("Value"):Connect(function()
		return onChanged(valueObject.Value)
	end)

	tween(valueObject, { Value = targetValue }, opts, function()
		valueObject:Destroy()
		conn:Disconnect()
	end)
end
