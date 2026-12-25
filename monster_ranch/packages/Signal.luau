--!strict
--[[
	Signal: a tiny synchronous event emitter in pure Luau (no BindableEvent), so it runs in Lune specs
	and in Roblox alike.

	Handlers run in connection order, on the thread that calls Fire; a handler that yields delays the
	rest. An error in one handler is reported through `warn` and never stops the others. Memory: one
	table per connection, freed on Disconnect; Destroy() drops them all.

		local changed = Signal.new()
		local conn = changed:Connect(function(value) print(value) end)
		changed:Once(fn)   changed:Fire(42)   conn:Disconnect()   changed:Destroy()
]]

export type Connection = { Connected: boolean, Disconnect: (self: Connection) -> () }

export type Signal<T...> = {
	Connect: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
	Once: (self: Signal<T...>, fn: (T...) -> ()) -> Connection,
	Fire: (self: Signal<T...>, T...) -> (),
	Count: (self: Signal<T...>) -> number,
	Destroy: (self: Signal<T...>) -> (),
}

local Trace = require(script.Parent.Trace)

local Signal = {}

function Signal.new<T...>(): Signal<T...>
	local handlers: { [Connection]: (T...) -> () } = {}
	local order: { Connection } = {}
	local self = {} :: Signal<T...>

	function self:Connect(fn: (T...) -> ()): Connection
		assert(type(fn) == "function", "Signal:Connect expects a function")
		local conn = { Connected = true } :: Connection
		function conn.Disconnect(c: Connection)
			if not c.Connected then
				return
			end
			c.Connected = false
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

	function self:Once(fn: (T...) -> ()): Connection
		local conn: Connection
		conn = self:Connect(function(...: T...)
			conn:Disconnect()
			fn(...)
		end)
		return conn
	end

	function self:Fire(...: T...)
		-- Copy so handlers may connect or disconnect while firing.
		for _, conn in table.clone(order) do
			local fn = handlers[conn]
			if fn then
				local ok, err = xpcall(fn :: any, Trace, ...)
				if not ok then
					warn("[Signal] handler error: " .. tostring(err))
				end
			end
		end
	end

	function self:Count(): number
		return #order
	end

	function self:Destroy()
		for _, conn in table.clone(order) do
			conn:Disconnect()
		end
	end

	return self
end

return Signal
