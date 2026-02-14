local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Tags = require(ReplicatedStorage.Shared.Data.Tags)
local Utils = require(ReplicatedStorage.Shared.Modules.Utils)
local Valids = require(ReplicatedStorage.Shared.Modules.Valids)

local DragService = {}

export type DragService = typeof(DragService) & {
	networker: Networker.Server,
}

--/ /-----------------------------------------------/ /--

function DragService.init(self: DragService)
	self.networker = Networker.Server.new(script.Name, self, {
		{
			Handler = self.drag,
			Debounce = 0.05,
		},
	})
end

function DragService._startDragging(_: DragService, model: Model, playerId: number, player: Player)
	if Valids.isAnchored(model) then
		Utils.setAnchored(model, false)
	end

	model:AddTag(Tags.Dragged)
	model:SetAttribute("DraggedBy", playerId)
	Utils.setCollisionGroup(model, "Dragged")
	Utils.setNetworkOwner(model, player)
end

function DragService._stopDragging(_: DragService, model: Model)
	model:RemoveTag(Tags.Dragged)
	model:SetAttribute("DraggedBy", nil)
	Utils.setCollisionGroup(model, "Default")
end

--/ /-----------------------------------------------/ /--

function DragService.drag(self: DragService, player: Player, model: Model?, pickup: boolean): boolean
	if not model then
		return true
	end

	local playerId = player.UserId
	local draggerId = model:GetAttribute("DraggedBy")

	if pickup then
		if draggerId then
			return false
		end
		if not model:HasTag(Tags.Draggable) then
			return false
		end
		if model:HasTag(Tags.Welded) then
			return false
		end

		self:_startDragging(model, playerId, player)
		return true
	else
		if draggerId == playerId then
			self:_stopDragging(model)
			return true
		end
	end

	return false
end

return Service(script.Name, DragService) :: DragService
