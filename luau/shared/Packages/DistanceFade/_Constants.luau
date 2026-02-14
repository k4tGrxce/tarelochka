return table.freeze({
	WORKSPACE_FOLDER_PARENT = workspace.Game.Runtime,
	WORKSPACE_FOLDER_NAME = "<DistanceFade>",
	GUI_FOLDER_NAME = "<DistanceFade>",

	DEFAULT_SETTINGS = {
		DistanceOuter = 16,
		DistanceInner = 4,
		EffectRadius = 16,
		EffectRadiusMin = 0,

		EdgeDistanceCalculations = false,

		Texture = "rbxassetid://18838056070",
		TextureTransparency = 0,
		TextureTransparencyMin = 1,

		BackgroundTransparency = 1,
		BackgroundTransparencyMin = 1,

		TextureColor = Color3.fromRGB(255, 255, 255),
		BackgroundColor = Color3.fromRGB(255, 255, 255),

		TextureSize = Vector2.new(8, 8),
		TextureOffset = Vector2.new(0, 0),

		ZOffset = 0,
		AlwaysOnTop = false,
		Brightness = 1,
		LightInfluence = 0,
		MaxDistance = 1000,
		PixelsPerStud = 100,
		SizingMode = Enum.SurfaceGuiSizingMode.PixelsPerStud,
	},

	GRADIENT_CORNER_ROTATIONS = {
		[1] = 45,
		[4] = 135,
		[13] = -45,
		[16] = -135,
	},

	GRADIENT_SIDE_ROTATIONS = {
		[2] = 75,
		[3] = 105,
		[5] = 15,
		[8] = 165,
		[9] = -15,
		[12] = -165,
		[14] = -75,
		[15] = -105,
	},
})
