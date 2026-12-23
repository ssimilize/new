-- Chain, Fever and the twelve tricks, one item at a time.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Tricks, Laws = t.Content("Tricks"), t.Content("Laws")
	local Rules, Tally = t.Shared("Flight", "Rules"), t.Shared("Flight", "Tally")

	local function crew(...: string)
		local out = {}
		for index, id in { ... } do
			local trick, strength = string.match(id, "^(%a+)(%d?)$")
			table.insert(out, { line = "line" .. index, trick = trick, strength = tonumber(strength) or 1 })
		end
		return out
	end
	local function tallyOf(pets, more)
		local source = { id = 1, seed = 1, base = 500, crew = pets or {} }
		for key, value in more or {} do
			source[key] = value
		end
		return Tally.new(Rules.plan(source), function()
			return 1
		end)
	end
	local function item(kind: string, at: number, more)
		local row = { kind = kind, t = at, x = 0, y = 0, place = 1, line = true }
		if kind == "hazard" then
			row.size, row.hazard, row.line = 2, "cloud", false
		end
		for key, value in more or {} do
			row[key] = value
		end
		return row
	end
	local function rings(tally, count: number, from: number)
		local what
		for index = 0, count - 1 do
			_, what = Tally.pass(tally, item("ring", from + index * 0.1), true)
		end
		return what
	end

	describe("Tally: chain and Fever", function()
		it("lights the Fever with the tenth ring and starts the chain anew", function()
			local tally = tallyOf()
			expect(rings(tally, 9, 1)).toBe("ring")
			expect(tally.chain).toBe(9)
			expect(rings(tally, 1, 2)).toBe("fever")
			expect(tally.chain).toBe(0)
			expect(tally.fever).toBe(7)
			expect((Tally.pass(tally, item("star", 2), true))).toBe(2)
			expect((Tally.pass(tally, item("star", 7), true))).toBe(2)
			expect((Tally.pass(tally, item("star", 7.01), true))).toBe(1)
			expect(tally.plain).toBe(5)
			expect(tally.best).toBe(10)
		end)

		it("lights it with the fifth after a Full Beat", function()
			local tally = tallyOf(nil, { chain = 5 })
			expect(rings(tally, 4, 1)).toBe("ring")
			expect(rings(tally, 1, 2)).toBe("fever")
		end)

		it("halves chain and run at a miss and at a hit", function()
			local tally = tallyOf()
			rings(tally, 7, 1)
			local _, what = Tally.pass(tally, item("ring", 3), false)
			expect(what).toBe("miss")
			expect(tally.chain).toBe(3)
			expect(tally.run).toBe(3)
			_, what = Tally.pass(tally, item("hazard", 3.1), true)
			expect(what).toBe("hit")
			expect(tally.chain).toBe(1)
			expect(tally.best).toBe(7)
			_, what = Tally.pass(tally, item("hazard", 3.2), false)
			expect(what).toBe(nil)
			expect(tally.chain).toBe(1)
		end)

		it("puts a Fever in the Fever at its end", function()
			local tally = tallyOf()
			rings(tally, 20, 1)
			expect(tally.fevers).toBe(2)
			expect(math.abs(tally.fever - (1.9 + 5 + 5)) < 1e-9).toBe(true)
		end)

		it("counts what was there: a star beside others is a gift", function()
			local tally = tallyOf()
			Tally.pass(tally, item("star", 1), true)
			Tally.pass(tally, item("star", 1, { spare = true, line = false }), true)
			Tally.pass(tally, item("star", 1.2), false)
			expect(tally.of).toBe(2)
			expect(tally.caught).toBe(2)
			expect(tally.places[1]).toEqual({ caught = 2, of = 2 })
		end)
	end)

	describe("Tally: the tricks", function()
		-- For every trick at strength 1 and 4: on right behind its moment, off right behind its end.
		local ends = {
			bolt = 1,
			copy = 1,
			comet = 1,
			float = 1,
			blackhole = 1,
			slam = 1,
			cloud = 0.5,
			bloom = 1,
			echo = 1,
		}
		it("last as long as the card says", function()
			for _, row in Tricks.List do
				for _, strength in { 1, 4 } do
					local tally = tallyOf(crew(row.id .. strength))
					local use = Tally.trick(tally, 1, 3)
					expect(use ~= nil).toBe(true)
					if ends[row.id] then
						local to = 3 + row.values[strength] * ends[row.id]
						local id = if row.id == "copy" then "echo" else row.id
						local function on(at)
							return if id == "comet"
								then at <= tally.fever
								else Tally.active(tally, id, at) ~= nil
						end
						expect(on(3.01)).toBe(true)
						expect(on(to)).toBe(true)
						expect(on(to + 0.01)).toBe(false)
					end
				end
			end
		end)

		it("Bolt takes the line and nothing gets in its way", function()
			local tally = tallyOf(crew("bolt"))
			Tally.trick(tally, 1, 1)
			expect((Tally.pass(tally, item("star", 1.5), false))).toBe(1)
			expect((Tally.pass(tally, item("star", 1.5, { line = false }), false))).toBe(0)
			Tally.pass(tally, item("ring", 1.6), false)
			expect(tally.rings).toBe(1)
			expect(select(2, Tally.pass(tally, item("hazard", 1.7), true))).toBe(nil)
			expect((Tally.pass(tally, item("star", 2.3), false))).toBe(0)
		end)

		it("Updraft counts as rings, up to the Fever", function()
			local tally = tallyOf(crew("updraft3"))
			rings(tally, 8, 1)
			Tally.trick(tally, 1, 3)
			expect(tally.rings).toBe(12)
			expect(tally.fevers).toBe(1)
			expect(tally.chain).toBe(2)
		end)

		it("Comet burns without the chain", function()
			local tally = tallyOf(crew("comet"))
			rings(tally, 3, 1)
			Tally.trick(tally, 1, 2)
			expect((Tally.pass(tally, item("star", 3), true))).toBe(2)
			expect(tally.chain).toBe(3)
			expect(tally.fevers).toBe(0)
		end)

		it("Bubble swallows the next hazards for three stars each", function()
			local tally = tallyOf(crew("bubble2"))
			Tally.trick(tally, 1, 1)
			rings(tally, 4, 1.1)
			for index, want in { "swallow", "swallow", "hit" } do
				local stars, what = Tally.pass(tally, item("hazard", 2 + index), true)
				expect(what).toBe(want)
				expect(stars).toBe(if want == "swallow" then 3 else 0)
			end
			expect(tally.chain).toBe(2)
			local late = tallyOf(crew("bubble2"))
			Tally.trick(late, 1, 1)
			expect(select(2, Tally.pass(late, item("hazard", 9.01), true))).toBe("hit")
		end)

		it("Big rings, Black hole, Lasso and Echo reach further", function()
			local tally = tallyOf(crew("float", "blackhole", "lasso2"))
			expect(Tally.reach(tally, item("ring", 1))).toBe(4)
			Tally.trick(tally, 1, 1)
			expect(Tally.reach(tally, item("ring", 1.1))).toBe(4 * 1.6)
			Tally.trick(tally, 2, 4)
			expect(Tally.reach(tally, item("star", 4.1))).toBe(math.huge)
			Tally.trick(tally, 3, 8)
			for index, want in { "ring", "ring", "ring", "miss" } do
				-- Lasso 2 throws 3 ropes
				expect(select(2, Tally.pass(tally, item("ring", 8 + index), false))).toBe(want)
			end
			local echo = tallyOf(crew("echo"))
			expect(Tally.touches(echo, item("star", 2, { x = 8 }), -8, 0)).toBe(false)
			Tally.trick(echo, 1, 1.5)
			expect(Tally.touches(echo, item("star", 2, { x = 8 }), -8, 0)).toBe(true)
			expect(Tally.touches(echo, item("hazard", 2, { x = 8 }), -8, 0)).toBe(false)
		end)

		it("Slam smashes everything for two stars, Bloom doubles, and doubles the Fever again", function()
			local tally = tallyOf(crew("slam", "bloom", "comet"))
			Tally.trick(tally, 1, 1)
			local stars, what = Tally.pass(tally, item("hazard", 1.5), false)
			expect(what).toBe("smash")
			expect(stars).toBe(2)
			Tally.trick(tally, 2, 5)
			expect((Tally.pass(tally, item("star", 5.1), true))).toBe(2)
			Tally.trick(tally, 3, 5.2)
			expect((Tally.pass(tally, item("star", 5.3), true))).toBe(4)
		end)

		it("Slow cloud halves the course clock and comes back on the beat", function()
			local tally = tallyOf(crew("cloud"))
			Tally.trick(tally, 1, 4)
			expect(Tally.advance(tally, 4, 1)).toBe(4.5)
			expect(Tally.advance(tally, 4, 2)).toBe(5)
			expect(Tally.advance(tally, 4, 3)).toBe(6)
			expect(Tally.advance(tally, 5, 1)).toBe(6)
			expect(Tally.slowed(tally, 3, 4.5)).toBe(0.5)
			for _, seconds in Tricks.ById.cloud.values do
				expect(seconds / 2 % 0.25).toBe(0) -- the shift is a whole number of eighths
			end
		end)

		it("Copycat does what the last one did, at her own strength; alone she is a twin", function()
			for _, row in Tricks.List do
				if row.id ~= "copy" then
					local tally = tallyOf(crew(row.id .. "1", "copy4"))
					Tally.trick(tally, 1, 1)
					local use = Tally.trick(tally, 2, 6)
					expect(use.id).toBe(row.id)
					expect(use.amount).toBe(row.values[4])
				end
			end
			local alone = tallyOf(crew("copy2"))
			local use = Tally.trick(alone, 1, 1)
			expect(use.id).toBe("echo")
			expect(use.amount).toBe(Tricks.ById.copy.values[2])
			-- Two Copycats do not copy each other
			local pair = tallyOf(crew("copy2", "copy3"))
			Tally.trick(pair, 1, 1)
			expect(Tally.trick(pair, 2, 5).id).toBe("echo")
		end)

		it("are empty for their cooldown, with a little grace", function()
			local tally = tallyOf(crew("bloom4"))
			expect(Tally.trick(tally, 1, 1) ~= nil).toBe(true)
			expect(Tally.trick(tally, 1, 7.7)).toBe(nil)
			expect(Tally.wait(tally, 1, 7)).toBe(1)
			expect(Tally.trick(tally, 1, 7.8) ~= nil).toBe(true)
			expect(Tally.trick(tally, 2, 9)).toBe(nil)
		end)
	end)

	describe("Tally: duets", function()
		it("gives both half as much again, the first one from there on", function()
			local tally = tallyOf(crew("bloom", "blackhole", "float"))
			local first = Tally.trick(tally, 1, 1) -- 2 s
			local second = Tally.trick(tally, 2, 2) -- 2 s
			expect(first.duet).toBe(false)
			expect(second.duet).toBe(true)
			expect(Tally.active(tally, "bloom", 4)).toBe(1)
			expect(Tally.active(tally, "bloom", 4.01)).toBe(nil)
			expect(Tally.active(tally, "blackhole", 5)).toBe(1)
			expect(Tally.active(tally, "blackhole", 5.01)).toBe(nil)
			expect(tally.duets).toEqual({ [1] = true, [2] = true })
			-- A third one joins in; the second has had her half
			Tally.trick(tally, 3, 3.5)
			expect(Tally.active(tally, "blackhole", 5.01)).toBe(nil)
			expect(Tally.active(tally, "float", 9.5)).toBe(1)
			expect(tally.duets[3]).toBe(true)
		end)

		it("needs two seconds at most", function()
			local tally = tallyOf(crew("bloom", "blackhole"))
			Tally.trick(tally, 1, 1)
			expect(Tally.trick(tally, 2, 3.01).duet).toBe(false)
			expect(next(tally.duets)).toBe(nil)
		end)

		it("begins again when the first one was already over", function()
			local tally = tallyOf(crew("bolt", "bloom"))
			Tally.trick(tally, 1, 1) -- 1.2 s, over at 2.2
			Tally.trick(tally, 2, 2.8)
			expect(Tally.active(tally, "bolt", 2.5)).toBe(nil)
			expect(Tally.active(tally, "bolt", 3.3)).toBe(1)
			expect(Tally.active(tally, "bolt", 3.5)).toBe(nil)
		end)

		it("rounds counts up: 2 to 3, 3 to 5, 5 to 8", function()
			for strength, want in { 3, 5, 6, 8 } do
				local tally = tallyOf(crew("bloom", "updraft" .. strength))
				Tally.trick(tally, 1, 1)
				Tally.trick(tally, 2, 2)
				expect(tally.rings).toBe(want)
				local other = tallyOf(crew("updraft" .. strength, "bloom"))
				Tally.trick(other, 1, 1)
				Tally.trick(other, 2, 2)
				expect(other.rings).toBe(want)
			end
		end)
	end)

	describe("Tally: the sky rules", function()
		it("No Ceiling ends at the third miss and pushes without a limit", function()
			local tally = tallyOf(nil, { rule = "endless" })
			rings(tally, 40, 1)
			Tally.pass(tally, item("ring", 6), false)
			Tally.pass(tally, item("ring", 7), false)
			expect(tally.over).toBe(nil)
			Tally.pass(tally, item("ring", 8), false)
			expect(tally.over).toBe(8)
			Tally.pass(tally, item("ring", 9), true)
			expect(tally.rings).toBe(40)
			expect(Rules.metres(tally.plan, 40)).toBe(700)
			expect(Rules.metres(tallyOf().plan, 40)).toBe(625)
		end)

		it("Twin Planks catch on both sides, Tiny Planet around the back", function()
			local twins = tallyOf(nil, { rule = "twins" })
			expect(Tally.touches(twins, item("ring", 2, { x = 9 }), -9, 0)).toBe(true)
			local planet = tallyOf(nil, { rule = "planet" })
			expect(Tally.touches(planet, item("star", 2, { x = 13.5 }), -13.5, 0)).toBe(true)
			expect(Tally.touches(tallyOf(), item("star", 2, { x = 13.5 }), -13.5, 0)).toBe(false)
		end)
	end)

	describe("Rules", function()
		it("rounds the base to five digits and pays whole stars", function()
			expect(Rules.round(123.45678)).toBe(123.46)
			expect(Rules.round(98765432)).toBe(98765000)
			expect(Rules.round(0)).toBe(1)
			local plan = Rules.plan({ id = 1, seed = 1, base = 300, multiplier = 1.05 })
			expect(Rules.stars(plan, 100, false)).toBe(105)
			expect(Rules.stars(plan, 100, true)).toBe(115)
		end)

		it(
			"the sneeze of Fluff Peaks: every second flight that passes it is 100 m higher, on both sides",
			function()
				local blown = 0
				for seed = 1, 400 do
					local plan = Rules.plan({ id = 1, seed = seed, base = Laws.metres(8.2) })
					local more = Rules.metres(plan, 0) - plan.base
					expect(more == 0 or more == 100).toBe(true)
					blown += more / 100
					local low = Rules.plan({ id = 1, seed = seed, base = Laws.metres(7.4) })
					expect(Rules.metres(low, 0)).toBe(low.base)
				end
				expect(blown > 160 and blown < 240).toBe(true)
			end
		)

		it("gives a broken off flight the height it had", function()
			local plan = Rules.plan({ id = 1, seed = 1, base = 5000 })
			expect(Rules.brokenOff(plan, 0)).toBe(0)
			local half = Rules.brokenOff(plan, plan.climb / 2)
			expect(half > 100 and half < 5000).toBe(true)
			expect(math.abs(Rules.brokenOff(plan, plan.climb) - 5000) < 5).toBe(true)
		end)
	end)
end
