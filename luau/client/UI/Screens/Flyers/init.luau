local StarterPlayer = game:GetService("StarterPlayer")

local BaseScreen = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BaseScreen)
local Flyer = require(script.Flyer)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)

local F = setmetatable({}, BaseScreen)
F.__index = F

export type F = typeof(F) & BaseScreen.BaseScreen & {
	frame: Frame,
}

local FLYERS_COUNT_RANGE = { 5, 10 }

function F.init(self: F)
	BaseScreen.constructor(self, script.Name)
	self.frame = self.gui:FindFirstChildOfClass("Frame")
end

function F.start(self: F)
	local onCurrencyChanged = function(currency: string, _: number, diff: number)
		if not currency or not diff or diff <= 0 then
			return
		end

		local count = math.random(FLYERS_COUNT_RANGE[1], FLYERS_COUNT_RANGE[2])
		count = math.min(count, diff)

		local baseValue = math.floor(diff / count)
		local remainder = diff - baseValue * count

		for _ = 1, count do
			local value = baseValue
			if remainder > 0 then
				value += 1
				remainder -= 1
			end

			local f = Flyer.new()
			f:hide(0)
			f:configure(currency, value)
			f:setPosition(self:_getRandomPosition())
			f:setParent(self.frame)
			f:push()
		end
	end

	Signals.Currency.Changed:Connect(onCurrencyChanged)
end

--/ /-----------------------------------------------/ /--

function F._getRandomPosition(_self: F): UDim2
	return UDim2.fromScale(math.random(), math.random())
end

return F :: F
