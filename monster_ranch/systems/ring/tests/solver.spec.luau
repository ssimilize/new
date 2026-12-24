-- The machine of the game against the solver that balanced it (design/wild/solver): thousands of random beats with all
-- powers and traits, move by move. solver_rows.py writes them.
return function(t)
	local fs = require("@lune/fs")
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Ring", "Rules")

	local POWERS = {
		"bolt",
		"updraft",
		"copy",
		"comet",
		"bubble",
		"float",
		"blackhole",
		"slam",
		"lasso",
		"cloud",
		"bloom",
		"echo",
	}
	local STUFFS = { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" }
	local HEX = "0123456789abcdefghijklmnopqrstuvwxyz"
	local FIELDS = 25 -- S in ring_rules.py

	local function digit(text: string, at: number): number
		return (string.find(HEX, string.sub(text, at, at), 1, true) :: number) - 1
	end

	-- The solver's array -> a side of ours. first = 0 or FIELDS.
	local function side(text: string, kinds: string, first: number)
		local function at(field: number): number
			return digit(text, first + field + 1) - 1
		end
		local team, which = {}, if first == 0 then 0 else 3
		for m = 0, at(0) - 1 do
			team[m + 1] = {
				id = "m" .. m,
				power = POWERS[digit(kinds, which + m + 1)],
				stuff = STUFFS[digit(kinds, which + m + 7)],
			}
		end
		local one =
			Rules.side(team, { act = at(1) + 1, last = if at(2) == 4 then -1 else at(2), most = at(3) })
		assert(at(6) == 0 and at(7) == 0, "the solver takes or lends a body again: Rules has no such thing")
		one.mask, one.small, one.see, one.stuck = at(4), at(5), at(8) > 0, at(9)
		one.trap, one.hops, one.spill = at(22) - 1, at(23), at(24) > 0
		for m, monster in one.team do
			monster.stars, monster.uses, monster.spent = at(9 + m), 1 - at(12 + m), at(15 + m) > 0
			monster.charge = at(18 + m)
		end
		return one
	end

	local function may(one: any): string
		local list = {}
		for index in one.team do
			if Rules.may(one, index) then
				table.insert(list, (index - 1) .. "0" .. table.concat(Rules.bodies(one, index)))
				local ready, bodies = Rules.ready(one)
				if index == one.act and ready then
					table.insert(list, (index - 1) .. "1" .. table.concat(bodies))
				end
			end
		end
		return table.concat(list, ",")
	end

	-- What counts of a side, as text.
	local function show(one: any): string
		local parts = { one.act, one.last, one.mask, one.small, tostring(one.see), one.stuck }
		table.insert(parts, "echo " .. one.trap .. " hops " .. one.hops .. " spill " .. tostring(one.spill))
		for _, monster in one.team do
			local charge = if monster.uses > 0 then monster.charge else "-"
			table.insert(
				parts,
				string.format(
					"(%d %s %s %d)",
					monster.stars,
					tostring(monster.spent),
					tostring(charge),
					monster.uses
				)
			)
		end
		return table.concat(parts, " ")
	end

	local COINS = {
		["0"] = { 0.1, 0.9 },
		["1"] = { 0.9, 0.1 },
		["2"] = { 0.6, 0.5 },
		["3"] = { 0.5, 0.6 },
		["-"] = { 0.5, 0.5 },
	}

	describe("Ring rules and the solver", function()
		it("agree on every beat: what one may do, and what comes of it", function()
			local count, wrong, first = 0, 0, nil
			for line in string.gmatch(fs.readFile(t.Root .. "/systems/ring/tests/solver_rows.txt"), "[^\n]+") do
				count += 1
				local w = string.split(line, " ")
				local kinds, state = w[1], w[2]
				local a, b = side(state, kinds, 0), side(state, kinds, FIELDS)
				local ours = may(a) .. " " .. may(b)
				local theirs = w[3] .. " " .. w[4]
				if ours == theirs then
					local go, off = w[5], COINS[w[6]]
					local function answer(at: number, beside: number)
						local use = digit(go, at + 2)
						return {
							monster = digit(go, at) + 1,
							body = digit(go, at + 1),
							use = use > 0,
							pull = if use > 1 then use - 1 else nil, -- 2 = the first one of the other team
							off = beside,
						}
					end
					Rules.step(Rules.fight({ a = a }, b), { a = answer(1, off[1]), foe = answer(4, off[2]) })
					ours = show(a) .. " / " .. show(b)
					theirs = show(side(w[7], kinds, 0)) .. " / " .. show(side(w[7], kinds, FIELDS))
				end
				if ours ~= theirs then
					wrong += 1
					first = first
						or string.format("beat %d\n  %s\n  ours   %s\n  solver %s", count, line, ours, theirs)
				end
			end
			if first then
				error(string.format("%d of %d beats differ. The first: %s", wrong, count, first))
			end
			expect(count >= 3000).toBe(true)
		end)
	end)
end
