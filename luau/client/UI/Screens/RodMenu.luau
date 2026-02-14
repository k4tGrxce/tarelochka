local ReplicatedFirst = game:GetService("ReplicatedFirst")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local BaseScreen = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BaseScreen)
local Items = require(ReplicatedStorage.Shared.Configs.Items)
local Observers = require(ReplicatedStorage.Shared.Packages.Observers)
local RodUtils = require(ReplicatedStorage.Shared.Utils.RodUtils)
local Rods = require(ReplicatedStorage.Shared.Data.Tools.Rods)
local Signals = require(StarterPlayer.StarterPlayerScripts.Client.Data.Signals)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local RM = setmetatable({}, BaseScreen)
RM.__index = RM

export type RM = typeof(RM) & BaseScreen.BaseScreen & {
	_xpCleanup: (() -> ())?,
	_levelCleanup: (() -> ())?,

	canvas: CanvasGroup,
	bar: Frame,
	counter: TextLabel,
	icon: ImageLabel,
}

--/ /-----------------------------------------------/ /--

local function getRequiredXP(rod: Tool): number
	local config = Rods[rod.Name]
	if not config then
		return 1
	end

	local level = RodUtils.getLevel(rod)
	return RodUtils.getRequiredXP(level, config.BaseXP, config.Scale)
end

--/ /-----------------------------------------------/ /--

function RM.init(self: RM)
	BaseScreen.constructor(self, script.Name)
	self.canvas = self.gui:FindFirstChildOfClass("CanvasGroup")
	self.bar = self.canvas:FindFirstChild("Bar", true)
	self.counter = self.canvas:FindFirstChild("Counter", true)
	self.icon = self.canvas:FindFirstChild("RodIcon", true)
end

function RM.start(self: RM)
	Signals.Tool.Equipped:Connect(function(tool)
		if tool:GetAttribute("Type") == "Rod" then
			self:_cleanupObserver()
			self:_attachObserver(tool)
			self:onRodEquipped(tool)
		end
	end)

	Signals.Tool.Unequipped:Connect(function(tool)
		if tool:GetAttribute("Type") == "Rod" then
			self:_cleanupObserver()
			self:onRodUnequipped(tool)
		end
	end)
end

--/ /-----------------------------------------------/ /--

function RM.show(self: RM)
	Tween.tween(self.canvas, { GroupTransparency = 0 })
end

function RM.hide(self: RM)
	Tween.tween(self.canvas, { GroupTransparency = 1 })
end

--/ /-----------------------------------------------/ /--

function RM._attachObserver(self: RM, rod: Tool)
	if not self._xpCleanup then
		self._xpCleanup = Observers.observeAttribute(rod, RodUtils.ROD_XP_ATTR, function(xp)
			local required = getRequiredXP(rod)
			local procent = math.clamp(xp / required, 0, 1)
			Tween.tween(self.bar, { Size = UDim2.fromScale(procent, self.bar.Size.Y.Scale) })
		end)
	end

	if not self._levelCleanup then
		self._levelCleanup = Observers.observeAttribute(rod, RodUtils.ROD_LEVEL_ATTR, function(_level)
			self:onRodEquipped(rod)
		end)
	end
end

function RM._cleanupObserver(self: RM)
	if self._xpCleanup then
		self._xpCleanup()
		self._xpCleanup = nil
	end

	if self._levelCleanup then
		self._levelCleanup()
		self._levelCleanup = nil
	end
end

--/ /-----------------------------------------------/ /--

function RM.onRodEquipped(self: RM, rod: Tool)
	if not rod then
		return
	end

	local itemConfig = Items[rod.Name]
	local rodConfig = Rods[rod.Name]

	local level = RodUtils.getLevel(rod)
	local maxLevel = rodConfig and rodConfig.LevelCount or 1

	self.icon.Image = itemConfig and itemConfig.Image or ""

	local levelSign = level >= maxLevel and "MAX" or `{level}/{maxLevel}`
	self.counter.Text = `{levelSign} LVL`

	self:show()
end

function RM.onRodUnequipped(self: RM)
	self:hide()
end

return RM :: RM
