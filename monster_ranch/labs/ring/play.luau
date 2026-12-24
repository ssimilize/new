--[[
	Plays the ring thousands of times without a picture:  lune run labs/ring/play
	The wild one picks at random among what it may be. My players: how often they read the new body in time.
]]
local Rules = require("./systems/ring_lab/src/shared/Rules")
local N = 20000

local seed = 12345
local function dice(n: number): number
	seed = (seed * 48271) % 2147483647
	return seed % n + 1
end
local function chance(p: number): boolean
	return dice(1000000) / 1000000 <= p
end

-- The best answer: a win, else a tie, else anything.
local function best(state, wild: number): number
	local tie, any
	for _, size in Rules.choices(state, "me") do
		local won = Rules.winner(size, wild)
		if won == 1 then
			return size
		elseif won == 0 then
			tie = size
		end
		any = any or size
	end
	return tie or any
end

local function one(p: number, mine: number, wild: number, stay: any)
	local state = Rules.new({ mine = mine, wild = wild, stay = stay })
	local out = { rounds = 0, shows = 0, known = 0, none = 0, ties = 0, same = 0, big = 0 }
	local last
	while not state.over do
		local list = Rules.choices(state, "it")
		local old = state.it.size
		local now = list[dice(#list)]
		if #list == 1 then
			out.known += 1
		end
		local answer
		if p < 0 then
			local all = Rules.choices(state, "me")
			answer = all[dice(#all)]
		elseif chance(p) then
			answer = best(state, now)
		else
			answer = best(state, old) -- answers the body it saw before
		end
		local won = Rules.winner(best(state, now), now)
		if won ~= 1 then
			out.none += 1
		end
		if last == answer .. "" .. now then
			out.same += 1
		end
		last = answer .. "" .. now
		local r = Rules.play(state, now, answer, dice(1000) / 3333, dice(1000) / 3333)
		out.rounds += 1
		if r.tie then
			out.ties += 1
		end
		if r.a == 4 or r.b == 4 then
			out.big += 1
		end
		if r.shrank or r.over then
			out.shows += 1
		end
	end
	return state.over == "me", out
end

local function table_(title: string, mine: number, wild: number, stay: any)
	print(title)
	print("  reads it  wins  clashes  seconds  one choice only  no winning answer  ties  hill in the ring")
	for _, p in { -1, 0, 0.25, 0.5, 0.7, 0.85, 1 } do
		local wins, sum = 0, { rounds = 0, shows = 0, known = 0, none = 0, ties = 0, same = 0, big = 0 }
		for _ = 1, N do
			local won, out = one(p, mine, wild, stay)
			wins += if won then 1 else 0
			for key, value in out do
				sum[key] += value
			end
		end
		local r = sum.rounds
		print(
			string.format(
				"  %7s  %3d %%  %6.1f  %6.1f  %13d %%  %15d %%  %2d %%  %14d %%",
				if p < 0 then "random" else string.format("%d %%", p * 100),
				wins / N * 100,
				r / N,
				(r + sum.shows) / N * Rules.TIME.round,
				sum.known / r * 100,
				sum.none / r * 100,
				sum.ties / r * 100,
				sum.big / r * 100
			)
		)
	end
end

for _, way in
	{
		{ "as designed: both must change", {} },
		{ "MINE MAY STAY", { me = true } },
		{ "MINE MAY STAY, the wild one only when it has one other body", { me = true, it = "alone" } },
		{ "both may stay", { me = true, it = true } },
	}
do
	print("\n=== " .. way[1])
	table_("4 lights against 3 (the brief)", 4, 3, way[2])
	table_("8 against 8 (hills)", 8, 8, way[2])
end
