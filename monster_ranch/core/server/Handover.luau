--[[
	Handover: something of one player passes to another, or two things change places, and a server that dies at any moment
	neither loses nor doubles it. For things (friends, furniture), as plain data; both players have to be here when it begins.

	Two saves are two keys, and no order of writing two keys is safe. So there is one key more, and it alone decides:
	  1. In one frame the thing leaves its owner's section and lies in a row of her save (`_hand`), and the same row lies in the
	     save of the other one. A row says both halves: what I gave, what I get.   2. Both saves are written.
	  3. The verdict "yes" is written once, under a third key; whoever writes first is right, yes or no.
	  4. Each side closes its row alone, in one save of its own: yes = take what I get, no = back what I gave.
	  5. When both have closed, the verdict is thrown away.
	Who finds an open row when she joins (or a minute later) asks for the verdict; if there is none she writes "no". So nobody
	needs the other one again after step 2, and there are no letters, no redelivery and no ids to remember for thirty days.

	  The server dies after       in the saves                  what comes of it, in whatever order they return, or only one
	  1  the frame                nothing                       as before
	  2a the first save           her row, no verdict           no: hers is given back; the other one never knew
	  2b the second save          two rows, no verdict          no: each gets back what she gave
	  3  the verdict              two rows, yes                 yes: each takes what she gets, when she comes
	  4a one side closed          one row, yes                  yes: the other one takes hers when she comes
	  4b both closed              no row                        done; the verdict stays as litter of 150 characters
	Who never comes back keeps her half in her save. A verdict the store does not answer for is asked for again each minute.
	"No" may be forgotten after a day, for no verdict means no; "yes" stays until both sides have closed.

	  ctx.Handover                                       (Context; kinds belong to the system that names them)
	  :Kind(name, { leave, take, back, version? })       none of the three may yield
	      leave(player, ref) -> what | nil, why          takes it out of her section and returns it as data
	      take(player, what, from) -> any | false        puts it in; what it returns goes to who asked. false = not now (no room, a
	                                                     family that is gone): it waits in the save and is asked again
	      back(player, what) -> true | false             puts it back where it came from
	      Ask first, then write: one that throws half way is laid aside in the save, never tried twice, until `version` is higher.
	  :Give(name, from, ref, to) -> got | nil, why
	  :Swap(name, a, refA, b, refB) -> gotB, gotA | nil, nil, why       Both yield for three writes. Nothing moved when nil, but for
	      why = "later": the store fell silent at the verdict, it is settled within minutes.   got = true: it waits for her.
	      Else why is "away", "busy" (MOST rows are open), "store", or what `leave` said.
]]

local Trace = require(game:GetService("ReplicatedStorage").Packages.Trace)

local Storable = require(script.Parent.Storable)

local Handover = {}
Handover.__index = Handover

Handover.MOST = 20 -- open rows of one player
Handover.Seconds = 60 -- between two looks at open rows
Handover.Forget = 86400 -- a "no" is kept so long: no server is still busy with a handover of yesterday
Handover.KeyPrefix = "hand_"

local function copy(value: any): any
	if type(value) ~= "table" then
		return value
	end
	local out = {}
	for key, inner in value do
		out[key] = copy(inner)
	end
	return out
end

function Handover.new(kernel)
	return setmetatable({
		_kernel = kernel,
		_kinds = {}, -- ["Friends.friend"] = { leave, take, back, version }
		_busy = {}, -- [id] = true while _pass is between its steps
		_count = 0,
	}, Handover)
end

function Handover:Start()
	self._kernel.Scheduler:Every(Handover.Seconds, function()
		for _, player in self._kernel:ReadyPlayers() do
			self._kernel.Adapters.Spawn(function()
				self:Settle(player)
			end)
		end
	end, "Kernel.Handover")
end

-- Returns how to undo it.
function Handover:Kind(name: string, fns: any): () -> ()
	assert(fns.leave and fns.take and fns.back, "Handover:Kind needs leave, take and back: " .. name)
	assert(not self._kinds[name], "Handover:Kind: twice " .. name)
	self._kinds[name] = fns
	return function()
		self._kinds[name] = nil
	end
end

-- The rows of a player who is here; nil when she is not, or when there are none.
function Handover:_rows(player: any): any
	local data = if self._kernel:IsReady(player) then self._kernel.Data:Get(player) else nil
	return data and data._hand
end

function Handover:_open(player: any): number
	local count = 0
	for _ in self:_rows(player) or {} do
		count += 1
	end
	return count
end

function Handover:_put(player: any, id: string, row: any)
	local data = self._kernel.Data:Get(player)
	data._hand = data._hand or {}
	data._hand[id] = row
end

-- ─── The verdict ─────────────────────────────────────────────────────────────────────

local function box(id: string): string
	return Handover.KeyPrefix .. string.match(id, "^(%-?%d+)_")
end

-- Writes `yes` unless there is a verdict already. Returns the one that holds, nil when the store does not say.
function Handover:_decide(id: string, yes: boolean, users: { number }?): boolean?
	local now, said = self._kernel.Clock.Now(), nil :: boolean?
	local ok = self._kernel.Adapters.DataStore:Update(box(id), function(old)
		local all = old or {}
		if all[id] then
			said = all[id].yes
			return nil
		end
		for other, one in all do
			if not one.yes and now - one.at > Handover.Forget then
				all[other] = nil
			end
		end
		local open = {}
		for _, user in users or {} do
			open["u" .. user] = true
		end
		said = yes
		all[id] = { yes = yes, at = now, open = open }
		return all
	end)
	return if ok then said else nil
end

-- These have saved that they are through with a "yes". The last one takes the verdict along.
function Handover:_done(id: string, users: { number })
	self._kernel.Adapters.DataStore:Update(box(id), function(old)
		local one = old and old[id]
		if not one or not one.yes then
			return nil
		end
		for _, user in users do
			one.open["u" .. user] = nil
		end
		if next(one.open) == nil then
			old[id] = nil
		end
		return old
	end)
end

-- ─── Closing a row ───────────────────────────────────────────────────────────────────

-- The verdict of this row is known: takes or gives back, in this one frame. nil: it has to wait.
function Handover:_close(player: any, id: string, row: any): any
	local got: any = true
	local what = if row.yes then row.gets else row.gave
	if what ~= nil then
		local fns = self._kinds[row.kind]
		local version = fns and fns.version or 1
		if not fns or row.stuck and row.stuck >= version then
			return nil
		end
		row.stuck = version
		local ok, result = xpcall(if row.yes then fns.take else fns.back, Trace, player, copy(what), row.with)
		if not ok then
			warn(
				string.format(
					"[Handover] %s of %d is laid aside, row %s: %s",
					row.kind,
					player.UserId,
					id,
					tostring(result)
				)
			)
			return nil
		end
		row.stuck = nil
		if not result then
			return nil
		end
		got = result
	end
	local data = self._kernel.Data:Get(player)
	data._hand[id] = nil
	if next(data._hand) == nil then
		data._hand = nil
	end
	return got
end

-- Closes every row of hers that can be closed. Yields.
function Handover:Settle(player: any)
	local rows = self:_rows(player)
	if not rows then
		return
	end
	local closed, accepted = false, {}
	for id, row in table.clone(rows) do
		if self._busy[id] then
			continue
		end
		if row.yes == nil then
			local said = self:_decide(id, false)
			if self._kernel.Data:Get(player) == nil or not self._kernel:IsReady(player) then
				return -- she left meanwhile
			elseif rows[id] ~= row or said == nil then
				continue
			end
			row.yes = said
		end
		if rows[id] == row and self:_close(player, id, row) then
			closed = true
			if row.yes then
				table.insert(accepted, id)
			end
		end
	end
	if closed and self._kernel:SaveNow(player) then
		for _, id in accepted do
			self:_done(id, { player.UserId })
		end
	end
end

-- ─── Passing ─────────────────────────────────────────────────────────────────────────

-- got of b, got of a; or nil, nil, why. A ref that is nil: that side gives nothing.
function Handover:Pass(kind: string, a: any, refA: any, b: any, refB: any): (any, any, string?)
	local kernel = self._kernel
	local fns = self._kinds[kind]
	assert(fns, "Handover: no such kind: " .. kind)
	if a == b or not kernel:IsReady(a) or not kernel:IsReady(b) then
		return nil, nil, "away"
	elseif not kernel.Data:Get(a) or not kernel.Data:Get(b) then
		return nil, nil, "away" -- another server has her
	elseif self:_open(a) >= Handover.MOST or self:_open(b) >= Handover.MOST then
		return nil, nil, "busy"
	end

	self._count += 1
	-- The JobId in it: an id must never come again, also when the save that would have remembered a counter was lost.
	local id = string.format("%d_%s_%d", a.UserId, kernel.Adapters.JobId, self._count)
	local now = kernel.Clock.Now()
	local sides = {
		{ player = a, ref = refA, row = { kind = kind, at = now, with = b.UserId } :: any },
		{ player = b, ref = refB, row = { kind = kind, at = now, with = a.UserId } :: any },
	}
	local why: string? = nil
	for _, side in sides do
		if side.ref ~= nil and not why then
			local ok, what, no = xpcall(fns.leave, Trace, side.player, side.ref)
			if not ok then
				warn(string.format("[Handover] %s: leave failed: %s", kind, tostring(what)))
				why = "away"
			elseif what == nil then
				why = no or "away"
			else
				side.row.gave = what
				local bad = Storable.refuses(what)
				if bad then
					warn(string.format("[Handover] %s cannot be stored: %s", kind, bad))
					why = "away"
				end
			end
		end
	end
	sides[1].row.gets, sides[2].row.gets = copy(sides[2].row.gave), copy(sides[1].row.gave)
	for _, side in sides do
		self:_put(side.player, id, side.row)
	end

	local yes: boolean? = false
	if not why then
		self._busy[id] = true
		if kernel:SaveNow(a) and kernel:SaveNow(b) then
			yes = self:_decide(id, true, { a.UserId, b.UserId })
		end
		self._busy[id] = nil
		why = if yes == nil then "later" elseif yes then nil else "store"
	end
	if yes == nil then
		return nil, nil, why
	end

	-- Whoever is here closes now; the others when they come. She may have left and come back: it is her newest copy that counts.
	local got, here = {}, {}
	for n, side in sides do
		local player = kernel:PlayerByUserId(side.player.UserId)
		local rows = player and self:_rows(player)
		local row = rows and rows[id]
		if row then
			row.yes = yes
			got[n] = self:_close(player, id, row)
			table.insert(here, { player = player, closed = got[n] ~= nil })
		end
	end
	kernel.Adapters.Spawn(function()
		local users = {}
		for _, one in here do
			if kernel:SaveNow(one.player) and one.closed then
				table.insert(users, one.player.UserId)
			end
		end
		if yes and #users > 0 then
			self:_done(id, users)
		end
	end)
	if not yes then
		return nil, nil, why
	end
	return got[2] or true, got[1] or true, nil
end

return Handover
