local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Logger = require(ReplicatedStorage.Shared.Packages.Logger)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)
local t = require(ReplicatedStorage.Packages.t)

local log = Logger.new(script.Name)

local UCS = {}
UCS.activeUFOs = {} :: { [Player]: Model }
UCS.playerInputs = {} :: { [Player]: InputState }

type InputState = UFOUtils.InputState

export type ActiveUFOData = {
	Id: string,
	Model: Model,
	Input: InputState,
}

export type UCS = typeof(UCS) & {
	networker: Networker.Server,
}

--/ /-----------------------------------------------/ /--

function UCS.init(self: UCS)
	self.networker = Networker.Server.new(script.Name, self, {
		{ Handler = self._input },
		{ Handler = self._exit },
	})
end

--/ /-----------------------------------------------/ /--

function UCS.getActiveData(self: UCS): { [Player]: ActiveUFOData }
	local data: { [Player]: ActiveUFOData } = {}
	for player, ufo in pairs(self.activeUFOs) do
		local input = self.playerInputs[player]
		if not input then
			continue
		end

		data[player] = {
			Id = ufo:GetAttribute("Id"),
			Model = ufo,
			Input = input,
		}
	end
	return data
end

--/ /-----------------------------------------------/ /--

function UCS.control(self: UCS, ufo: Model, player: Player)
	if self.activeUFOs[player] then
		return
	end

	-- if ufo.PrimaryPart then
	-- 	ufo.PrimaryPart:SetNetworkOwner(player)
	-- end

	self.activeUFOs[player] = ufo
	self.networker:fire(player, "_onEntered", ufo)
end

function UCS.release(self: UCS, ufo: Model)
	for player, activeUFO in pairs(self.activeUFOs) do
		if activeUFO == ufo then
			-- if ufo.PrimaryPart then
			-- 	ufo.PrimaryPart:SetNetworkOwner(nil)
			-- end

			self.activeUFOs[player] = nil
			self.networker:fire(player, "_onExited", ufo)
			break
		end
	end
end

--/ /-----------------------------------------------/ /--

function UCS._input(self: UCS, player: Player, input: InputState)
	if not t.interface({
		Ascend = t.boolean,
		Descend = t.boolean,
		Boost = t.boolean,
	})(input) then
		log:warn(`Invalid input state from player!`)
		return
	end

	self.playerInputs[player] = input
end

function UCS._exit(self: UCS, player: Player)
	local ufo = self.activeUFOs[player]
	if not ufo then
		return
	end

	local seat = ufo:FindFirstChild("VehicleSeat", true) :: VehicleSeat
	if seat and seat.Occupant then
		seat:Sit(nil)
	end

	self:release(ufo)
end

--/ /-----------------------------------------------/ /--

return Service(script.Name, UCS) :: UCS
