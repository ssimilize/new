--!strict
--[[
	Tricks: the twelve powers and the nine traits of the ring, one row each (design/wild/RING.md). Rules.step goes through a
	beat in a fixed order and asks each row for the one thing it does; a new power is a new row.

	A power (id of content/Powers), used once a fight in one beat. me, it = sides, before the next beat begins:
	  aimed      it is aimed at the other one: foil lets these bounce off
	  ready      fn(me, monster) -> boolean        more than being charged
	  stood      only for one that stood there in the last beat: whoever has just come in has no body to do it with
	  bodies     fn(me, size) -> boolean           which of its bodies go with it
	  sees       "kitten": it hears whether the other is a kitten before it chooses. "body": it lands late and sees all
	  clash      fn(won, mine, its, me, other, beats) -> won     won = 1, 0, -1 for the one who uses it; other = the other's power;
	                                              beats(a, b) = who wins in this ring, which a law may have turned round
	  turn       1 to 3: which clash goes first; alone = not when both use it
	  heavy      a clash it wins counts one star more; what is left over falls on the next one that comes in
	  shield     a lost clash costs nothing
	  heals      a star falls off
	  trap       the body stays in the ring as an echo until somebody steps into it with the same body or one that it beats
	  pulls      fn(mine, its) -> boolean          the other one is pulled in: next beat a kitten stands there, another one
	                                              of its team if the answer names one (pull = index)
	  after      fn(me, it, mine, its, monster)    whoever won; monster = the other one in the ring

	Tricks.both(first, second) -> two of them as one; `parts` holds their clashes

	A trait (id of content/Stuffs), always on:
	  free       its hops are not counted                      lastBeat   fights on for one beat with all its stars
	  bounces    a power aimed at it does nothing              rests      one star falls off when it hops out, the first time
	  close      share by which its tap beside the beat counts less, always
	  again      the same, once, when it is one star from resting and would have lost the tap
	  hurt       fn(me, monster)                  a star hit it, the first time
	  won        fn(me, it, mine, its)             it won a clash, the first time
]]

export type Trick = {
	aimed: boolean?,
	ready: ((any, any) -> boolean)?,
	stood: boolean?,
	bodies: ((any, number) -> boolean)?,
	sees: string?,
	clash: ((number, number, number, any, Trick, (number, number) -> number) -> number)?,
	turn: number?,
	alone: boolean?,
	heavy: boolean?,
	shield: boolean?,
	heals: boolean?,
	trap: boolean?,
	pulls: ((number, number) -> boolean)?,
	after: ((any, any, number, number, any) -> ())?,
}
export type Trait = {
	free: boolean?,
	lastBeat: boolean?,
	bounces: boolean?,
	rests: boolean?,
	close: number?,
	again: number?,
	hurt: ((any, any) -> ())?,
	won: ((any, any, number, number) -> ())?,
}

local Powers: { [string]: Trick } = {
	-- It stands frozen in the body it has, for the next beat.
	bolt = {
		aimed = true,
		after = function(_, it, _, its, monster)
			if monster.stars < it.need then
				it.mask, it.stuck = bit32.lshift(1, its), 1
			end
		end,
	},
	-- Up it goes, and comes down small: a kitten or a horse in the next two beats.
	updraft = {
		aimed = true,
		after = function(_, it)
			it.small = 2
		end,
	},
	-- The body it had is still standing there too: a clash that this one would win is one step better.
	copy = {
		stood = true,
		ready = function(me)
			return me.last >= 0
		end,
		turn = 2,
		alone = true,
		clash = function(won, _, its, me, other, beats)
			local flat = other.turn == 1 and its > me.last -- a slam flattens both
			return if beats(me.last, its) > 0 and not flat then math.min(1, won + 1) else won
		end,
	},
	comet = { heavy = true },
	bubble = { shield = true },
	-- It hangs in the air until the other one stands there, and lands one step larger or smaller than it was.
	float = {
		stood = true,
		sees = "body",
		bodies = function(me, size)
			return math.abs(size - me.last) == 1
		end,
		turn = 3,
		alone = true,
		clash = function(won)
			return if won == 0 then 1 else won
		end,
	},
	-- The loose lights around it are gone: it cannot grow in the next beat.
	blackhole = {
		aimed = true,
		after = function(_, it, _, its)
			it.mask = bit32.band(it.mask, bit32.lshift(2, its) - 1)
		end,
	},
	-- Down with it: this time the bigger one wins, whatever tickles.
	slam = {
		aimed = true,
		turn = 1,
		clash = function(won, mine, its)
			return if mine > its then 1 else won
		end,
	},
	-- Whoever is not smaller holds the rope: a kitten stands there in the next beat, this one or another of its team.
	lasso = {
		aimed = true,
		pulls = function(mine, its)
			return mine >= its
		end,
	},
	cloud = { aimed = true, sees = "kitten" },
	bloom = {
		ready = function(_, monster)
			return monster.stars > 0
		end,
		bodies = function(_, size)
			return size <= 1 -- small enough to sit in the flower
		end,
		heals = true,
	},
	echo = { aimed = true, trap = true },
}

local Traits: { [string]: Trait } = {
	ink = { lastBeat = true },
	-- It bounces: after its first star it may stay as it is.
	jelly = {
		hurt = function(me)
			me.stuck = 2
		end,
	},
	clay = { close = 0.2 },
	-- It sticks to the one it has hit: that one cannot hop out in the next beat, and only become bigger.
	plush = {
		won = function(_, it, _, its)
			it.mask = bit32.band(it.mask, 15 - (bit32.lshift(1, its) - 1))
			it.stuck = 1
		end,
	},
	foil = { bounces = true },
	-- The other one slips and shows early whether it becomes a kitten.
	paint = {
		won = function(me)
			me.see = true
		end,
	},
	film = { again = 0.5 },
	-- Suddenly it is there: its hops are not counted.
	fluff = { free = true },
	moon = { rests = true },
}

-- Two of one team at once (Laws, duet). Whoever sounds along from the bench cannot look first: the cloud shows the next beat instead,
-- and the one that hangs in the air wins the tie.
local ALONG: { [string]: Trick } = {
	cloud = {
		aimed = true,
		after = function(me)
			me.see = true
		end,
	},
	float = { turn = 3, clash = Powers.float.clash },
}

local function both(first: string, second: string): any
	local a, b: Trick = Powers[first], ALONG[second] or Powers[second]
	return {
		parts = { a, b },
		aimed = a.aimed or b.aimed,
		turn = if a.turn == 1 or b.turn == 1 then 1 else nil, -- the copy asks for a slam
		heavy = a.heavy or b.heavy,
		shield = a.shield or b.shield,
		heals = a.heals or b.heals,
		trap = a.trap or b.trap,
		pulls = a.pulls or b.pulls,
		after = if a.after and b.after
			then function(...)
				(a.after :: any)(...);
				(b.after :: any)(...)
			end
			else a.after or b.after,
	}
end

return { Powers = Powers, Traits = Traits, both = both }
