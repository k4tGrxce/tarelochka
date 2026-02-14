export type AutoRodConfig = {
	IntervalMin: number, -- сек
	IntervalMax: number, -- сек
}

local AutoRodConfigs: { [string]: AutoRodConfig } = {
	AutoRod_I = {
		IntervalMin = 8,
		IntervalMax = 14,
	},
}

return table.freeze(AutoRodConfigs)
