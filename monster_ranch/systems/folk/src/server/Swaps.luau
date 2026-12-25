--[[
	Swaps: two friends sit down on a blanket and swap monsters, or one gives one away. Both see the real body, both think for five
	seconds, both shake hands; whoever changes something begins again. Within a day both can swap back.

		local swaps = Swaps.new(ctx, { Friends, Mount, asks })
		swaps:Offer(player, user)     I ask, or I say yes to who has asked me
		swaps:Put(player, id | "none")          swaps:Shake(player)          swaps:Leave(player)          swaps:Return(player, n)
		swaps:Step()                  ends what has come apart           swaps:Gone(player)
		swaps:Of(player) -> deal | nil        swaps:Part(user, user)     one of the two has hidden the other

	Save (profile.Folk.swaps, newest first, HISTORY rows)
	    { at, user = false after a day, gave = false | { id, line, stuff }, got = false | { id, line, stuff }, back = false }
	    ids are those of today: gave.id in the ranch of the other, got.id in mine
	    presents = { day, n } | nil: so many has she given away on this day
	Session (session.Folk.swap)     false | { user, mine = false | body, theirs = false | body, ready, theirReady, opens, x, z, turn, first }
	Who has asked whom: Asks

	Nothing a player sends is ever shown to the other one or believed: an id is looked up in her own ranch, by the server, when it
	is laid down and once more when both have shaken hands, and nobody shakes hands while one of the two is in a ring. Names of players are
	neither kept nor sent, and what a child calls a monster is seen by nobody else (PEOPLE.md 4). Hiding ends a swap (:Part).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Calendar = require(ReplicatedStorage.Content.Calendar)
local Config = require(ReplicatedStorage.Systems.Folk.Config).SWAP

type Any = any

local Swaps = {}
Swaps.__index = Swaps

local WHY = {
	mama = "She stays with you. Always.",
	last = "Your last friend stays with you.",
	team = "It is busy just now.",
	full = "The other ranch is full.",
	away = "Not just now.",
}

function Swaps.new(ctx: Any, systems: Any): Any
	return setmetatable({
		_ctx = ctx,
		_Friends = systems.Friends,
		_Mount = systems.Mount,
		_deals = {}, -- [player] = deal, for both
		_asks = systems.asks,
		_carries = {}, -- [user] = true while the store is at work on a swap of hers
	}, Swaps) :: Any
end

function Swaps:Of(player: Any): Any
	return self._deals[player]
end

local function other(deal: Any, player: Any): Any
	return if deal.a == player then deal.b else deal.a
end

-- What a body is, from the save of its owner.
function Swaps:_body(player: Any, id: any): any
	local row = id and self._Friends:Get(player, id)
	if not row then
		return false
	end
	local memories = 0
	for _ in row.memories or {} do
		memories += 1
	end
	return {
		id = id,
		line = row.line,
		stuff = row.stuff,
		coat = row.coat or false,
		name = row.name or "",
		at = row.at or 0,
		memories = memories,
		holds = self._Friends:Holds(player, id),
	}
end

function Swaps:_show(deal: Any)
	local ctx = self._ctx
	for _, player in { deal.a, deal.b } do
		local friend = other(deal, player)
		local hers = deal.bodies[friend]
		if hers then
			hers = table.clone(hers)
			hers.name = ""
		end
		ctx:Session(player).swap = {
			user = friend.UserId,
			mine = deal.bodies[player],
			theirs = hers,
			ready = deal.ready[player] == true,
			theirReady = deal.ready[friend] == true,
			opens = deal.opens,
			x = deal.x,
			z = deal.z,
			turn = deal.turn,
			first = deal.a == player,
		}
		ctx:DirtySession(player, "swap")
	end
end

function Swaps:_near(a: Any, b: Any): boolean
	local at = self._Mount:Where(b)
	return at ~= nil and self._Mount:Near(a, at.x, at.z, Config.NEAR)
end

function Swaps:_begin(a: Any, b: Any): Any
	local one, two = self._Mount:Where(a), self._Mount:Where(b)
	local deal = {
		a = a,
		b = b,
		bodies = { [a] = false, [b] = false },
		ready = {},
		opens = 0,
		-- The blanket lies between them, for both at the same place: a sits on its left.
		x = (one.x + two.x) / 2,
		z = (one.z + two.z) / 2,
		turn = math.atan2(-(two.z - one.z), two.x - one.x),
	}
	self._deals[a], self._deals[b] = deal, deal
	-- She said yes: the next question is welcome.
	self._asks:Said(a, b, true)
	self._asks:Said(b, a, true)
	self._asks:Take(a)
	self._asks:Take(b)
	return deal
end

function Swaps:_end(deal: Any)
	for _, player in { deal.a, deal.b } do
		if self._deals[player] == deal then
			self._deals[player] = nil
			local session = self._ctx:Session(player)
			if session then
				session.swap = false
				self._ctx:DirtySession(player, "swap")
			end
		end
	end
end

-- Something is different: nobody has agreed to this yet, and both look at it for a while.
function Swaps:_changed(deal: Any)
	deal.ready = {}
	deal.opens = self._ctx:Exact() + Config.LOOK
	self:_show(deal)
end

function Swaps:_carried(a: Any, b: Any): boolean
	return self._carries[a.UserId] or self._carries[b.UserId] or false
end

function Swaps:_friend(player: Any, user: number): Any
	local ctx = self._ctx
	local friend = ctx:PlayerByUserId(user)
	if not friend or friend == player or not ctx:IsReady(friend) or not self:_near(player, friend) then
		ctx:Fail("Nobody is there.")
	elseif self._deals[friend] or self._deals[player] or self:_carried(player, friend) then
		ctx:Fail("Not just now.")
	end
	return friend
end

function Swaps:Offer(player: Any, user: number): any
	local ctx = self._ctx
	local friend = self:_friend(player, user)
	local hers = self._asks:Of(player)
	if hers and hers.from == friend and hers.kind == "swap" and hers.till > ctx:Exact() then
		self:_show(self:_begin(friend, player))
		return { swap = true }
	end
	local may, why = self._asks:May(player, friend)
	if not may then
		ctx:Fail(why)
	end
	self._asks:Ask(player, friend, "swap", Config.ASK)
	return { swap = false }
end

function Swaps:_mine(player: Any): Any
	local deal = self._deals[player]
	if not deal then
		self._ctx:Fail("Not just now.")
	end
	return deal
end

function Swaps:Put(player: Any, id: string): any
	local deal = self:_mine(player)
	local body = false
	if id ~= "none" then
		body = self:_body(player, id)
		if not body then
			self._ctx:Fail("That is not your friend yet.")
		elseif self._Friends:Get(player, id).way == "mama" then
			self._ctx:Fail(WHY.mama)
		end
	end
	deal.bodies[player] = body
	deal.back = nil
	self:_changed(deal)
	return {}
end

-- One may only give away what one has twice.
function Swaps:_twice(player: Any, body: Any): boolean
	local n = 0
	for _, id in self._Friends:List(player) do
		local row = self._Friends:Get(player, id)
		if row.line == body.line and row.stuff == body.stuff then
			n += 1
		end
	end
	return n >= 2
end

-- Is it still what both have seen?
function Swaps:_same(player: Any, body: Any): boolean
	if not body then
		return true
	end
	local now = self:_body(player, body.id)
	return now ~= false
		and now.line == body.line
		and now.stuff == body.stuff
		and now.coat == body.coat
		and now.at == body.at
end

-- Somebody in a ring, or on a ride, cannot give and cannot take back.
function Swaps:_free(deal: Any)
	local ctx = self._ctx
	for _, player in { deal.a, deal.b } do
		if self._Mount:Busy(player) then
			ctx:Fail("Not just now.")
		end
	end
end

-- One may only give away what one has twice, and three a day.
function Swaps:_fair(deal: Any)
	local ctx, one, two = self._ctx, deal.bodies[deal.a], deal.bodies[deal.b]
	if one and two or deal.back then
		return
	end
	local giver, body = if one then deal.a else deal.b, one or two
	if not self:_twice(giver, body) then
		ctx:Fail("Only give away doubles.")
	elseif self:_gifts(giver) >= Config.GIFTS then
		ctx:Fail("Enough presents for today.")
	end
end

function Swaps:Shake(player: Any): any
	local ctx = self._ctx
	local deal = self:_mine(player)
	local friend = other(deal, player)
	local mine, theirs = deal.bodies[player], deal.bodies[friend]
	if not mine and not theirs then
		ctx:Fail("The blanket is still empty.")
	elseif ctx:Exact() < deal.opens then
		ctx:Fail("Look at it first.")
	elseif not self:_near(player, friend) then
		ctx:Fail("Nobody is there.")
	end
	if self:_carried(player, friend) then
		ctx:Fail("Not just now.")
	end
	self:_free(deal)
	self:_fair(deal)
	deal.ready[player] = true
	if not deal.ready[friend] then
		self:_show(deal)
		return { done = false }
	end
	return self:_carry(deal)
end

-- Counted by themselves: twenty swaps push the presents of the morning out of the list.
function Swaps:_gifts(player: Any): number
	local row = self._ctx:Section(player).presents
	return if row and row.day == Calendar.day(self._ctx:Now()) then row.n else 0
end

function Swaps:_note(player: Any, friend: Any, gave: any, got: any, back: boolean)
	local list = self._ctx:Section(player).swaps
	if gave and not got and not back then -- a present that goes home is none
		self._ctx:Section(player).presents =
			{ day = Calendar.day(self._ctx:Now()), n = self:_gifts(player) + 1 }
		self._ctx:Dirty(player, "presents")
	end
	table.insert(list, 1, {
		at = self._ctx:Now(),
		user = friend.UserId,
		gave = gave,
		got = got,
		back = false,
	})
	while #list > Config.HISTORY do
		table.remove(list)
	end
	self._ctx:Dirty(player, "swaps")
end

-- Who it was matters as long as both can swap back. After that it is somebody else's name in my save.
function Swaps:Forget(player: Any)
	local now, changed = self._ctx:Now(), false
	for _, row in self._ctx:Section(player).swaps do
		if row.name or row.user and now - row.at > Config.BACK then
			row.name = nil
			row.user = now - row.at <= Config.BACK and row.user or false
			changed = true
		end
	end
	if changed then
		self._ctx:Dirty(player, "swaps")
	end
end

-- Both hands are shaken. Two change places in one step, one alone goes over in one step: neither the store, nor a server that dies, nor
-- somebody who runs away in between can make two of one or none of two (Friends:Swap and :Move, on ctx.Handover). Both take their
-- time: in it nobody of the two can begin something new here, and afterwards either may be gone.
function Swaps:_carry(deal: Any): any
	local ctx, Friends = self._ctx, self._Friends
	local a, b = deal.a, deal.b
	local one, two = deal.bodies[a], deal.bodies[b]
	if not self:_same(a, one) or not self:_same(b, two) then
		deal.bodies[a], deal.bodies[b] = one and self:_body(a, one.id), two and self:_body(b, two.id)
		self:_changed(deal)
		ctx:Fail("Look at it first.")
	end
	local first, second, why -- what the one of a is called at b, and the other way round
	self._carries[a.UserId], self._carries[b.UserId] = true, true
	local ok, err = xpcall(function()
		if one and two then
			first, second, why = Friends:Swap(a, one.id, b, two.id)
		elseif one then
			first, why = Friends:Move(a, one.id, b)
		else
			second, why = Friends:Move(b, two.id, a)
		end
	end, debug.traceback)
	self._carries[a.UserId], self._carries[b.UserId] = nil, nil
	if not ok then
		warn("[Folk] a swap has stumbled: " .. tostring(err))
	end
	if not first and not second then
		if self._deals[a] == deal and self._deals[b] == deal then
			if why == "later" then
				self:_end(deal) -- the store has it and will say within minutes: the blanket is not there for a second try
			else
				self:_changed(deal)
			end
		end
		ctx:Fail(WHY[why or "away"] or WHY.away)
	end
	local function row(body: any, id: any): any
		-- true: it waits in her save, and nobody knows yet what it will be called there
		return if body
			then { id = if id == true then "" else id, line = body.line, stuff = body.stuff }
			else false
	end
	local gave = { [a] = row(one, first), [b] = row(two, second) }
	for _, side in { a, b } do
		local friend = other(deal, side)
		local player = ctx:PlayerByUserId(side.UserId) -- she may have left meanwhile, or come back
		if player and ctx:IsReady(player) then
			if deal.back then
				for _, was in ctx:Section(player).swaps do
					if was.at == deal.back and was.user == friend.UserId then
						was.back = true
					end
				end
			end
			self:_note(player, friend, gave[side], gave[friend], deal.back ~= nil)
			if deal.back then
				ctx:Section(player).swaps[1].back = true -- once back is enough
			end
			ctx.Net:Fire(player, "Swapped", { user = friend.UserId, got = gave[friend] })
			ctx.Bus:Publish("Swapped", player, { user = friend.UserId, got = gave[friend] })
			ctx:RequestSave(player)
		end
	end
	self._asks:Welcome(a, b)
	self:_end(deal)
	return { done = true }
end

-- I would like mine back. The other one has to be here and to shake hands like before.
function Swaps:Return(player: Any, n: number): any
	local ctx = self._ctx
	local row = ctx:Section(player).swaps[n]
	if not row or row.back or not row.user or ctx:Now() - row.at > Config.BACK then
		ctx:Fail("That was too long ago.")
	end
	-- On the blanket with that very friend the two bodies come back at once; from beside it the cloth is spread first.
	local deal = self._deals[player]
	local friend = if deal then (if deal.a == player then deal.b else deal.a) else nil
	if not friend or friend.UserId ~= row.user then
		deal, friend = nil, self:_friend(player, row.user)
	end
	local mine = row.got and self:_body(player, row.got.id)
	local theirs = row.gave and self:_body(friend, row.gave.id)
	if row.got and not mine or row.gave and not theirs then
		ctx:Fail("It is not there any more.")
	end
	if not deal then
		-- The cloth is spread before her unasked: no more often than one may ask.
		local may, no = self._asks:May(player, friend)
		if not may then
			ctx:Fail(no)
		end
		deal = self:_begin(player, friend)
		self._asks:Hush(player, friend)
	end
	deal.bodies[player], deal.bodies[friend] = mine or false, theirs or false
	deal.back = row.at
	self:_changed(deal)
	return {}
end

function Swaps:Leave(player: Any): any
	local deal = self._deals[player]
	self._asks:Take(player)
	self._asks:Wave(player)
	if deal then
		self:_end(deal)
	end
	return {}
end

function Swaps:Part(a: number, b: number)
	for player, deal in table.clone(self._deals) do
		if player.UserId == a and other(deal, player).UserId == b then
			self:_end(deal)
		end
	end
end

function Swaps:Gone(player: Any)
	local deal = self._deals[player]
	if deal then
		self:_end(deal)
	end
end

function Swaps:Step()
	local seen = {}
	for _, deal in self._deals do
		if not seen[deal] then
			seen[deal] = true
			if not self:_near(deal.a, deal.b) then
				deal.apart = (deal.apart or 0) + 1
				if deal.apart >= Config.APART then
					self:_end(deal)
				end
			else
				deal.apart = 0
			end
		end
	end
end

return Swaps
