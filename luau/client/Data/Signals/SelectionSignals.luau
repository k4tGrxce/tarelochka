local ReplicatedStorage = game:GetService("ReplicatedStorage")

local Raycaster = require(ReplicatedStorage:WaitForChild("Shared").Packages.Raycaster)
local Signal = require(ReplicatedStorage:WaitForChild("Shared").Packages.Signal)

return table.freeze({
	ModelChanged = Signal.new() :: Signal.Signal<Model?>,
	ResultComputed = Signal.new() :: Signal.Signal<Raycaster.ExtendedRaycastResult>,
})
