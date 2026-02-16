local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local AlertService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.AlertService)
local Auditor = require(ReplicatedStorage.Shared.Modules.Auditor)
local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local MBS = {}

export type MBS = typeof(MBS) & {
	networker: Networker.Networker,
}

local EVENT_AMBIENT_MUSIC = "PsychoClown"

function MBS.init(self: MBS)
	self.networker = Networker.new(script.Name, self, {
		{ Handler = self._onMeteorImpact },
		{ Handler = self._onEventStarted },
		{ Handler = self._onEventFinished },
	})
end

--/ /-----------------------------------------------/ /--

function MBS._onMeteorImpact(_: MBS, hitPos: Vector3)
	Effecter.emitAtPosition("Meteor-Impact", hitPos)
	AlertService:warn("☄️ The meteor has crashed!")
end

function MBS._onEventStarted(_: MBS)
	Auditor.playAmbient(EVENT_AMBIENT_MUSIC)
end

function MBS._onEventFinished(_: MBS)
	Auditor.playAmbient()
end

return Service(script.Name, MBS) :: MBS
