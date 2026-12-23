--!strict
--[[
	Pool: reuse objects or Instances instead of creating and destroying them (bullets, popups, rows).
	`max` is a hard cap on objects alive at once (in use + idle): acquire() returns nil at the cap
	instead of growing. `prewarm` creates that many up front so the first burst does not allocate.
	Memory: holds at most `max` objects; destroy() frees every idle one and any released later.
	Pure Luau: `create`/`reset`/`free` decide what an object is, so specs run it in Lune.

	local pool = Pool.new({ create = makePopup, reset = hide, max = 30, prewarm = 10 })
	local p = pool:acquire()   ...   pool:release(p)   pool:destroy()
]]

export type Options<T> = {
	create: () -> T,
	reset: ((T) -> ())?, -- called on release, before the object goes idle
	free: ((T) -> ())?, -- called when the pool drops an object (default: Destroy/destroy if present)
	max: number,
	prewarm: number?,
}

export type Pool<T> = {
	acquire: (self: Pool<T>) -> T?,
	release: (self: Pool<T>, obj: T) -> (),
	stats: (self: Pool<T>) -> { idle: number, inUse: number, max: number },
	destroy: (self: Pool<T>) -> (),
}

local Pool = {}

local function defaultFree(obj: any)
	local kind = typeof(obj)
	if kind == "Instance" then
		obj:Destroy()
	elseif kind == "table" then
		if type(obj.Destroy) == "function" then
			obj:Destroy()
		elseif type(obj.destroy) == "function" then
			obj:destroy()
		end
	end
end

function Pool.new<T>(opts: Options<T>): Pool<T>
	assert(opts.max >= 1, "Pool: max must be at least 1")
	local free: (T) -> () = opts.free or defaultFree
	local idle: { T } = {}
	local inUse: { [T]: boolean } = {}
	local inUseCount = 0
	local destroyed = false
	local self = {} :: Pool<T>

	for _ = 1, math.min(opts.prewarm or 0, opts.max) do
		table.insert(idle, opts.create())
	end

	function self:acquire(): T?
		assert(not destroyed, "Pool: acquire after destroy")
		local obj = table.remove(idle)
		if obj == nil then
			if inUseCount >= opts.max then
				return nil
			end
			obj = opts.create()
		end
		inUse[obj :: T] = true
		inUseCount += 1
		return obj
	end

	function self:release(obj: T)
		if not inUse[obj] then
			return -- not ours, or released twice
		end
		inUse[obj] = nil
		inUseCount -= 1
		if destroyed then
			free(obj)
			return
		end
		if opts.reset then
			opts.reset(obj)
		end
		table.insert(idle, obj)
	end

	function self:stats()
		return { idle = #idle, inUse = inUseCount, max = opts.max }
	end

	function self:destroy()
		destroyed = true
		for _, obj in idle do
			free(obj)
		end
		table.clear(idle)
	end

	return self
end

return Pool
