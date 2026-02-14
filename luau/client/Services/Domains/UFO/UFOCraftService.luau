local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local ActiveReceiptContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveReceiptContext)
local ActiveReceiptsContext = require(StarterPlayer.StarterPlayerScripts.Client.Contexts.ActiveReceiptsContext)
local AlertService = require(StarterPlayer.StarterPlayerScripts.Client.Services.Core.AlertService)
local Auditor = require(ReplicatedStorage.Shared.Modules.Auditor)
local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)

local log = Logger.new(script.Name)

local UCS = {}

export type UCS = typeof(UCS) & {
	networker: Networker.Client,
}

function UCS.init(self: UCS)
	self.networker = Networker.Client.new(script.Name, self, {})
end

--/ /-----------------------------------------------/ /--

function UCS.tryCraft(self: UCS): boolean
	local receiptsCtx, receiptCtx = ActiveReceiptsContext:get(), ActiveReceiptContext:get()
	if not receiptsCtx or not receiptCtx then
		return false
	end
	if not receiptCtx.State.IsCraftable then
		return false
	end

	local ok, why = self.networker:fetch("craft", receiptsCtx.UfoId, receiptCtx.Id)
	if not ok then
		AlertService:warn(why)
		log:warn(why)
	end

	Auditor.play("Crafted")
	return ok
end

return Service(script.Name, UCS) :: UCS
