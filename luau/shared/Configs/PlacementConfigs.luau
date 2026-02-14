export type PlacementAttachmentMode = "Anchored" | "WeldToNearestPart"

export type PlacementConfig = {
	AllowLand: boolean,
	AllowWater: boolean,
	AttachmentMode: PlacementAttachmentMode,
}

local PlacementConfigs: { [string]: PlacementConfig } = {
	Turret_I = {
		AllowLand = true,
		AllowWater = false,
		AttachmentMode = "WeldToNearestPart",
	},

	AutoRod_I = {
		AllowLand = false,
		AllowWater = true,
		AttachmentMode = "Anchored",
	},
}

return table.freeze(PlacementConfigs)
