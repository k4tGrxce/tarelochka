local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Auditor = require(ReplicatedStorage.Shared.Modules.Auditor)
local Effecter = require(ReplicatedStorage.Shared.Modules.Effecter)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Networker = require(ReplicatedStorage.Shared.Packages.Networker)
local Rarities = require(ReplicatedStorage.Shared.Enums.Rarities)
local Service = require(ReplicatedStorage.Shared.Packages["@Grace"].Service)
local Signal = require(ReplicatedStorage.Shared.Packages.Signal)

local RS = {}
RS.Hooked = Signal.new() :: Signal.Signal<string>
RS.MinigameStarted = Signal.new() :: Signal.Signal<number>
RS.MinigameCanceled = Signal.new() :: Signal.Signal<>

export type RS = typeof(RS) & {
	networker: Networker.Client,
	hookState: string?,
}

--/ /-----------------------------------------------/ /--

local function playCatchEffect(itemName: string, cframe: CFrame)
	local config = Items[itemName]
	if not config or not config.Rarity then
		return
	end

	if config.Rarity == Rarities.Rainbow then
		Effecter.emitAtCFrame("Rainbow-Reward", cframe)
	elseif config.Rarity == Rarities.Angel then
		Effecter.emitAtCFrame("Angel-Reward", cframe)
	end
end

--/ /-----------------------------------------------/ /--

function RS.init(self: RS)
	self.networker = Networker.Client.new(script.Name, self, {
		{
			Handler = self.startFishingMinigame,
		},
		{
			Handler = self.cancelFishingMinigame,
		},
		{
			Handler = self._onFishingCompleted,
		},
	})
	self.hookState = nil
end

--/ /-----------------------------------------------/ /--

function RS.completeFishing(self: RS)
	Auditor.play("MagicHit")

	self.networker:fire("completeFishing")
	self:cancelFishingMinigame()
end

function RS.startFishingMinigame(self: RS, chance: number)
	self.MinigameStarted:Fire(chance)
end

function RS.cancelFishingMinigame(self: RS)
	self.MinigameCanceled:Fire()
end

--/ /-----------------------------------------------/ /--

function RS.cancelHook(self: RS)
	self.networker:fire("cancelHook")
end

function RS.hookAttempt(self: RS, rod: Tool, hitPart: BasePart, callback: (success: boolean, hookType: string?) -> ())
	local success, hookType = self.networker:fetch("hookAttempt", rod, hitPart)
	callback(success, hookType)

	self.hookState = hookType
	if hookType ~= nil then
		self.Hooked:Fire(hookType)
	end
end

function RS.sendFloatCFrame(self: RS, cframe: CFrame)
	self.networker:fire("assignFloatCFrame", cframe)
end

--/ /-----------------------------------------------/ /--

function RS._onFishingCompleted(self: RS, lake: BasePart, itemName: string)
	playCatchEffect(itemName, lake.CFrame)
end

return Service(script.Name, RS) :: RS
