--!strict
--[[
	Pool: reuse objects or Instances instead of creating and destroying them (bullets, popups, rows).
	`max` is a hard cap on objects alive at once (in use + idle): Acquire() returns nil at the cap
	instead of growing. `prewarm` creates that many up front so the first burst does not allocate.
	Memory: holds at most `max` objects; Destroy() frees every idle one and any released later.
	Pure Luau: `create`/`reset`/`free` decide what an object is, so specs run it in Lune.

	local pool = Pool.new({ create = makePopup, reset = hide, max = 30, prewarm = 10 })
	local p = pool:Acquire()   ...   pool:Release(p)   pool:Destroy()
]]

export type Options<T> = {
	create: () -> T,
	reset: ((T) -> any)?, -- called on release, before the object goes idle; false: it is spoilt, drop it
	free: ((T) -> ())?, -- called when the pool drops an object (default: Destroy if present)
	max: number,
	prewarm: number?,
}

export type Pool<T> = {
	Acquire: (self: Pool<T>) -> T?,
	Release: (self: Pool<T>, obj: T) -> (),
	Stats: (self: Pool<T>) -> { idle: number, inUse: number, max: number },
	Destroy: (self: Pool<T>) -> (),
}

local Pool = {}

local function defaultFree(obj: any)
	if typeof(obj) == "Instance" or (type(obj) == "table" and type(obj.Destroy) == "function") then
		obj:Destroy()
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

	function self:Acquire(): T?
		assert(not destroyed, "Pool: Acquire after Destroy")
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

	function self:Release(obj: T)
		if not inUse[obj] then
			return -- not ours, or released twice
		end
		inUse[obj] = nil
		inUseCount -= 1
		if destroyed then
			free(obj)
			return
		end
		if opts.reset and opts.reset(obj) == false then
			free(obj)
			return
		end
		table.insert(idle, obj)
	end

	function self:Stats()
		return { idle = #idle, inUse = inUseCount, max = opts.max }
	end

	function self:Destroy()
		destroyed = true
		for _, obj in idle do
			free(obj)
		end
		table.clear(idle)
	end

	return self
end

return Pool
