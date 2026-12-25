--!strict
--[[
	Rules: a fight as a pure machine. No clock, no dice, no Roblox. The server plays it, the client looks ahead with it, bots
	and specs play it ten thousand times. What each power and trait does: Tricks.luau. Sizes are 0 kitten to 3 hill.

		local us = Rules.side({ { id = "m1", power = "bolt", stuff = "ink" } }, { most = 1 })
		local foe = Rules.side({ { id = "it", stuff = "plush" } }, { most = 2, need = 2, shrinks = true })
		local fight = Rules.fight({ u1 = us }, foe)
		Rules.bodies(us, us.act) -> { size }           what it may become now
		Rules.why(us, us.act, size) -> nil | why       nil = yes; "lights" "same" "trick"
		Rules.ready(us, index) -> boolean, { size }    its power may be used in this beat, and with which bodies. Whoever hops
		                                               in or comes next may use his at once
		Rules.stay(us, index, was) -> size             nobody has said anything: it stays as it is, if it may
		Rules.step(fight, { u1 = { body = 0, off = 0.02 }, foe = { body = 2, off = 0.1 } }) -> result
	    an answer: { body, off, use = boolean?, monster = index?, pull = index?, even = boolean? }
	    off = how far beside the moment of the shove, 0 to 1, decides ties; pull = whom of the other team a lasso brings in;
	    even = a tie costs nobody a star
		Rules.nose(fight, answers) -> { id }           who of `sides` stands nose to nose with the foe, so that the shove decides.
		                                               Changes nothing
		Rules.pops(fight, id, mine, foe) -> boolean    these two answers now: does the wild one become smaller by mine? Changes nothing

	A side: team, act = index of the one in the ring (0 = nobody yet: the next answer names one, with any body), last = its
	body (-1 = none yet), most = the largest size its lights allow, need = stars until one rests. shrinks = a wild one: it does
	not rest but becomes one body smaller, and its lights fly to the others; stars left over count for the next body. Shrunk to a
	kitten one star is enough, however many it was before. single = the first one of the team that rests ends it (against a wild one that is no hill).
	Everybody of `sides` meets the foe alone: two right answers are two stars. A duel is one side against the other's as foe.
	In the wild a power is ready after two beats (load), and a hit made with it counts one star more on whoever shrinks.

	A result: { beat, foe = body, sides = { [id] = { body, won = 1 | -1, tie, stars = mine now, gain, power?, spared? } },
	            lost = stars the foe got, power? = the foe's, shaken = how many bodies smaller, rests = { [id] = index }, over = nil | "us" | "foe" | "both" }
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)
local Laws = require(script.Parent.Laws)
local Tricks = require(script.Parent.Tricks)

local band, lshift = bit32.band, bit32.lshift
local min, max = math.min, math.max
local ALL = 15 -- a set of sizes: bit 0 kitten to bit 3 hill

export type Monster = {
	id: string,
	line: string?,
	power: string?,
	stuff: string?,

	stars: number,
	charge: number, -- beats in the ring, up to CHARGE
	uses: number, -- how often it may still use its power
	spent: boolean, -- its trait has had its one time
	lights: number, -- what it still has where they are used up
}
export type Side = {
	team: { Monster },
	act: number,
	last: number,
	most: number,
	need: number,
	shrinks: boolean,
	single: boolean,
	hops: number, -- swaps so far
	-- What the last beat left behind for this one:
	mask: number, -- the bodies it may have
	small: number, -- not bigger than a horse
	see: boolean, -- it hears whether the other one becomes a kitten
	stuck: number, -- 1 = no swap, 2 = it may stay as it is
	trap: number, -- the body of its echo, -1 = none
	spill: boolean, -- a comet had a star left over: it falls on the next one that comes in
	kept: boolean, -- its last star never falls: the very first fight
	load: number, -- beats until a power of this team is ready
	-- Under a law (Laws.luau):
	full: number, -- ... and how many it would be without
	iced: boolean, -- it was hit and has to stay what it is
	glass: boolean, -- its echo is the one of the prism: only what it beats
	plain: number?, -- its largest body without the light of the law
	open: number, -- the bodies there are, as bits
	alone: boolean, -- nobody of the bench ever comes in
	burns: boolean, -- each body costs its lights, beat by beat: `lights` of the monster
	duet: boolean, -- a power needs a second one of the team
}

-- owner = whose fight it is: when hers are all out it is over, whoever of her helpers still stands
export type Fight = {
	sides: { [string]: Side },
	foe: Side,
	beat: number,
	over: string?,
	owner: string?,
	hers: boolean?, -- only the owner's hits count: the very first fight, which stays the same with a friend beside her

	law: Laws.Law?,
}
export type Answer = {
	body: number,
	off: number,
	use: boolean?,
	monster: number?,
	pull: number?,
	even: boolean?,
}

local Rules = {
	STARS = 3, -- of one's own, until it rests
	SHAKE = 2, -- of a wild one, until it shrinks
	OLD = 3, -- of an old hill
	CHARGE = 3, -- beats until a power is ready
	WILD = 2, -- ... of somebody who has met a wild one
	HOPS = 2, -- swaps in a fight that one makes of one's own will
	ALL = ALL,
	clash = Big.clash,
}

function Rules.side(team: { any }, options: any?): Side
	local o = options or {}
	local list: { Monster } = {}
	for index, one in team do
		list[index] = {
			id = one.id or tostring(index),
			line = one.line,
			power = one.power or nil,
			stuff = one.stuff or nil,

			stars = one.stars or 0,
			charge = 0,
			uses = one.uses or 1,
			spent = one.spent == true,
			lights = 0,
		}
	end
	return {
		team = list,
		act = o.act or (if #list == 1 then 1 else 0),
		last = o.last or -1,
		most = o.most or 3,
		need = o.need or Rules.STARS,
		shrinks = o.shrinks == true,
		single = o.single == true,
		hops = 0,
		mask = ALL,
		small = 0,
		see = false,
		stuck = 0,
		trap = -1,
		spill = false,
		kept = o.kept == true,
		load = o.load or Rules.CHARGE,
		full = o.load or Rules.CHARGE,
		iced = false,
		glass = false,
		plain = nil,
		open = ALL,
		alone = false,
		burns = false,
		duet = false,
	}
end

-- Whoever comes into a fight comes under its law.
function Rules.under(side: Side, law: Laws.Law?)
	if not law then
		return
	elseif law.load then
		side.load = min(side.load, law.load)
	end
	side.open = law.bodies or ALL
	if law.alone then
		side.alone, side.single = true, true
	end
	if law.need and not side.shrinks then
		side.need = law.need
	end
	if law.stuff then
		for _, monster in side.team do
			monster.stuff = law.stuff
		end
	end
	side.duet = law.duet == true
	if law.purse then
		side.burns = true
		for _, monster in side.team do
			monster.lights = law.purse
		end
	end
	if law.uses then
		for _, monster in side.team do
			monster.uses = law.uses
		end
	end
end

-- Who beats whom under this law: 1 when a wins, -1 when b wins, 0 at the same size.
function Rules.beats(law: Laws.Law?, a: number, b: number): number
	local wins = law and law.wins
	return if wins then wins[a + 1][b + 1] else Big.clash(a, b)
end

function Rules.fight(sides: { [string]: Side }, foe: Side, law: Laws.Law?): Fight
	for _, side in sides do
		Rules.under(side, law)
	end
	Rules.under(foe, law)
	return { sides = sides, foe = foe, beat = 0, over = nil, law = law }
end

local function trait(monster: Monster): Tricks.Trait
	return Tricks.Traits[monster.stuff or ""] or {}
end

local function power(monster: Monster): Tricks.Trick?
	return Tricks.Powers[monster.power or ""]
end

-- ─── What may be done ───────────────────────────────────────────────────────────────

-- The largest body of this side in this beat: lights alone decide. index: of the team, nil = whoever stands there or comes next.
function Rules.limit(side: Side, index: number?): number
	local most = min(3, side.most)
	if side.burns then
		local monster = side.team[index or Rules.next(side)]
		return min(most, if monster then Big.sizeOf(monster.lights) else 0)
	end
	return most
end

-- Whose power sounds along with that of this one: the next of the team that has one left, wherever it sits. 0 = nobody.
function Rules.partner(side: Side, index: number): number
	for step = 1, #side.team - 1 do
		local n = (index - 1 + step) % #side.team + 1
		if side.team[n].uses > 0 and power(side.team[n]) then
			return n
		end
	end
	return 0
end

function Rules.why(side: Side, index: number, size: number): string?
	if side.act == 0 or index == side.act then
		if size > Rules.limit(side, index) then
			return "lights"
		elseif band(side.open, lshift(1, size)) == 0 then
			return "law"
		elseif side.act == 0 then
			return nil
		elseif band(side.mask, lshift(1, size)) == 0 or side.small > 0 and size > 1 then
			return "trick"
		elseif size == side.last and side.stuck ~= 2 then
			return "same"
		end
		return nil
	end
	return if size == 0 then nil else "hop" -- whoever hops in is a kitten
end

function Rules.bodies(side: Side, index: number): { number }
	local list = {}
	for size = 0, 3 do
		if Rules.why(side, index, size) == nil then
			table.insert(list, size)
		end
	end
	if #list == 0 then
		-- Nothing it may change into: it stays, or it is a kitten.
		local stays = side.last >= 0
			and side.last <= Rules.limit(side, index)
			and band(side.mask, side.open, lshift(1, side.last)) ~= 0
		list[1] = if stays then side.last else 0
	end
	return list
end

-- No tap: it stays what it is (`was`, while it has fought in no body yet), or the next smaller one that a power allows.
function Rules.stay(side: Side, index: number, was: number?): number
	if index ~= side.act then
		return 0
	end
	local body = min(if side.last >= 0 then side.last else was or 0, Rules.limit(side, index))
	while body > 0 and (band(side.mask, side.open, lshift(1, body)) == 0 or side.small > 0 and body > 1) do
		body -= 1
	end
	return if band(side.mask, side.open, lshift(1, body)) ~= 0 then body else Rules.bodies(side, index)[1]
end

-- The bodies its power goes with in this beat; empty = not now. index: of the team, nil = whoever is asked.
function Rules.ready(side: Side, index: number?): (boolean, { number })
	local who = index or Rules.next(side)
	local monster = side.team[who]
	local row = monster and power(monster)
	if not row or monster.uses < 1 or monster.charge < side.load then
		return false, {}
	elseif side.duet and Rules.partner(side, who) == 0 then
		return false, {}
	elseif row.stood and who ~= side.act then
		return false, {}
	elseif row.ready and not row.ready(side, monster) then
		return false, {}
	end
	local fits = row.bodies
	if row.sees == "body" and fits then
		-- It lands late, one step from where it was, whatever it was: the ladder is asked again.
		local list = {}
		for size = 0, Rules.limit(side, who) do
			if
				side.last >= 0
				and fits(side, size)
				and band(side.mask, side.open, lshift(1, size)) ~= 0
				and not (side.small > 0 and size > 1)
			then
				table.insert(list, size)
			end
		end
		return #list > 0, list
	end
	local list = Rules.bodies(side, who)
	if fits then
		for i = #list, 1, -1 do
			if not fits(side, list[i]) then
				table.remove(list, i)
			end
		end
	end
	return #list > 0, list
end

-- May this one of the team come in now?
function Rules.may(side: Side, index: number): boolean
	local monster = side.team[index]
	if not monster then
		return false
	elseif index == side.act then
		return true
	elseif monster.stars >= side.need or side.alone and side.act > 0 then
		return false
	elseif side.act == 0 then
		return true
	end
	return side.stuck ~= 1
		and (side.hops < Rules.HOPS or trait(monster).free == true)
		and side.team[side.act].stars < side.need
end

-- Who comes in when nobody is named: the one in the ring, or the next one with stars to spare.
function Rules.next(side: Side): number
	if side.act > 0 then
		return side.act
	end
	for index, monster in side.team do
		if monster.stars < side.need then
			return index
		end
	end
	return 0
end

-- How many of this side can still play.
function Rules.left(side: Side): number
	local n = 0
	for index, monster in side.team do
		if monster.stars < side.need or index == side.act then
			n += 1
		elseif side.single then
			return 0
		end
	end
	return n
end

-- Is this one behind? What everybody can see: fewer who can still play, then more stars round the head. A wild one never is: its
-- lights have flown away, and none comes back.
function Rules.behind(fight: Fight, id: string): boolean
	local me = if id == "foe" then fight.foe else fight.sides[id]
	local it = fight.foe
	if id == "foe" then
		it = fight.sides[fight.owner or ""] or select(2, next(fight.sides))
	end
	if not me or not it or me.shrinks then
		return false
	end
	local mine, its = Rules.left(me), Rules.left(it)
	if mine ~= its and not it.shrinks then
		return mine < its
	end
	local a, b = me.team[Rules.next(me)], it.team[Rules.next(it)]
	return a ~= nil and b ~= nil and a.stars > b.stars
end

-- ─── One beat ───────────────────────────────────────────────────────────────────────

type Role = {
	side: Side,
	index: number,
	monster: Monster,
	body: number,
	off: number,
	name: string?, -- of the power it uses
	with: string?, -- of the one that sounds along
	pull: number?,
	trick: Tricks.Trick?,
	trait: Tricks.Trait,
	-- for the picture only
	shows: string?, -- its stuff has just done what it does
	slid: boolean?, -- its power has slid off
	sprung: number?, -- its echo has hit: the body of the echo
	soon: boolean?, -- without the law its power would not have been ready
}

local NONE: Tricks.Trick = {}
local NO_LAW: Laws.Law = { id = "" }

-- An echo hits whoever steps into it with the same body or one that it beats; the one of the prism only what it beats.
local function echoes(side: Side, body: number, law: Laws.Law): boolean
	return side.trap >= 0 and Rules.beats(law, side.trap, body) >= (if side.glass then 1 else 0)
end

-- Under a prism the body she has just been stays beside her. An echo that her power has left there goes first.
local function glass(one: Role, gone: boolean)
	local side = one.side
	if side.glass or side.trap < 0 then
		side.trap = if gone then -1 else one.body
		side.glass = not gone
	end
end

-- One power, or the two of a duet; the second one only where it has something to do.
local function parts(trick: any, one: Role): { Tricks.Trick }
	if not trick.parts then
		return { trick }
	end
	local list = {}
	for _, part in trick.parts do
		if not part.ready or part.ready(one.side, one.monster) then
			table.insert(list, part)
		end
	end
	return list
end

local function role(side: Side, answer: Answer): Role
	local index = answer.monster or Rules.next(side)
	local monster = side.team[index]
	local trick, soon, with = nil, false, nil
	if answer.use then
		trick = power(monster)
		soon = monster.charge < side.full

		monster.uses -= 1
		monster.charge = 0
		local other = if side.duet then side.team[Rules.partner(side, index)] else nil
		if other and trick then
			other.uses -= 1
			with = other.power
			trick = Tricks.both(monster.power :: string, other.power :: string)
		end
	end
	return {
		side = side,
		index = index,
		monster = monster,
		body = answer.body,
		off = answer.off,
		name = if trick then monster.power else nil,
		with = with,
		pull = answer.pull,
		trick = trick,
		trait = trait(monster),
		soon = soon,
	}
end

-- Foil: a power that is aimed at it bounces off. What is left of that power, for this pair.
local function reaches(one: Role, other: Role): Tricks.Trick
	local trick = one.trick
	if not trick then
		return NONE
	elseif trick.aimed and other.trait.bounces then
		other.monster.spent = true
		other.shows, one.slid = other.monster.stuff, true
		return NONE
	end
	return trick
end

-- Who was nearer the beat: 1 or -1 for a, seen from a. Clay is nearer than it looks; film has a second try.
local function tap(a: Role, b: Role): number
	local x = a.off * (1 - (a.trait.close or 0))
	local y = b.off * (1 - (b.trait.close or 0))
	local function again(one: Role): number?
		return if one.trait.again
				and not one.monster.spent
				and one.monster.stars == one.side.need - 1
			then one.trait.again
			else nil
	end
	local p, q = again(a), again(b)
	if p and not q and x > y then
		a.monster.spent = true
		a.shows = a.monster.stuff
		x *= p
	elseif q and not p and x <= y then
		b.monster.spent = true
		b.shows = b.monster.stuff
		y *= q
	elseif (x <= y) ~= (a.off <= b.off) then
		local clay = if x <= y then a else b
		clay.shows = clay.monster.stuff
	end
	if math.abs(x - y) < 0.02 and a.monster.stars ~= b.monster.stars then
		return if a.monster.stars > b.monster.stars then 1 else -1 -- both at once: whoever has more stars gets it
	end
	return if x <= y then 1 else -1
end

-- A wild one that still has a smaller body to lose takes them all: what is too much counts for the next body.
local function star(side: Side, monster: Monster, n: number): number
	local was = monster.stars
	monster.stars = was + n
	if not (side.shrinks and side.most > 0) then
		monster.stars = min(if side.kept then side.need - 1 else side.need, monster.stars)
	end
	return monster.stars - was
end

function Rules.step(fight: Fight, answers: { [string]: Answer }): any
	assert(not fight.over, "this fight is over")
	fight.beat += 1
	local law: Laws.Law = fight.law or NO_LAW
	local iced = fight.foe.iced
	local foe = role(fight.foe, answers.foe)
	local ids, us = {}, {} :: { [string]: Role }
	for id, side in fight.sides do
		if answers[id] and Rules.left(side) > 0 then
			table.insert(ids, id)
			us[id] = role(side, answers[id])
		end
	end
	table.sort(ids)

	local result = {
		beat = fight.beat,
		foe = foe.body,
		sides = {} :: { [string]: any },
		lost = 0,
		power = foe.name,
		with = foe.with,
		shaken = 0,
		rests = {} :: { [string]: number },
		foeStars = 0,
		foeIndex = 1,
		over = nil :: string?,
		shows = nil :: string?,
		slid = nil :: boolean?,
		sprung = nil :: number?,
	}

	-- 1. Who meets whom with what, and who wins.
	local function beats(a: number, b: number): number
		return Rules.beats(law, a, b)
	end
	local pairs_ = {}
	for _, id in ids do
		local me = us[id]
		local mine, its = reaches(me, foe), reaches(foe, me)
		local won = Rules.beats(law, me.body, foe.body)
		local of, against = parts(mine, me), parts(its, foe)
		for turn = 1, 3 do
			for _, part in of do
				if part.clash and part.turn == turn and not (part.alone and table.find(against, part)) then
					won = part.clash(won, me.body, foe.body, me.side, its, beats)
				end
			end
			for _, part in against do
				if part.clash and part.turn == turn and not (part.alone and table.find(of, part)) then
					won = -part.clash(-won, foe.body, me.body, foe.side, mine, beats)
				end
			end
		end
		local tie = won == 0
		if tie then
			won = tap(me, foe)
		end
		table.insert(pairs_, {
			id = id,
			me = me,
			mine = mine,
			its = its,
			won = won,
			tie = tie,
			even = tie and answers[id].even,
		})
	end

	-- 2. The next beat begins clean; what this one leaves behind is written into it below.
	local function clean(one: Role)
		local side = one.side
		if side.spill and side.act == 0 then
			side.spill = false
			one.monster.stars = min(side.need - 1, one.monster.stars + 1)
		end
		side.mask, side.see, side.stuck, side.iced = ALL, false, 0, false

		side.small = max(0, side.small - 1)
		if one.trick and one.trick.heals and one.monster.stars > 0 and one.monster.stars < side.need then
			one.monster.stars -= 1
		end
	end
	clean(foe)
	for _, id in ids do
		clean(us[id])
	end

	-- 3. Stars.
	local foeWas = foe.monster.stars
	local ghost = foeWas >= foe.side.need
	local sprung: { [Side]: boolean } = {} -- echoes that have hit
	local pulled: { [Side]: number } = {} -- who holds a rope: 0 = the same one again
	for _, pair in pairs_ do
		local me: Role, mine: Tricks.Trick, its: Tricks.Trick = pair.me, pair.mine, pair.its
		local up, down = if pair.won > 0 then me else foe, if pair.won > 0 then foe else me
		local upTrick, downTrick = if pair.won > 0 then mine else its, if pair.won > 0 then its else mine
		local n = if upTrick.heavy then 2 else 1
		if down.side.shrinks and upTrick ~= NONE then
			n += 1 -- a wild one feels it: a power that wins nothing is no power (NUMBERS.md 19.7)
		end
		if downTrick.shield or pair.even then
			n = 0
		end
		local spared = n == 0
		-- An echo in the ring hits whoever has stepped into it with the same body or one it beats.
		local gain, got = 0, 0
		if echoes(me.side, foe.body, law) and not its.shield then
			gain += star(foe.side, foe.monster, 1)
			sprung[me.side], me.sprung = true, me.side.trap
		end
		if echoes(foe.side, me.body, law) and not mine.shield then
			got += star(me.side, me.monster, 1)
			sprung[foe.side], foe.sprung = true, foe.side.trap
		end
		local both = law.both and pair.tie
		if both then
			n = if downTrick.shield then 0 else max(n, 1)
			if not upTrick.shield then -- the one who was nearer the beat gets one as well
				if up == foe then
					gain += star(foe.side, foe.monster, 1)
				else
					got += star(up.side, up.monster, 1)
				end
			end
		end
		if n > 0 then
			local room = down.side.need - down.monster.stars
			if upTrick.heavy and room > 0 and n > room and not down.side.shrinks then
				down.side.spill = true
			end
			if down == foe then
				if not ghost and (not fight.hers or pair.id == fight.owner) then
					gain += star(foe.side, foe.monster, n)
				end
			elseif down.monster.stars < down.side.need then
				got += star(down.side, down.monster, n)
			end
			if down.trait.hurt and (law.again or not down.monster.spent) then
				down.monster.spent = true
				down.shows = down.monster.stuff
				down.trait.hurt(down.side, down.monster)
			end
			if up.trait.won and (law.again or not up.monster.spent) then
				up.monster.spent = true
				up.shows = up.monster.stuff
				up.trait.won(up.side, down.side, up.body, down.body)
			end
		end
		if law.keeps and n > 0 then
			down.side.mask, down.side.stuck, down.side.iced = lshift(1, down.body), 2, true
		end
		if me.body == foe.body then
			-- The same size: they bounce apart, and everything is open again.
			for _, one in { me, foe } do
				if one.side.stuck == 0 then
					one.side.stuck = 2
				end
			end
		end
		result.sides[pair.id] = {
			body = me.body,
			won = pair.won,
			tie = pair.tie,
			even = pair.even or both or nil,

			spared = spared,
			power = me.name,
			with = me.with,
			gain = gain,
			got = got,
			stars = 0,
			-- The law was good for her: her power came early, a tie or her body of glass has hit, or it stood there in ice.
			law = (
				me.soon
				or gain > 0 and (both or iced or law.hidden or me.sprung and me.side.glass)
				or false
			)
					and true
				or nil,
		}
	end

	for _, pair in pairs_ do
		local me: Role = pair.me
		if pair.mine.after then
			pair.mine.after(me.side, foe.side, me.body, foe.body, foe.monster)
		end
		if pair.its.after then
			pair.its.after(foe.side, me.side, foe.body, me.body, me.monster)
		end
		if pair.mine.pulls and pair.mine.pulls(me.body, foe.body) then
			pulled[foe.side] = me.pull or 0
		end
		if pair.its.pulls and pair.its.pulls(foe.body, me.body) then
			pulled[me.side] = foe.pull or 0
		end
	end
	for _, pair in pairs_ do
		for one, trick in { [pair.me] = pair.mine, [foe] = pair.its } do
			if trick.trap then
				one.side.trap, one.side.glass = one.body, false
			elseif sprung[one.side] then
				one.side.trap = -1
			end
		end
	end
	-- What helpers do never pops a body: they bring it down to its last star, the pop is the owner's (NUMBERS.md 21.15).
	local mine = fight.owner and result.sides[fight.owner]
	if foe.side.shrinks and fight.owner and not (mine and mine.gain > 0) then
		local over = foe.monster.stars - (foe.side.need - 1)
		for i = #ids, 1, -1 do
			local one = result.sides[ids[i]]
			local less = min(max(over, 0), one and one.gain or 0)
			if less > 0 then
				one.gain -= less
				over -= less
				foe.monster.stars -= less
			end
		end
	end
	result.lost = foe.monster.stars - foeWas

	-- 4. Who rests, who shrinks, who is next.
	local function close(one: Role, id: string)
		local side, monster = one.side, one.monster
		local before = side.act
		if before > 0 and before ~= one.index then
			side.hops += if one.trait.free then 0 else 1
			local out = side.team[before]
			if trait(out).rests and not out.spent and out.stars > 0 and out.stars < side.need then
				out.stars -= 1
				out.spent = true
				one.shows = out.stuff
			end
		end
		side.act, side.last = one.index, one.body
		if side.burns then
			monster.lights = max(0, monster.lights - Big.cost(one.body))
		end
		if not one.trick then
			monster.charge = min(side.load, monster.charge + 1)
		end
		if monster.stars < side.need then
			return
		elseif one.trait.lastBeat and not monster.spent and not (side.shrinks and side.most > 0) then
			monster.spent = true
			one.shows = monster.stuff
			return
		elseif side.shrinks and side.most > 0 then
			while side.most > 0 and monster.stars >= side.need do
				side.most -= 1
				monster.stars -= side.need
				result.shaken += 1
			end
			side.last = min(side.last, side.most)
			if side.most == 0 then
				side.need = 1
			end
			monster.stars = min(monster.stars, side.need - 1) -- its last body always gets a beat of its own
			side.mask, side.small, side.stuck = ALL, 0, 0
			pulled[side] = nil
			return
		end
		result.rests[id] = one.index
		side.act, side.last = 0, -1
		side.mask, side.small, side.stuck = ALL, 0, 0
	end
	close(foe, "foe")
	result.foeStars, result.foeIndex = foe.monster.stars, foe.index
	result.shows, result.slid, result.sprung = foe.shows, foe.slid, foe.sprung
	for _, id in ids do
		close(us[id], id)
		local one, told = us[id], result.sides[id]
		told.stars = one.monster.stars
		told.shows, told.slid, told.sprung = one.shows, one.slid, one.sprung
	end
	for side, index in pulled do
		local one = side.team[index] -- being pulled is no swap of one's own: it is not counted
		if one and one.stars < side.need and not side.alone then
			side.act, side.last = index, -1
		end
		if side.act > 0 then
			side.mask, side.stuck = 1, 1
		end
	end

	if law.glass then
		glass(foe, result.shaken > 0 or result.rests.foe ~= nil)
		for _, id in ids do
			glass(us[id], result.rests[id] ~= nil)
		end
	end

	local standing = 0
	for _, side in fight.sides do
		standing += Rules.left(side)
	end
	if Rules.left(fight.foe) == 0 then
		result.over = if standing == 0 then "both" else "us"
	elseif standing == 0 or fight.owner and Rules.left(fight.sides[fight.owner]) == 0 then
		result.over = "foe"
	end
	fight.over = result.over
	return result
end

local function copy(of: any): any
	if type(of) ~= "table" then
		return of
	end
	local new = {}
	for key, value in of do
		new[key] = copy(value)
	end
	return new
end

-- With powers a tie is not only two of the same size: so it is played, on a copy.
function Rules.nose(fight: Fight, answers: { [string]: Answer }): { string }
	local list = {}
	if fight.law and fight.law.both then
		return list -- it counts for both: nothing to ask
	end

	for id, one in Rules.step(copy(fight), copy(answers)).sides do
		if one.tie then
			table.insert(list, id)
		end
	end
	table.sort(list)
	return list
end

-- A tie is no promise: the tap decides it.
function Rules.pops(fight: Fight, id: string, mine: Answer, its: Answer): boolean
	local told = Rules.step(copy(fight), { [id] = copy(mine), foe = copy(its) })
	local one = told.sides[id]
	return told.shaken > 0 and one ~= nil and not one.tie and one.won > 0 and one.gain > 0
end

return Rules
