local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local GTS = {}

export type GTS = typeof(GTS) & {
	networker: Networker.Client,
}

function GTS.init(self: GTS)
	self.networker = Networker.Client.new(script.Name)
end

--/ /-----------------------------------------------/ /--

function GTS.changeServer(self: GTS)
	self.networker:fire("changeServer")
end

return Service(script.Name, GTS) :: GTS
