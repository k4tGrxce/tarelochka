export type InputCategoryType = "KeyboardAndMouse" | "Gamepad" | "Touch" | "Unknown"

local InputCategory = {
	KeyboardAndMouse = "KeyboardAndMouse",
	Gamepad = "Gamepad",
	Touch = "Touch",
	Unknown = "Unknown",
}

return table.freeze(InputCategory)
