--[[
	State: replicates server data to clients as a read-only tree.

	  profile.<System>.*  each system's save section (minus Profile.Private keys)
	  session.<System>.*  per-player, not saved
	  global.<System>.*   server-wide

	Only roots a system's contract declares (State = { profile = true, ... }) ever leave the server.

	Systems never send state by hand: they change their data and mark the path dirty
	(ctx:Dirty / ctx:DirtySession / ctx:DirtyGlobal). At flush time the kernel reads the
	*current* value at each dirty path and sends it, so marking the same path many times in
	one frame costs nothing. Patches are also attached to request responses so the client
	sees the new state before the request resolves.

	Arrays must be replicated whole (mark the array's path, never "list.3" after a removal),
	because deleting an array element through a path would leave a hole.

	An answer can get lost, and its patches with it. So the paths that left with answers are kept for a while; a client
	that missed one asks "Kernel.Again" and gets the values these paths have now (Net, core/client/NetClient).
]]

local TableUtil = require(game:GetService("ReplicatedStorage").Packages.TableUtil)

local State = {}
State.__index = State

local KEEP = 300 -- seconds a path that left with an answer is remembered
local SLACK = 2 -- seconds more than the client says: its clock is not ours

function State.new(kernel, transport)
	return setmetatable({
		_kernel = kernel,
		_transport = transport,
		_pending = {}, -- [player] = { [pathString] = true }
		_global = {}, -- global tree: [SystemName] = table
		_globalPending = {}, -- [pathString] = true, without the leading "global."
		_answered = {}, -- [player] = { [pathString] = when it left with an answer }
	}, State)
end

function State:GlobalRoot(systemName: string): { [any]: any }
	local root = self._global[systemName]
	if not root then
		root = {}
		self._global[systemName] = root
	end
	return root
end

-- True when the contract lets the root replicate; reports it otherwise (an error in tests).
function State:_declared(root: string, system: string): boolean
	local contracts = self._kernel.Contracts
	if contracts:Replicates(system, root) then
		return true
	end
	contracts:Undeclared(
		string.format(
			"%s marks its %s state dirty, but its contract has no State.%s = true",
			system,
			root,
			root
		)
	)
	return false
end

-- parts = { "profile" | "session", SystemName, key... }
function State:Dirty(player: any, parts: { any })
	if not self:_declared(parts[1], parts[2]) then
		return
	end
	local set = self._pending[player]
	if not set then
		set = {}
		self._pending[player] = set
	end
	set[TableUtil.joinPath(parts)] = true
end

-- parts = { SystemName, key... }
function State:DirtyGlobal(parts: { any })
	if self:_declared("global", parts[1]) then
		self._globalPending[TableUtil.joinPath(parts)] = true
	end
end

-- The keys of a system's save section that never leave the server.
function State:_privateKeys(system: string): { string }
	local entry = self._kernel._systems[system]
	local spec = entry and entry.module.Profile
	return spec and spec.Private or {}
end

-- The copy of the value at a path that may go to this player, and false when it may not: a private
-- key named by the path itself, or private keys inside a whole section ("profile.Seesaw", from
-- ctx:Dirty(player) with no key).
function State:_publicValue(player: any, parts: { any }): (boolean, any)
	local root, system = parts[1], parts[2]
	local source
	if root == "profile" then
		if parts[3] ~= nil and table.find(self:_privateKeys(system), parts[3]) then
			return false, nil
		end
		source = self._kernel.Data:Get(player)
	elseif root == "session" then
		local record = self._kernel._players[player]
		source = record and record.session
	else
		source = self._global
	end
	local value = TableUtil.deepCopy(TableUtil.getPath(source, { table.unpack(parts, 2) }))
	if root == "profile" and #parts == 2 and type(value) == "table" then
		for _, key in self:_privateKeys(system) do
			value[key] = nil
		end
	end
	return true, value
end

-- Collapses a set of dirty paths: drops any path whose ancestor is also dirty.
local function collapse(set: { [string]: boolean }): { string }
	local list = {}
	for path in set do
		local ancestorDirty = false
		local prefix = ""
		for part in string.gmatch(path, "[^%.]+") do
			prefix = if prefix == "" then part else prefix .. "." .. part
			if prefix ~= path and set[prefix] then
				ancestorDirty = true
				break
			end
		end
		if not ancestorDirty then
			table.insert(list, path)
		end
	end
	table.sort(list)
	return list
end

-- Builds (and clears) the patch list for one player.
function State:TakePatches(player: any): { { any } }
	local set = self._pending[player] or {}
	self._pending[player] = nil
	local patches = {}
	for _, path in collapse(set) do
		local shared = self._shared
		local patch = shared and shared[path]
		if not patch then
			local allowed, value = self:_publicValue(player, TableUtil.splitPath(path))
			patch = allowed and { path, value } or nil
			if patch and shared and string.sub(path, 1, 7) == "global." then
				shared[path] = patch
			end
		end
		if patch then
			table.insert(patches, patch)
		end
	end
	return patches
end

-- The patches that travel with an answer. What was sent is remembered: the answer may never arrive.
function State:AnswerPatches(player: any): { { any } }
	local patches = self:TakePatches(player)
	if #patches > 0 and self._kernel:IsReady(player) then -- whoever left meanwhile is forgotten already
		local now = self._kernel.Clock.Precise()
		local answered = self._answered[player] or {}
		self._answered[player] = answered
		for path, at in answered do
			if now - at > KEEP then
				answered[path] = nil
			end
		end
		for _, patch in patches do
			answered[patch[1]] = now
		end
	end
	return patches
end

-- An answer of the last `seconds` was lost: all that left with answers since then goes along with the next one again.
function State:Again(player: any, seconds: number)
	local since = self._kernel.Clock.Precise() - math.clamp(seconds, 0, KEEP) - SLACK
	local set = self._pending[player] or {}
	for path, at in self._answered[player] or {} do
		if at >= since then
			set[path] = true
		end
	end
	self._pending[player] = set
end

-- Sends every pending patch to every ready player. Called by the kernel on a short timer.
function State:FlushAll()
	local globalPaths = collapse(self._globalPending)
	self._shared = {} -- [path] = the copy all of them get
	self._globalPending = {}
	for _, player in self._kernel:ReadyPlayers() do
		local set = self._pending[player] or {}
		for _, path in globalPaths do
			set["global." .. path] = true
		end
		if next(set) ~= nil then
			self._pending[player] = set
			local patches = self:TakePatches(player)
			if #patches > 0 then
				self._kernel.Traffic:Patches(patches)
				self._transport:SendState(player, { kind = "patch", patches = patches })
			end
		end
	end
	self._shared = nil -- whoever gets a patch with an answer reads what is true then
end

-- Full tree for a player who just became ready: every declared root of every system.
function State:Snapshot(player: any)
	local record = self._kernel._players[player]
	local from = {
		profile = self._kernel.Data:Get(player) or {},
		session = record and record.session or {},
		global = self._global,
	}
	local tree = { profile = {}, session = {}, global = {} }
	for system, roots in self._kernel.Contracts.State do
		for root, declared in roots do
			if declared and from[root][system] ~= nil then
				local _, value = self:_publicValue(player, { root, system })
				tree[root][system] = value
			end
		end
	end
	return tree
end

function State:SendSnapshot(player: any)
	self._pending[player] = nil
	self._transport:SendState(player, { kind = "snapshot", tree = self:Snapshot(player) })
end

function State:Forget(player: any)
	self._pending[player] = nil
	self._answered[player] = nil
end

return State
