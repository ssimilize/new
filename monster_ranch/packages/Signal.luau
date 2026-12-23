--!strict
--[[
	Signal: a pure-Luau event (no BindableEvent), so it runs in Lune specs and in Roblox alike.
	Handlers run synchronously, in connect order, on the firing thread; a handler that yields
	delays the rest. Memory: one table per connection, freed on disconnect; destroy() drops all.

	local s = Signal.new()
	local c = s:connect(function(a, b) end)   s:once(fn)   s:fire(a, b)   c:disconnect()   s:destroy()
]]

export type Connection = { connected: boolean, disconnect: (self: Connection) -> () }

export type Signal<T...> = {
	connect: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
	once: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
	fire: (self: Signal<T...>, T...) -> (),
	destroy: (self: Signal<T...>) -> (),
}

local Signal = {}

function Signal.new<T...>(): Signal<T...>
	local handlers: { [Connection]: (T...) -> () } = {}
	local order: { Connection } = {}
	local self = {} :: Signal<T...>

	function self:connect(fn: (T...) -> ()): Connection
		local conn = { connected = true } :: Connection
		function conn.disconnect(c: Connection)
			if not c.connected then
				return
			end
			c.connected = false
			handlers[c] = nil
			local i = table.find(order, c)
			if i then
				table.remove(order, i)
			end
		end
		handlers[conn] = fn
		table.insert(order, conn)
		return conn
	end

	function self:once(fn: (T...) -> ()): Connection
		local conn: Connection
		conn = self:connect(function(...: T...)
			conn:disconnect()
			fn(...)
		end)
		return conn
	end

	function self:fire(...: T...)
		-- Snapshot so handlers may connect or disconnect while firing.
		for _, conn in table.clone(order) do
			local fn = handlers[conn]
			if fn then
				fn(...)
			end
		end
	end

	function self:destroy()
		for _, conn in table.clone(order) do
			conn:disconnect()
		end
	end

	return self
end

return Signal
