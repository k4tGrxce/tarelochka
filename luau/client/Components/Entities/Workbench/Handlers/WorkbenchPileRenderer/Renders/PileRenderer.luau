local PileConfigs = require(script.Parent.Parent.Data.PileConfigs)

local PR = {}
PR.__index = PR

export type PileConfig = PileConfigs.PileConfig

export type PR = typeof(PR) & {
	_config: PileConfig,
	root: BasePart,

	render: (self: PR, value: number) -> (),
}

function PR.constructor(self: PR, root: BasePart, config: PileConfig): PR
	self._config = config
	self.root = root
	return self :: PR
end

return table.freeze(PR) :: PR
