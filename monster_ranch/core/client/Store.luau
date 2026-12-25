--[[
	Store: the client's read-only mirror of replicated state: profile.<System>, session.<System>,
	global.<System>, as far as the systems' contracts declare them.

		store:Get("profile.Wallet.coins")
		local conn = store:Watch("profile.Pets.list", function(list) ... end)
		conn:Disconnect()
		local coins, release = store:Use("profile.Wallet.coins")   a Live value; systems call ctx:Use(path)

	Watch calls the callback once immediately (after the first snapshot) and again whenever a patch
	touches the watched path, one of its ancestors or descendants. All Live values one patch changes
	are written in one batch, so the interface updates once, with every new value.
	Never mutate tables returned by Get: they are the store's own data.
]]

local Packages = game:GetService("ReplicatedStorage").Packages
local Live = require(Packages.Live)
local Signal = require(Packages.Signal)
local TableUtil = require(Packages.TableUtil)

local Store = {}
Store.__index = Store

function Store.new()
	return setmetatable({
		_tree = { profile = {}, session = {}, global = {} },
		_watchers = {},
		_live = {}, -- [path] = { value = Live value, users = n }
		Ready = false,
		ReadySignal = Signal.new(),
		Changed = Signal.new(), -- (path: string)
	}, Store)
end

-- What is read is mostly the same few paths, hundreds of times a frame: their pieces are kept. Paths with ids in them would
-- pile up, so all of it is let go when it is much.
local MANY = 2000
local pieces: { [string]: { any } } = {}
local kept = 0

function Store:Get(path: string): any
	local keys = pieces[path]
	if not keys then
		if kept >= MANY then
			pieces, kept = {}, 0
		end
		keys = TableUtil.splitPath(path)
		pieces[path] = keys
		kept += 1
	end
	return TableUtil.getPath(self._tree, keys)
end

local function overlaps(a: string, b: string): boolean
	if a == b then
		return true
	end
	if #a < #b then
		return string.sub(b, 1, #a + 1) == a .. "."
	end
	return string.sub(a, 1, #b + 1) == b .. "."
end

local function touched(path: string, changedPaths: { string }): boolean
	for _, changed in changedPaths do
		if overlaps(changed, path) then
			return true
		end
	end
	return false
end

function Store:_notify(changedPaths: { string })
	Live.Batch(function()
		for path, entry in table.clone(self._live) do
			if touched(path, changedPaths) then
				entry.value(self:Get(path))
			end
		end
		return nil
	end)
	for _, watcher in table.clone(self._watchers) do
		if watcher.connected and touched(watcher.path, changedPaths) then
			task.spawn(watcher.fn, self:Get(watcher.path))
		end
	end
	for _, path in changedPaths do
		self.Changed:Fire(path)
	end
end

function Store:Watch(path: string, fn: (any) -> ())
	local watcher = { path = path, fn = fn, connected = true }
	table.insert(self._watchers, watcher)
	if self.Ready then
		task.spawn(fn, self:Get(path))
	end
	return {
		Disconnect = function()
			watcher.connected = false
			local i = table.find(self._watchers, watcher)
			if i then
				table.remove(self._watchers, i)
			end
		end,
	}
end

-- The value at a path as a Live value, one per path however many use it, and a function that lets go
-- of it. The last one to let go removes it, so paths with ids in them do not pile up.
function Store:Use(path: string): (any, () -> ())
	local entry = self._live[path]
	if not entry then
		entry = { value = Live.Value(self:Get(path)), users = 0 }
		self._live[path] = entry
	end
	entry.users += 1
	local held = true
	return entry.value,
		function()
			if held then
				held = false
				entry.users -= 1
				if entry.users == 0 then
					self._live[path] = nil
				end
			end
		end
end

function Store:ApplySnapshot(tree)
	self._tree = {
		profile = tree.profile or {},
		session = tree.session or {},
		global = tree.global or {},
	}
	local wasReady = self.Ready
	self.Ready = true
	if not wasReady then
		self.ReadySignal:Fire()
	end
	self:_notify({ "profile", "session", "global" })
end

function Store:ApplyPatches(patches: { { any } })
	if not patches or #patches == 0 then
		return
	end
	local changed = {}
	for _, patch in patches do
		local path, value = patch[1], patch[2]
		TableUtil.setPath(self._tree, TableUtil.splitPath(path), value)
		table.insert(changed, path)
	end
	if self.Ready then
		self:_notify(changed)
	end
end

function Store:WhenReady(fn: () -> ())
	if self.Ready then
		task.spawn(fn)
		return nil
	end
	return self.ReadySignal:Once(fn)
end

return Store
