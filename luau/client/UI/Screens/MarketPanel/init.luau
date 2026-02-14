local ReplicatedFirst = game:GetService("ReplicatedFirst")
local StarterPlayer = game:GetService("StarterPlayer")

local BasePanel = require(StarterPlayer.StarterPlayerScripts.Client.UI.Screens.Base.BasePanel)
local Tween = require(ReplicatedFirst.Scripts.Packages.Tween)

local MP = setmetatable({}, BasePanel)

export type MP = typeof(MP) & BasePanel.BasePanel & {
	alien: ImageLabel,
}

function MP.init(self: MP)
	BasePanel.constructor(self, script.Name)
	self.alien = self.exit:FindFirstChild("Alien", true)
end

function MP.start(self: MP)
	self.exit.MouseEnter:Connect(function()
		Tween.tween(self.alien, { ImageTransparency = 0 })
	end)
	self.exit.MouseLeave:Connect(function()
		Tween.tween(self.alien, { ImageTransparency = 1 })
	end)
end

return MP :: MP
