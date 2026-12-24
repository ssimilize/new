--!strict
--[[
	Rules: the ring of design/wild section 4 as pure arithmetic. No Roblox, no clock, no dice of its own.

		SIZES 1 kitten, 2 horse, 3 house, 4 hill      HOLDS lights in each: 0 1 3 8

		Rules.new({ mine = 4, wild = 3, stars = { me = 3, it = 2 } }) -> fight
		Rules.new({ ..., stay = { me = true, it = "alone" } })      whose monster may keep its body; as designed nobody's may;
		                                                "alone" = only when there is but one other body for it
		Rules.choices(fight, "me" | "it") -> { size }   what it may become now: any it has the lights for, but not what it is
		Rules.winner(a, b) -> 1, 2 or 0                 who wins when a meets b; 0 = same size, the beat decides
		Rules.answers(fight) -> { win, draw, lose }     my choices against what it is right now
		Rules.off(seconds) -> number                    how far a tap at this time of the round lies beside the music
		Rules.play(fight, wild, mine, offMine, offWild) -> result      one round; changes the fight
			result = { winner = "me" | "it", loser, tie, star = stars of the loser now, a = my size, b = its size,
			           shrank = size before?, now = size after?, lights = lights that fly over, over = "me" | "it" | nil }

	What the design leaves open and what is taken here:
	  * Two stars: the loser pops one body smaller than it is, and the most it can still be is one step below the most it
	    could be before. What it can no longer hold flies to the winner. Only the wild one shrinks; mine sits down at three.
	  * One who may only be a kitten stays a kitten: "must change" has nothing to change into.
	  * Who does not answer: his monster picks one by itself (the caller does that, Rules.choices is the list).
]]

export type Side = { size: number, lights: number, stars: number, out: number }
export type Fight = { me: Side, it: Side, round: number, over: string?, stay: any, log: { any } }

local Rules = {}

Rules.HOLDS = { 0, 1, 3, 8 }
Rules.NAMES = { "kitten", "horse", "house", "hill" }

-- The round, in seconds from the moment of the clash. 100 beats a minute: four beats of 0.6.
Rules.TIME = {
	round = 2.4,
	beat = 0.6,
	change = 0.5, -- the wild one takes its new body
	close = 2.2, -- the last moment of an answer; from here both run
	show = 2.4, -- a round without a fight, in which somebody shrinks and the lights fly
}

function Rules.most(lights: number): number
	local most = 1
	for size, holds in Rules.HOLDS do
		if lights >= holds then
			most = size
		end
	end
	return most
end

function Rules.new(options: any?): Fight
	local o = options or {}
	local stars = o.stars or { me = 3, it = 2 }
	local mine, wild = o.mine or 4, o.wild or 3
	return {
		me = { size = o.mySize or math.min(2, Rules.most(mine)), lights = mine, stars = 0, out = stars.me },
		it = { size = o.itsSize or Rules.most(wild), lights = wild, stars = 0, out = stars.it },
		round = 0,
		over = nil,
		stay = o.stay or {},
		log = {},
	}
end

function Rules.choices(fight: Fight, who: string): { number }
	local side: Side = (fight :: any)[who]
	local list = {}
	for size = 1, Rules.most(side.lights) do
		if size ~= side.size or fight.stay[who] == true then
			table.insert(list, size)
		end
	end
	-- Nothing to change into: it stays. "alone": with one single body to change into it may stay as well, else it is a clock.
	if #list == 0 or (#list == 1 and fight.stay[who] == "alone") then
		table.insert(list, side.size)
	end
	return list
end

-- Bigger wins, but a kitten tickles giants (house and hill). A horse is quick enough to catch it.
function Rules.winner(a: number, b: number): number
	if a == b then
		return 0
	elseif a == 1 then
		return if b >= 3 then 1 else 2
	elseif b == 1 then
		return if a >= 3 then 2 else 1
	end
	return if a > b then 1 else 2
end

function Rules.answers(fight: Fight): { win: { number }, draw: { number }, lose: { number } }
	local out = { win = {}, draw = {}, lose = {} }
	for _, size in Rules.choices(fight, "me") do
		local won = Rules.winner(size, fight.it.size)
		table.insert(if won == 1 then out.win elseif won == 0 then out.draw else out.lose, size)
	end
	return out
end

function Rules.off(seconds: number): number
	local beat = Rules.TIME.beat
	return math.abs((seconds + beat / 2) % beat - beat / 2)
end

function Rules.play(fight: Fight, wild: number, mine: number, offMine: number, offWild: number): any
	assert(not fight.over, "this fight is over")
	fight.round += 1
	fight.me.size, fight.it.size = mine, wild
	local won = Rules.winner(mine, wild)
	local tie = won == 0
	if tie then
		won = if offMine <= offWild then 1 else 2
	end
	local winner, loser = if won == 1 then "me" else "it", if won == 1 then "it" else "me"
	local up: Side, down: Side = (fight :: any)[winner], (fight :: any)[loser]
	down.stars += 1
	local result: any =
		{ winner = winner, loser = loser, tie = tie, star = down.stars, a = mine, b = wild, lights = 0 }
	if down.stars >= down.out then
		local most = Rules.most(down.lights)
		if loser == "me" or most == 1 then
			fight.over = winner
			result.over = winner
		else
			local left = Rules.HOLDS[most - 1]
			result.lights = down.lights - left
			down.lights = left
			up.lights += result.lights
			result.shrank = down.size
			down.size = math.max(1, math.min(down.size - 1, most - 1))
			result.now = down.size
			down.stars = 0
		end
	end
	table.insert(fight.log, result)
	return result
end

return Rules
