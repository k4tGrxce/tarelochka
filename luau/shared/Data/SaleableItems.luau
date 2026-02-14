local ReplicatedStorage = game:GetService("ReplicatedStorage")

local MerchantUtils = require(ReplicatedStorage.Shared.Utils.MerchantUtils)

local SaleableItems: { [string]: MerchantUtils.SaleableItem } = {
	RainbowChest = {
		Chance = 0.05,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 35 },
			{ Currency = "Diamonds", Value = 5 },
		},
	},

	RainbowRod = {
		Chance = 0.04,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 35 },
			{ Currency = "Diamonds", Value = 5 },
		},
	},

	RainbowAxe = {
		Chance = 0.04,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 40 },
			{ Currency = "Diamonds", Value = 5 },
		},
	},

	RainbowSack = {
		Chance = 0.03,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 40 },
			{ Currency = "Diamonds", Value = 5 },
		},
	},

	--/ /-----------------------------------------------/ /--

	SpookyAxe = {
		Chance = 0.07,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 30 },
		},
	},

	SpookyRod = {
		Chance = 0.08,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 30 },
		},
	},

	SpookySack = {
		Chance = 0.06,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 25 },
		},
	},

	--/ /-----------------------------------------------/ /--

	AdminAxe = {
		Chance = 0.10,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 28 },
		},
	},

	AdminRod = {
		Chance = 0.10,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 28 },
		},
	},

	--/ /-----------------------------------------------/ /--

	ShadowSack = {
		Chance = 0.12,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 22 },
		},
	},

	--/ /-----------------------------------------------/ /--

	InfernalSack = {
		Chance = 0.14,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 20 },
		},
	},

	IridiumSack = {
		Chance = 0.15,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 20 },
		},
	},

	SingularSack = {
		Chance = 0.16,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 18 },
		},
	},

	GiantSack = {
		Chance = 0.17,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 18 },
		},
	},

	StrongRod = {
		Chance = 0.18,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 16 },
		},
	},

	--/ /-----------------------------------------------/ /--

	GoldenChest = {
		Chance = 0.13,
		PerPlayer = 1,
		Cost = {
			{ Currency = "Coins", Value = 22 },
		},
	},
}

return table.freeze(SaleableItems)
