export type AdminData = {
	Role: string,
}

local Admins: { [number]: AdminData } = {
	-- sergey director
	[1962378458] = {
		Role = "Owner",
	},

	-- sergey gribanov
	[8271022092] = {
		Role = "Admin",
	},

	-- k4tgrxce
	[863969273] = {
		Role = "Developer",
	},

	-- vanilla
	[9635646009] = {
		Role = "YouTuber",
	},

	-- stepanchik
	[8087403767] = {
		Role = "Admin",
	},
}

return table.freeze(Admins)
