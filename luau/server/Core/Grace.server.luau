local ReplicatedStorage = game:GetService("ReplicatedStorage")
local ServerScriptService = game:GetService("ServerScriptService")

local _Grace = require(ReplicatedStorage.Shared.Packages["@Grace"])

_Grace:addPath(ReplicatedStorage.Shared)
_Grace:addPath(ServerScriptService.Server)
_Grace:assembly()
