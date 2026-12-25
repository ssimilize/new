-- A power that wins nothing is no power: the same fights with it and without it, played by somebody who sees what it does.
--		RING_FIGHTS=4000 lune run scripts/test -- ring/tests/powers      many fights, and the table
return function(t)
	local process = require("@lune/process")
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Brains, Tricks =
		t.Shared("Ring", "Rules"), t.Shared("Ring", "Brains"), t.Shared("Ring", "Tricks")
	local Answers = t.Shared("Ring", "Answers")
	local Rng = t.Package("Rng")

	local MANY = tonumber(process.env.RING_FIGHTS)
	local Laws = t.Shared("Ring", "Laws")
	local LAW = Laws.ById.duets
	local FIGHTS = MANY or 300
	local POWERS = {}
	for id in Tricks.Powers do
		table.insert(POWERS, id)
	end
	table.sort(POWERS)

	-- How likely each body of the other one is: a champion plays the solver's mix over what it may become now.
	local function guess(side, mine: number): { [number]: number }
		local index = Rules.next(side)
		local cup = Answers[math.clamp(Rules.limit(side), 2, 3)]
		local row = if side.last == mine
			then cup[-1][-1]
			else (cup[side.last] or cup[-1])[mine] or cup[-1][-1]
		local list, all = {}, 0
		for _, body in Rules.bodies(side, index) do
			list[body] = (row[body + 1] or 0) + 1
			all += list[body]
		end
		for body, weight in list do
			list[body] = weight / all
		end
		return list
	end

	local function worth(me, power: string?, body: number, its: { [number]: number }): number
		local index = Rules.next(me)
		local mate = if power and me.duet then Rules.partner(me, index) else 0
		local trick: any = if mate > 0
			then Tricks.both(power, me.team[mate].power)
			elseif power then Tricks.Powers[power]
			else nil
		local sum = 0
		for other, share in its do
			local won = Rules.clash(body, other)
			for turn = 1, 3 do
				for _, part in if trick then trick.parts or { trick } else {} do
					if
						part.clash
						and part.turn == turn
						and (not part.ready or part.ready(me, me.team[index]))
					then
						won = part.clash(won, body, other, me, {}, Rules.clash)
					end
				end
			end
			sum += share * won
		end
		return sum
	end

	local function best(me, power: string?, bodies: { number }, its, rng): (number, number)
		local body, value = bodies[1], -9
		for _, one in bodies do
			local v = worth(me, power, one, its) + rng:Next() * 0.02
			if v > value then
				body, value = one, v
			end
		end
		return body, value
	end

	-- When it is worth it (RING.md 2, "when it is good"); everything else: as soon as it is ready.
	local WHEN: { [string]: (any, any, number, number, number) -> boolean } = {
		bolt = function(_, _, was)
			return was <= 0
		end,
		bubble = function(me, monster)
			return monster.stars == me.need - 1
		end,
		comet = function(_, _, _, value)
			return value > 0.05
		end,
		float = function(me)
			return me.last == 1 or me.last == 2 -- two ways to land
		end,
		copy = function(_, _, _, value, plain)
			return value > plain + 0.4
		end,
		slam = function(_, _, _, value, plain)
			return value > plain + 0.3
		end,
	}

	-- seen = share of the beats in which she reads the body the wild one shows; nil = hidden, a champion. -> won
	local function fight(
		power: any,
		team: number,
		its: number,
		most: number,
		wild: any?,
		seed: number,
		law: any
	): (boolean, boolean)
		local rng = Rng.new(seed)
		local mine, other = {}, {}
		for n = 1, team do
			mine[n] = { power = if type(power) == "table" then power[n] else power }
		end
		for n = 1, its do
			other[n] = {}
		end
		local me = Rules.side(mine, { most = 3, act = 1, single = wild ~= nil and most < 3 })
		local foe = Rules.side(other, {
			most = most,
			act = 1,
			shrinks = wild ~= nil,
			need = if not wild then 3 elseif most == 3 then Rules.OLD else Rules.SHAKE,
		})
		local bout = Rules.fight({ u = me }, foe, law)
		local was, used, old, hit = 0, false, -1, false
		for beat = 1, 60 do
			local index, there = Rules.next(me), Rules.next(foe)
			local bodies = Rules.bodies(foe, there)
			local habit = if wild then Brains.HABITS[seed % #Brains.HABITS + 1] else "even"
			local body = Brains.pick(habit, {
				bodies = bodies,
				last = foe.last,
				most = Rules.limit(foe),
				beat = beat,
				mine = me.last,
				hit = hit,
				up = foe.last > old,
			}, rng)
			old = foe.last
			local luck, off, shift = rng:Next(), rng:Next(), rng:Next()
			local ready, fits = Rules.ready(me, index)
			local monster = me.team[index]
			local row = if ready then Tricks.Powers[monster.power] else nil
			if
				row
				and row.sees
				and WHEN[monster.power]
				and not WHEN[monster.power](me, monster, was, 0, 0)
			then
				row = nil -- who looks has used it
			end
			-- What she knows: a champion only by its habits, a wild one by looking, if she looks in time.
			local known
			if wild then
				-- Whoever is too slow for a new body still knows one that is frozen, stuck or on a rope.
				local held = foe.small > 0 or foe.mask ~= Rules.ALL
				if luck < wild or row and row.sees then
					known = { [body] = 1 }
				elseif held then
					known = {}
					for _, one in bodies do
						known[one] = 1 / #bodies
					end
				end
			elseif row and row.sees == "body" then
				known = { [body] = 1 }
			else
				known = guess(foe, me.last)
				if (row and row.sees == "kitten") or me.see then
					local small, all = body == 0, 0
					for one, share in known do
						known[one] = if (one == 0) == small then share else nil
						all += known[one] or 0
					end
					for one, share in known do
						known[one] = share / all
					end
				end
			end
			local mineNow = Rules.bodies(me, index)
			local choice, value = nil, 0
			if known then
				choice, value = best(me, nil, mineNow, known, rng)
			else
				choice = mineNow[1 + math.floor(shift * #mineNow)]
			end
			local use = false
			if row then
				local with, more = choice, value
				if known then
					with, more = best(me, monster.power, fits, known, rng)
				elseif not table.find(fits, choice) then
					with = fits[1 + math.floor(shift * #fits)]
				end
				local when = WHEN[monster.power]
				if when == nil or when(me, monster, was, more, value) then
					use, choice = true, with
				end
			end
			used = used or use
			local result = Rules.step(bout, {
				u = { body = choice, off = off, monster = index, use = use or nil, pull = 0 },
				foe = { body = body, off = shift, monster = there },
			})
			was = result.sides.u.won
			hit = result.lost > 0
			if result.over then
				return result.over == "us", used
			end
		end
		return false, used
	end

	-- Points of a hundred fights she wins more with it; and in how many she could use it at all.
	local function more(
		power: string,
		team: number,
		its: number,
		most: number,
		wild: number?
	): (number, number, number)
		local net, used, base = 0, 0, 0
		for seed = 1, FIGHTS do
			local with, did = fight(power, team, its, most, wild, seed)
			local without = fight(nil, team, its, most, wild, seed)
			net += (if with then 1 else 0) - (if without then 1 else 0)
			used += if did then 1 else 0
			base += if without then 1 else 0
		end
		return net / FIGHTS * 100, used / FIGHTS * 100, base / FIGHTS * 100
	end

	describe("Ring.Powers", function()
		if MANY then
			it("the table", function()
				local fields = {
					{ "alone", 1, 1, 3 },
					{ "three", 3, 3, 3 },
					{ "old hill, reads 60 %", 3, 1, 3, 0.6 },
					{ "old hill, reads 45 %", 3, 1, 3, 0.45 },
					{ "house, reads 45 %", 1, 1, 2, 0.45 },
				}
				for _, field in fields do
					local line = { string.format("%-22s", field[1]) }
					local base
					for _, power in POWERS do
						local net, used, was = more(power, field[2], field[3], field[4], field[5])
						base = was
						table.insert(line, string.format("%s %+.1f (%d)", power, net, used))
					end
					print(table.concat(line, "  "), string.format("without: %.0f", base))
				end
			end)

			it("the pairs, each for itself and as a duet (Laws, cup 3)", function()
				local function share(first: string, second: string, law: any?): number
					local won = 0
					for seed = 1, FIGHTS do
						won += if fight({ first, second, first }, 3, 3, 3, nil, seed, law) then 1 else 0
					end
					return won / FIGHTS * 100
				end
				local rows = {}
				for i, first in POWERS do
					for j = i, #POWERS do
						local second = POWERS[j]
						table.insert(
							rows,
							{ first .. " " .. second, share(first, second), share(first, second, LAW) }
						)
					end
				end
				for column = 2, 3 do
					table.sort(rows, function(a, b)
						return a[column] > b[column]
					end)
					local best_ = {}
					for n = 1, 8 do
						best_[n] = string.format("%s %.0f/%.0f", rows[n][1], rows[n][2], rows[n][3])
					end
					print(
						if column == 2 then "best each for itself:" else "best as duets:",
						table.concat(best_, "  ")
					)
				end
			end)
			return
		end
		it("each of the twelve wins more of the same fights against a champion", function()
			for _, power in POWERS do
				local net, used = more(power, 3, 3, 3)
				expect(used > 60).toBe(true)
				expect(if net > 0 then power else power .. " wins nothing").toBe(power)
			end
		end)
	end)
end
