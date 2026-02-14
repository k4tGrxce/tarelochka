local ReplicatedStorage = game:GetService("ReplicatedStorage")

local UFOUtils = require(ReplicatedStorage.Shared.Utils.UFOUtils)

type InputState = UFOUtils.InputState

local InputState = {}

function InputState.create(): InputState
	return {
		Ascend = false,
		Descend = false,
		Boost = false,
		Forward = 0,
		Turn = 0,
	}
end

function InputState.reset(state: InputState)
	state.Forward = 0
	state.Turn = 0
	state.Ascend = false
	state.Descend = false
	state.Boost = false
end

return table.freeze(InputState)
