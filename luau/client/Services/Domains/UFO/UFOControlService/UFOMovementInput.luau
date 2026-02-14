local Players = game:GetService("Players")
local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

local player = Players.LocalPlayer

local UMI = {}

type InputState = UFOUtils.InputState

function UMI.updateAxes(state: InputState)
	local char = player.Character
	if not char then
		return
	end

	local hum = char:FindFirstChildOfClass("Humanoid")
	if not hum then
		return
	end

	local moveDir = hum.MoveDirection
	if moveDir.Magnitude < 0.05 then
		state.Forward = 0
		state.Turn = 0
		return
	end

	local camCF = workspace.CurrentCamera.CFrame
	local localDir = camCF:VectorToObjectSpace(moveDir)

	state.Forward = math.clamp(-localDir.Z, -1, 1)
	state.Turn = math.clamp(-localDir.X, -1, 1)
end

return table.freeze(UMI)
