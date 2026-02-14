local RunService = game:GetService("RunService")
local UserInputService = game:GetService("UserInputService")

if RunService:IsServer() then
	return {} :: InputDisplay
end

local InputCategory = require(script.Parent.Data.InputCategory)
local InputMetadata = require(script.Parent.Data.InputMetadata)
local UIFactory = require(script.Parent.UIFactory)

local InputDisplay = {}

export type InputDisplay = typeof(InputDisplay)

function InputDisplay.getButtonDisplay(
	input: Enum.KeyCode | Enum.UserInputType,
	category: string
): Frame
	local buttonDisplay = UIFactory.cloneTemplate("ButtonDisplayFrame") :: Frame

	-- Touch
	if category == InputCategory.Touch and input == Enum.UserInputType.Touch then
		UIFactory.createTouchIcon().Parent = buttonDisplay
		return buttonDisplay
	end

	-- Gamepad
	if category == InputCategory.Gamepad then
		local isKey = (input :: EnumItem).EnumType == Enum.KeyCode
		if isKey then
			local ok, image = pcall(
				UserInputService.GetImageForKeyCode,
				UserInputService,
				input :: Enum.KeyCode
			)
			if ok and image and image ~= "" then
				UIFactory.createGamepadIcon(image).Parent = buttonDisplay
				return buttonDisplay
			end
		end
	end

	-- Keyboard & Mouse
	if category == InputCategory.KeyboardAndMouse then
		-- Mouse
		local mouseImage = InputMetadata.MouseButtonImage[input]
		if mouseImage then
			UIFactory.createMouseIcon(mouseImage).Parent = buttonDisplay
			return buttonDisplay
		end

		-- Keyboard
		UIFactory.createKeyboardBorder().Parent = buttonDisplay

		local buttonText = UserInputService:GetStringForKeyCode(
			input :: Enum.KeyCode
		) or ""

		local buttonImage = InputMetadata.KeyboardButtonImage[input]
			or (buttonText ~= "" and InputMetadata.KeyboardButtonIconMapping[buttonText])
			or nil

		if not buttonImage then
			local mapped = InputMetadata.KeyCodeToTextMapping[input]
			if mapped then
				buttonText = mapped
			end
		end

		if buttonImage then
			UIFactory.createKeyboardIcon(buttonImage).Parent = buttonDisplay
		elseif buttonText ~= "" then
			local fontSize = InputMetadata.KeyCodeToFontSize[input]
				or InputMetadata.DefaultFontSize
			UIFactory.createKeyboardText(buttonText, fontSize).Parent = buttonDisplay
		end
	end

	return buttonDisplay
end

return table.freeze(InputDisplay)
