local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local AS = {}

export type AS = typeof(AS) & {
	networker: Networker.Networker,
}

function AS.init(self: AS)
	self.networker = Networker.new(script.Name, self, {})
end

--/ /-----------------------------------------------/ /--

function AS.global(self: AS, player: Player, text: string)
	self.networker:fire(player, "global", text)
end

function AS.globalAll(self: AS, text: string)
	self.networker:fireAll("global", text)
end

function AS.globalExcept(self: AS, exceptPlayer: Player, text: string)
	self.networker:fireExcept(exceptPlayer, "global", text)
end

--/ /-----------------------------------------------/ /--

function AS.info(self: AS, player: Player, text: string)
	self.networker:fire(player, "info", text)
end

function AS.infoAll(self: AS, text: string)
	self.networker:fireAll("info", text)
end

function AS.infoExcept(self: AS, exceptPlayer: Player, text: string)
	self.networker:fireExcept(exceptPlayer, "info", text)
end

--/ /-----------------------------------------------/ /--

function AS.warn(self: AS, player: Player, text: string)
	self.networker:fire(player, "warn", text)
end

function AS.warnAll(self: AS, text: string)
	self.networker:fireAll("warn", text)
end

function AS.warnExcept(self: AS, exceptPlayer: Player, text: string)
	self.networker:fireExcept(exceptPlayer, "warn", text)
end

--/ /-----------------------------------------------/ /--

function AS.error(self: AS, player: Player, text: string)
	self.networker:fire(player, "error", text)
end

function AS.errorAll(self: AS, text: string)
	self.networker:fireAll("error", text)
end

function AS.errorExcept(self: AS, exceptPlayer: Player, text: string)
	self.networker:fireExcept(exceptPlayer, "error", text)
end

return Service(script.Name, AS) :: AS
