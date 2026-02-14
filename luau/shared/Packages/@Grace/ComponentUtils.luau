export type Component<A, T> = {
	_id: string,
	instance: T,
	conns: { RBXScriptConnection },
	cleanups: { () -> () },
	attributes: A,

	onStart: ((self: Component<A, T>) -> ())?,
	getId: (self: Component<A, T>) -> string,
	get: (self: Component<A, T>, name: string) -> Instance?,
	waitFor: (self: Component<A, T>, path: string) -> Instance?,
	connect: (self: Component<A, T>, conn: RBXScriptConnection) -> (),
	destroy: (self: Component<A, T>) -> (),
	constructor: (self: Component<A, T>) -> (),
}

return {}
