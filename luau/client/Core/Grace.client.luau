local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local StarterPlayer = game:GetService("StarterPlayer")

local _Grace = require(ReplicatedStorage.Shared.Packages["@Grace"])

local function assembly()
	_Grace:setSettings({
		ancestorBlackList = { Players.LocalPlayer },
	})
	_Grace:addPath(ReplicatedStorage.Shared)
	_Grace:addPath(StarterPlayer.StarterPlayerScripts:WaitForChild("Client"))
	_Grace:assembly()
end

assembly()
