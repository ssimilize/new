--[[
	Swaps: two friends sit down on a blanket and swap monsters, or one gives one away. Both see the real body, both think for five
	seconds, both shake hands; whoever changes something begins again. Within a day both can swap back.

		local swaps = Swaps.new(ctx, { Friends, Mount })
		swaps:Offer(player, user)     I ask, or I say yes to who has asked me
		swaps:Put(player, id | "none")          swaps:Shake(player)          swaps:Leave(player)          swaps:Return(player, n)
		swaps:Step(now)               ends what has come apart           swaps:Gone(player)
		swaps:Of(player) -> deal | nil

	Save (profile.Folk.swaps, newest first, HISTORY rows)
	    { at, user, name, gave = false | { id, line, stuff }, got = false | { id, line, stuff }, back = false }
	    ids are those of today: gave.id in the ranch of the other, got.id in mine
	Session (session.Folk.swap)     false | { user, name, mine = false | body, theirs = false | body, ready, theirReady, opens, x, z, turn, first }
	Session (session.Folk.asked)    false | { user, name, till }          somebody would like to swap with me

	Nothing a player sends is ever shown to the other one or believed: an id is looked up in her own ranch, by the server, when it
	is laid down and once more when both have shaken hands.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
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
		_asks = {}, -- [player who asked] = { to, till }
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
		ctx:Session(player).swap = {
			user = friend.UserId,
			name = friend.DisplayName or friend.Name or "",
			mine = deal.bodies[player],
			theirs = deal.bodies[friend],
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

function Swaps:_asked(player: Any, what: any)
	if self._ctx:Session(player).asked ~= what then
		self._ctx:Session(player).asked = what
		self._ctx:DirtySession(player, "asked")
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
	self._asks[a], self._asks[b] = nil, nil
	self:_asked(a, false)
	self:_asked(b, false)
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

function Swaps:_friend(player: Any, user: number): Any
	local ctx = self._ctx
	local friend = ctx:PlayerByUserId(user)
	if not friend or friend == player or not ctx:IsReady(friend) or not self:_near(player, friend) then
		ctx:Fail("Nobody is there.")
	elseif self._deals[friend] or self._deals[player] then
		ctx:Fail("Not just now.")
	end
	return friend
end

function Swaps:Offer(player: Any, user: number): any
	local ctx = self._ctx
	local friend = self:_friend(player, user)
	local asks = self._asks[friend]
	if asks and asks.to == player and asks.till > ctx:Exact() then
		self:_show(self:_begin(friend, player))
		return { swap = true }
	end
	local till = ctx:Exact() + Config.ASK
	self._asks[player] = { to = friend, till = till }
	self:_asked(friend, {
		user = player.UserId,
		name = player.DisplayName or player.Name or "",
		till = till,
	})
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
	if not (mine and theirs) and not deal.back then
		local giver, body = if mine then player else friend, mine or theirs
		if not self:_twice(giver, body) then
			ctx:Fail("Give away only what is there twice.")
		elseif self:_gifts(giver) >= Config.GIFTS then
			ctx:Fail("Enough presents for today.")
		end
	end
	deal.ready[player] = true
	if not deal.ready[friend] then
		self:_show(deal)
		return { done = false }
	end
	return self:_carry(deal)
end

function Swaps:_gifts(player: Any): number
	local n, today = 0, self._ctx:Now() // 86400
	for _, row in self._ctx:Section(player).swaps do
		if row.gave and not row.got and row.at // 86400 == today then
			n += 1
		end
	end
	return n
end

function Swaps:_note(player: Any, friend: Any, gave: any, got: any)
	local list = self._ctx:Section(player).swaps
	table.insert(list, 1, {
		at = self._ctx:Now(),
		user = friend.UserId,
		name = friend.DisplayName or friend.Name or "",
		gave = gave,
		got = got,
		back = false,
	})
	while #list > Config.HISTORY do
		table.remove(list)
	end
	self._ctx:Dirty(player, "swaps")
end

-- Both hands are shaken. Everything or nothing, in this one frame.
function Swaps:_carry(deal: Any): any
	local ctx, Friends = self._ctx, self._Friends
	local a, b = deal.a, deal.b
	local one, two = deal.bodies[a], deal.bodies[b]
	if not self:_same(a, one) or not self:_same(b, two) then
		deal.bodies[a], deal.bodies[b] = one and self:_body(a, one.id), two and self:_body(b, two.id)
		self:_changed(deal)
		ctx:Fail("Look at it first.")
	end
	local first, second, why
	if one then
		first, why = Friends:Move(a, one.id, b)
	end
	if two and (first or not one) then
		second, why = Friends:Move(b, two.id, a)
		if not second and first then
			-- The other way did not work: the first one goes home again, as if nothing had been.
			local home = Friends:Move(b, first, a)
			assert(home, "Swaps: a monster found no way back")
			deal.bodies[a] = self:_body(a, home)
			first = nil
		end
	end
	if (one and not first) or (two and not second) then
		self:_changed(deal)
		ctx:Fail(WHY[why or "away"] or WHY.away)
	end
	local function row(body: any, id: string?): any
		return if body then { id = id, line = body.line, stuff = body.stuff } else false
	end
	if deal.back then
		for _, player in { a, b } do
			for _, was in ctx:Section(player).swaps do
				if was.at == deal.back and was.user == other(deal, player).UserId then
					was.back = true
				end
			end
		end
	end
	self:_note(a, b, row(one, first), row(two, second))
	self:_note(b, a, row(two, second), row(one, first))
	for _, player in { a, b } do
		if deal.back then
			ctx:Section(player).swaps[1].back = true -- once back is enough
		end
		local got = if player == a then row(two, second) else row(one, first)
		ctx.Net:Fire(player, "Swapped", { user = other(deal, player).UserId, got = got })
		ctx.Bus:Publish("Swapped", player, { user = other(deal, player).UserId, got = got })
		ctx:RequestSave(player)
	end
	self:_end(deal)
	return { done = true }
end

-- I would like mine back. The other one has to be here and to shake hands like before.
function Swaps:Return(player: Any, n: number): any
	local ctx = self._ctx
	local row = ctx:Section(player).swaps[n]
	if not row or row.back or ctx:Now() - row.at > Config.BACK then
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
	deal = deal or self:_begin(player, friend)
	deal.bodies[player], deal.bodies[friend] = mine or false, theirs or false
	deal.back = row.at
	self:_changed(deal)
	return {}
end

function Swaps:Leave(player: Any): any
	local deal = self._deals[player]
	self._asks[player] = nil
	self:_asked(player, false)
	if deal then
		self:_end(deal)
	end
	return {}
end

function Swaps:Gone(player: Any)
	local deal = self._deals[player]
	if deal then
		self:_end(deal)
	end
	self._asks[player] = nil
	for asker, row in self._asks do
		if row.to == player then
			self._asks[asker] = nil
		end
	end
end

function Swaps:Step(now: number)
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
	for asker, row in self._asks do
		if row.till < now then
			self._asks[asker] = nil
			local asked = self._ctx:Session(row.to)
			if asked and asked.asked and asked.asked.user == asker.UserId then
				self:_asked(row.to, false)
			end
		end
	end
end

return Swaps
