local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Images = require(ReplicatedStorage.Shared.Data.Images)

export type BaseResource = "Wood" | "Scrap" | "Fabric" | "AlienComponent" | "RainbowComponent"

export type BaseResourceConfig = {
	Image: string,
	LayoutOrder: number,
}

local BaseResourceConfigs: { [BaseResource]: BaseResourceConfig } = {
	Wood = {
		Image = Images.Resources.Wood,
		LayoutOrder = 1,
	},

	Scrap = {
		Image = Images.Resources.Scrap,
		LayoutOrder = 2,
	},

	Fabric = {
		Image = Images.Resources.Fabric,
		LayoutOrder = 3,
	},

	AlienComponent = {
		Image = Images.Resources.AlienComponent,
		LayoutOrder = 4,
	},

	RainbowComponent = {
		Image = Images.Resources.RainbowComponent,
		LayoutOrder = 4,
	},
}

return table.freeze(BaseResourceConfigs)
