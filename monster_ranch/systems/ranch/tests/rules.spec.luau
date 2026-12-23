-- Ranch, the rules: a night of grazing, Big Mama's height, the twelve wishes with a flight that grants each and one that
-- misses by a hair.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Ranch", "Rules")
	local Config = t.Shared("Ranch", "Config")
	local Laws = t.Content("Laws")
	local Lines = t.Content("Lines")
	local Rng = t.Package("Rng")

	local function result(more: { [string]: any }?): any
		local row: any = {
			jumpers = { "staticat", "budling" },
			crew = { "inklet" },
			duets = {},
			full = false,
			run = 14,
			fevers = 1,
			glow = 6,
			bullseye = false,
			coat = false,
			nest = 1,
			egg = {},
			metres = 89,
		}
		for key, value in more or {} do
			row[key] = value
		end
		return row
	end

	describe("Ranch rules", function()
		it("grazes in a straight line for eight hours, in any number of steps", function()
			local rate = Rules.rate(16, 19, 0.5)
			expect(rate).toBeCloseTo(0.009 * 4 * 19 * 1.5, 12)
			local pile, grazed = Rules.graze(100, 0, 9 * 3600, rate)
			expect(pile).toBeCloseTo(100 + 28800 * rate, 6)
			expect(grazed).toBe(28800)
			local inSteps, seconds = 100, 0
			for _ = 1, 100 do
				inSteps, seconds = Rules.graze(inSteps, seconds, 400, rate)
			end
			expect(inSteps).toBeCloseTo(pile, 6)
			expect(seconds).toBe(28800)
			expect(Rules.graze(5, 28800, 4000, rate)).toBe(5)
			-- A clock that runs back takes nothing away.
			expect(Rules.graze(5, 10, -4000, rate)).toBe(5)
		end)

		it("a night is worth a handful of flights in every world", function()
			-- The simulation's team: as many jumpers as places, each heavy enough for the middle of the world.
			local teams = { 1, 2, 2, 3, 3, 4, 4, 4, 4, 5, 5, 6 }
			for place = 2, 12 do
				local jumpers = teams[place]
				local lines = math.min(36, place * 3)
				local kg, jump = {}, {}
				local each = Laws.metres(place - 0.5) * 50 / Laws.METRES / jumpers / 1.2
				for index = 1, lines do
					local line = Lines.List[index].id
					kg[line] = if index <= jumpers then each else 60
					if index <= jumpers then
						table.insert(jump, line)
					end
				end
				local night = 28800 * Rules.rate(Rules.points(jump, kg), Laws.starValue(place), 0)
				local seconds = Laws.climbSeconds(place - 0.5)
				-- A usual flight catches 70 of 100 stars; two thirds of them hang in the two highest worlds.
				local flight = seconds * 8 * 0.7 * Laws.starValue(place) * 0.6 * 1.3
				expect(night / flight >= 4 and night / flight <= 20).toBe(true)
			end
		end)

		it("the pile shows hours, not stars", function()
			expect(Rules.pileHours(0, 2)).toBe(0)
			expect(Rules.pileHours(2, 2)).toBe(1)
			expect(Rules.pileHours(3 * 3600 * 2, 2)).toBe(3)
			expect(Rules.pileHours(1e12, 2)).toBe(8)
			expect(Rules.pileHours(50, 0)).toBe(0)
		end)

		it("Big Mama throws a whole world higher", function()
			expect(Rules.mamaHeight(0)).toBeCloseTo(100, 6)
			for _, best in { 100, 512, 40000, 3e6, 7e9 } do
				expect(Laws.z(Rules.mamaHeight(best))).toBeCloseTo(Laws.z(best) + 1, 6)
				expect(Laws.place(Rules.mamaHeight(best))).toBe(Laws.place(best) + 1)
			end
			expect(Rules.mamaHeight(1e300) < math.huge).toBe(true)
		end)

		it("each wish: the flight that grants it, and one that misses by a hair", function()
			local cases = {
				fly = { "inklet", {}, "budling", {} },
				home = { "inklet", { nest = 1 }, "inklet", { nest = 2 } },
				beat = { "budling", { full = true }, "inklet", { full = true } },
				chain = { "inklet", { run = 15 }, "inklet", { run = 14 } },
				fevers = { "staticat", { fevers = 2 }, "staticat", { fevers = 1 } },
				glow = { "staticat", { glow = 7 }, "staticat", { glow = 6 } },
				bullseye = { "staticat", { bullseye = true }, "cometkit", { bullseye = true } },
				duet = {
					"inklet",
					{ duets = { "inklet", "cometkit" } },
					"inklet",
					{ duets = { "cometkit" } },
				},
				first = { "staticat", {}, "budling", {} },
				storm = { "inklet", { coat = "frost" }, "inklet", { coat = false } },
				alone = { "budling", { crew = {}, metres = 90 }, "budling", { crew = {}, metres = 89.9 } },
			}
			for _, row in Config.Wishes do
				local case = cases[row.kind]
				if row.kind == "pat" then
					expect(Rules.granted({ line = "staticat", kind = "pat" }, result(), 100)).toBe(false)
				else
					local kind = row.kind
					expect(
						kind .. tostring(Rules.granted({ line = case[1], kind = kind }, result(case[2]), 100))
					).toBe(kind .. "true")
					expect(
						kind .. tostring(Rules.granted({ line = case[3], kind = kind }, result(case[4]), 100))
					).toBe(kind .. "false")
				end
			end
			-- A flight without an egg brings none from her nest.
			expect(Rules.granted({ line = "inklet", kind = "home" }, result({ egg = false }), 100)).toBe(
				false
			)
		end)

		it("nobody wishes for what cannot come true", function()
			local new = { open = 1, best = 60, seats = 0, places = 1, kg = { staticat = 25 } }
			for _, kind in { "fly", "chain", "fevers", "duet", "storm", "alone" } do
				expect(Rules.possible(kind, "staticat", new)).toBe(false)
			end
			for _, kind in { "home", "beat", "glow", "bullseye", "pat", "first" } do
				expect(Rules.possible(kind, "staticat", new)).toBe(true)
			end
			expect(Rules.possible("beat", "budling", new)).toBe(false) -- does not live here
			local big = {
				open = 5,
				best = 4000,
				seats = 2,
				places = 2,
				kg = { staticat = 3000, budling = 40, mossbun = 25 },
			}
			for _, row in Config.Wishes do
				expect(Rules.possible(row.kind, "staticat", big)).toBe(true)
			end
			expect(Rules.possible("home", "mossbun", big)).toBe(false) -- the Painted Forest is not open
			-- Beside the giant she flies as high; with one place she could not.
			expect(Rules.possible("alone", "budling", big)).toBe(true)
			big.places = 1
			expect(Rules.possible("alone", "budling", big)).toBe(false)
		end)

		it("no pet has two wishes and no two pets the same one", function()
			local rng = Rng.new(11)
			local state = { open = 9, best = 100, seats = 3, places = 4, kg = {} }
			for index = 1, 5 do
				state.kg[Lines.List[index].id] = 500
			end
			for _ = 1, 300 do
				local wishes, lines, kinds = {}, {}, {}
				for _ = 1, 7 do
					local wish = Rules.wish(rng, wishes, state)
					if wish then
						expect(lines[wish.line]).toBe(nil)
						expect(kinds[wish.kind]).toBe(nil)
						expect(wish.place).toBe(if wish.kind == "home" then Rules.placeOf(wish.line) else nil)
						lines[wish.line], kinds[wish.kind] = true, true
						table.insert(wishes, wish)
					end
				end
				expect(#wishes).toBe(5)
			end
			expect(Rules.wish(rng, {}, { open = 1, best = 0, seats = 0, places = 1, kg = {} })).toBe(nil)
		end)

		it("neighbours see how big she is, not what she weighs", function()
			expect(Rules.roughKg(123456)).toBe(120000)
			expect(Rules.roughKg(20)).toBe(20)
			expect(Rules.roughKg(1.26e30)).toBe(1.3e30)
		end)
	end)
end
