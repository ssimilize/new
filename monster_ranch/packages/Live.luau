--!strict
--[[
	Live: a small fine-grained reactive core for the interface. Pure Luau, no Roblox calls.

		local coins = Live.Value(0)          coins() reads, coins(5) writes
		local label = Live.Map(function()    a cached derived value; read it with label()
			return coins() .. " coins"
		end)
		local stop = Live.Effect(function()  runs now, and again when something it read changes
			text.Text = label()
			Live.Cleanup(fn)                 runs before the next run and when the effect ends
		end)
		local root, destroy = Live.Scope(function()   owns every Map, Effect and Scope made inside
			return build()
		end)
		Live.Batch(fn)     many writes, one update      Live.Untrack(fn)   read without subscribing
		Live.IsLive(x)     true for a Value or a Map

	What it promises (each line has a case in Live.spec.luau):
	  · No glitches: an effect that reads two Maps of one Value runs once per write, with both new.
	  · Writing the same value does nothing. A table always notifies, even the same one, because its
	    contents may have changed.
	  · What an effect or a scope created is destroyed when it runs again or ends.
	  · A Map only computes: writing a Value or starting an Effect inside one is an error.
	  · An error in one effect is reported through `warn` and never stops the others.
	  · A Map that reads itself, and an effect that keeps triggering itself, give a clear error.
	  · None of the functions you pass may yield (no task.wait, no request): that is an error too.

	Memory: a source holds the effects and Maps that read it, so make them inside a Scope (the UI kit
	does) and call its destroy: after that no source refers to anything the scope created.
]]

export type Value<T> = (() -> T) & ((T) -> ())
export type Map<T> = () -> T

type Node = {
	kind: string, -- value | map | effect | scope
	id: number, -- creation order: an owner always comes before what it owns
	state: number,
	value: any,
	failed: string?, -- a Map whose function failed: the error every read raises
	fn: any,
	running: boolean,
	dead: boolean,
	observers: { [Node]: boolean }, -- who read this (value, map)
	sources: { [Node]: boolean }, -- what this read (map, effect)
	owner: Node?,
	children: { [Node]: boolean },
	cleanups: { () -> () },
	flush: number, -- the update this effect last ran in, and how often
	runs: number,
}

local CLEAN, CHECK, DIRTY = 0, 1, 2 -- CHECK: something further up changed, maybe not for us
local MAX_RUNS = 100 -- of one effect in one update; more is a loop

local Live = {}

local owner: Node? = nil -- what new nodes belong to
local tracker: Node? = nil -- what a read subscribes
local pure = false -- inside a Map
local depth = 0 -- open batches
local flushing = false
local flushId = 0
local queue: { Node } = {}
local nextId = 0

local meta = {} -- of Values and Maps: makes them callable, and tells IsLive

local function newNode(kind: string): Node
	nextId += 1
	return {
		kind = kind,
		id = nextId,
		state = CLEAN,
		value = nil,
		failed = nil,
		fn = nil,
		running = false,
		dead = false,
		observers = {},
		sources = {},
		owner = nil,
		children = {},
		cleanups = {},
		flush = 0,
		runs = 0,
	}
end

local function adopt(node: Node)
	local parent = owner
	if parent then
		node.owner = parent
		parent.children[node] = true
	end
end

-- Runs fn with the given context and puts the old one back, whatever fn does. In a coroutine, so a
-- yield is caught here instead of leaving the context of one component behind for the next.
-- Returns ok, result or error, traceback.
local function run(
	what: string,
	fn: any,
	newOwner: Node?,
	newTracker: Node?,
	newPure: boolean
): (boolean, any, string?)
	local oldOwner, oldTracker, oldPure = owner, tracker, pure
	owner, tracker, pure = newOwner, newTracker, newPure
	local thread = coroutine.create(fn)
	local ok, result = coroutine.resume(thread)
	owner, tracker, pure = oldOwner, oldTracker, oldPure
	if not ok then
		return false, result, debug.traceback(thread, tostring(result))
	end
	if coroutine.status(thread) ~= "dead" then
		pcall(coroutine.close, thread)
		local message = "Live: " .. what .. " must not yield (no waiting and no requests inside it)"
		return false, message, message
	end
	return true, result, nil
end

local function report(message: string)
	warn("[Live] " .. message)
end

-- ─── Ending things ──────────────────────────────────────────────────────────────────

local function unlink(node: Node)
	for source in node.sources do
		source.observers[node] = nil
	end
	table.clear(node.sources)
end

local destroy: (node: Node) -> ()

-- Ends everything the node created, newest first, then runs its cleanups, newest first.
local function disposeOwned(node: Node)
	if next(node.children) ~= nil then
		local children = {}
		for child in node.children do
			table.insert(children, child)
		end
		table.sort(children, function(a, b)
			return a.id > b.id
		end)
		for _, child in children do
			destroy(child)
		end
	end
	while #node.cleanups > 0 do
		local fn = table.remove(node.cleanups) :: () -> ()
		local ok, _, trace = run("a cleanup", fn, nil, nil, node.kind == "map")
		if not ok then
			report("a cleanup failed: " .. tostring(trace))
		end
	end
end

function destroy(node: Node)
	if node.dead then
		return
	end
	node.dead = true
	if node.owner then
		node.owner.children[node] = nil
		node.owner = nil
	end
	disposeOwned(node)
	unlink(node)
	for observer in node.observers do
		observer.sources[node] = nil
	end
	table.clear(node.observers)
	node.fn = nil
end

-- ─── Updating ───────────────────────────────────────────────────────────────────────

local function mark(node: Node, state: number)
	if node.dead or node.state >= state then
		return
	end
	local was = node.state
	node.state = state
	if was ~= CLEAN then
		return -- what reads it already knows
	end
	if node.kind == "effect" then
		table.insert(queue, node)
	else
		for observer in node.observers do
			mark(observer, CHECK)
		end
	end
end

local refreshMap: (node: Node) -> ()

-- Settles a CHECK: brings the Maps it read up to date, which turns it DIRTY if one really changed.
local function settleCheck(node: Node)
	for source in node.sources do
		if source.kind == "map" then
			if source.running then
				node.state = DIRTY -- run it: if the loop is real, the read reports it
			else
				refreshMap(source)
			end
			if node.state == DIRTY then
				return
			end
		end
	end
	node.state = CLEAN
end

function refreshMap(node: Node)
	if node.state == CHECK then
		settleCheck(node)
	end
	if node.state == CLEAN or node.dead then
		return
	end
	disposeOwned(node)
	unlink(node)
	node.running = true
	local ok, result = run("a Map", node.fn, node, node, true)
	node.running = false
	node.state = CLEAN
	local changed
	if ok then
		changed = node.failed ~= nil or result ~= node.value or type(result) == "table"
		node.value, node.failed = result, nil
	else
		changed = true
		node.failed = tostring(result)
	end
	if changed then
		for observer in node.observers do
			mark(observer, DIRTY)
		end
	end
end

local function runEffect(node: Node)
	disposeOwned(node)
	unlink(node)
	node.state = CLEAN -- before the run: a write inside it to something it read counts
	local ok, _, trace = run("an effect", node.fn, node, node, false)
	if not ok then
		report("an effect failed: " .. tostring(trace))
	end
	if node.dead then -- it ended itself: drop what it made after that
		disposeOwned(node)
		unlink(node)
	end
end

local function flush()
	if flushing or depth > 0 or #queue == 0 then
		return
	end
	flushing = true
	flushId += 1
	while #queue > 0 do
		local batch = queue
		queue = {}
		-- Creation order: an owner runs first and destroys what it owned, which is then skipped.
		table.sort(batch, function(a, b)
			return a.id < b.id
		end)
		for _, node in batch do
			if not node.dead then
				if node.state == CHECK then
					settleCheck(node)
				end
				if node.state == DIRTY then
					if node.flush ~= flushId then
						node.flush, node.runs = flushId, 0
					end
					node.runs += 1
					if node.runs > MAX_RUNS then
						node.state = CLEAN
						report(
							string.format(
								"an effect keeps triggering itself, stopped after %d runs: it writes something it reads%s",
								MAX_RUNS,
								" (or two effects write what the other reads)"
							)
						)
					else
						runEffect(node)
					end
				end
			end
		end
	end
	flushing = false
end

-- ─── Reading and writing ────────────────────────────────────────────────────────────

local function read(node: Node): any
	if node.kind == "map" and not node.dead then
		if node.running then
			error("Live: a Map reads itself, directly or through another Map", 3)
		end
		refreshMap(node)
	end
	local reader = tracker
	if reader and not reader.dead and not node.dead then
		node.observers[reader] = true
		reader.sources[node] = true
	end
	if node.failed then
		error(node.failed, 0)
	end
	return node.value
end

local function write(node: Node, value: any)
	if node.kind ~= "value" then
		error("Live: a Map cannot be written; write the Value it is made from", 3)
	elseif pure then
		error("Live: a Map must not write a Value; do it in an Effect", 3)
	end
	local old = node.value
	if type(value) ~= "table" and (value == old or (value ~= value and old ~= old)) then
		return
	end
	node.value = value
	for observer in node.observers do
		mark(observer, DIRTY)
	end
	flush()
end

meta.__call = function(node: any, ...: any): any
	if select("#", ...) == 0 then
		return read(node)
	end
	write(node, (...))
	return nil
end
meta.__tostring = function(node: any): string
	return "Live." .. (if node.kind == "map" then "Map" else "Value")
end

-- ─── The public functions ───────────────────────────────────────────────────────────

function Live.Value<T>(initial: T): Value<T>
	local node = newNode("value")
	node.value = initial
	return setmetatable(node :: any, meta) :: any
end

function Live.Map<T>(fn: () -> T): Map<T>
	assert(type(fn) == "function", "Live.Map expects a function")
	local node = newNode("map")
	node.fn = fn
	node.state = DIRTY -- computed on the first read
	adopt(node)
	return setmetatable(node :: any, meta) :: any
end

-- Ends a node from outside: writes made by its cleanups update the rest once.
local function ender(node: Node): () -> ()
	return function()
		depth += 1
		destroy(node)
		depth -= 1
		flush()
	end
end

-- Runs fn now and whenever something it read changes. Returns a function that ends it.
function Live.Effect(fn: () -> ()): () -> ()
	assert(type(fn) == "function", "Live.Effect expects a function")
	if pure then
		error("Live: a Map must not start an Effect", 2)
	end
	local node = newNode("effect")
	node.fn = fn
	adopt(node)
	depth += 1
	runEffect(node)
	depth -= 1
	flush()
	return ender(node)
end

-- Runs fn once and owns what it creates. Returns its result and a function that ends all of it. A
-- scope made inside an effect or another scope also ends with that one.
function Live.Scope<T>(fn: () -> T): (T, () -> ())
	assert(type(fn) == "function", "Live.Scope expects a function")
	local node = newNode("scope")
	adopt(node)
	local ok, result = run("a Scope", fn, node, nil, pure)
	local stop = ender(node)
	if not ok then
		stop()
		error(result, 0)
	end
	return result, stop
end

function Live.Cleanup(fn: () -> ())
	assert(type(fn) == "function", "Live.Cleanup expects a function")
	local node = owner
	if node == nil then
		error("Live.Cleanup needs an Effect, a Map or a Scope around it", 2)
	end
	table.insert((node :: Node).cleanups, fn)
end

function Live.Batch<T>(fn: () -> T): T
	depth += 1
	local ok, result = run("a Batch", fn, owner, tracker, pure)
	depth -= 1
	flush()
	if not ok then
		error(result, 0)
	end
	return result
end

function Live.Untrack<T>(fn: () -> T): T
	if type(fn) ~= "function" then -- a Value or a Map: callable, but no coroutine takes it
		local value: any = fn
		return Live.Untrack(function()
			return value()
		end)
	end
	local ok, result = run("Untrack", fn, owner, nil, pure)
	if not ok then
		error(result, 0)
	end
	return result
end

function Live.IsLive(x: any): boolean
	return type(x) == "table" and getmetatable(x) == meta
end

-- True inside an Effect, a Map or a Scope, where Live.Cleanup works.
function Live.IsOwned(): boolean
	return owner ~= nil
end

return Live
