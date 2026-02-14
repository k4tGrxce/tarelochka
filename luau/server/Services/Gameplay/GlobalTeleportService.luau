local ReplicatedStorage = game:GetService("ReplicatedStorage")
local TeleportService = game:GetService("TeleportService")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local log = Logger.new(script.Name)

local GTS = {}
GTS._changeServerOptions = Instance.new("TeleportOptions")
GTS._changeServerOptions.ShouldReserveServer = false

export type GTS = typeof(GTS) & {
	networker: Networker.Server,
}

function GTS.init(self: GTS)
	self.networker = Networker.Server.new(script.Name, self, { {
		Handler = self.changeServer,
	} })
end

--/ /-----------------------------------------------/ /--

function GTS.changeServer(self: GTS, player: Player)
	local ok, err = pcall(function()
		return TeleportService:TeleportAsync(game.PlaceId, { player }, self._changeServerOptions)
	end)

	if not ok then
		log:warn(err)
	end
end

return Service(script.Name, GTS) :: GTS
