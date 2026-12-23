-- Pets, the rules: family, shine, pouring, gifts, the team and whom the Feed button means.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Pets", "Rules")
	local Laws = t.Content("Laws")
	local Lines = t.Content("Lines")

	local function pet(eaten: number, twins: number?): any
		local row = Rules.newborn()
		row.eaten = eaten
		row.twins = twins or 0
		return row
	end

	describe("Pets rules", function()
		it("a family gains a rank at 1, 3, 7, 15 and 31 twins and no more after that", function()
			local ranks = {}
			for _, twins in { 0, 1, 2, 3, 6, 7, 14, 15, 30, 31, 500 } do
				table.insert(ranks, Rules.family(twins))
			end
			expect(ranks).toEqual({ 0, 1, 1, 2, 2, 3, 3, 4, 4, 5, 5 })
			expect(Rules.nextFamily(3)).toBe(7)
			expect(Rules.nextFamily(31)).toBe(nil)
		end)

		it("shine runs from 18 percent for nine commons to 1,620 for nine legendaries of rank 5", function()
			local commons, legends = {}, {}
			local plain, grand = {}, {}
			for _, row in Lines.List do
				if row.rarity == 1 then
					table.insert(commons, row.id)
					plain[row.id] = pet(0)
				elseif row.rarity == 4 then
					table.insert(legends, row.id)
					grand[row.id] = pet(0, 31)
				end
			end
			expect(#commons).toBe(9)
			expect(Rules.teamShine(plain, commons)).toBeCloseTo(0.18, 9)
			expect(Rules.teamShine(grand, legends)).toBeCloseTo(16.2, 9)
			expect(Rules.teamShine(plain, legends)).toBe(0)
			expect(Rules.shine("dragon", 9)).toBe(0)
		end)

		it("pouring gives something at once, empties the jar in three seconds and never more", function()
			expect(Rules.pour(240, 0)).toBe(0)
			expect(Rules.pour(240, 0.001)).toBe(1)
			expect(Rules.pour(240, 1.5)).toBe(120)
			expect(Rules.pour(240, 3)).toBe(240)
			expect(Rules.pour(240, 60)).toBe(240)
			expect(Rules.pour(0, 3)).toBe(0)
			local last = 0
			for step = 1, 200 do
				local now = Rules.pour(1e12, step / 50)
				expect(now >= last and now <= 1e12 and now % 1 == 0).toBe(true)
				last = now
			end
		end)

		it("hearts open the scarf, the hat and two poses", function()
			local gifts = {}
			for _, hearts in { 0, 2, 3, 7, 8, 15, 29, 30, 900 } do
				table.insert(gifts, Rules.gift(hearts))
			end
			expect(gifts).toEqual({ 0, 0, 1, 1, 2, 3, 3, 4, 4 })
		end)

		it("a team is refused with the reason: a stranger, a pet twice, too many", function()
			local pets = { staticat = pet(0), budling = pet(0), bubblin = pet(0) }
			local function check(jump: { string }, fly: { string }, places: number, seats: number)
				return Rules.checkTeam({ jump = jump, fly = fly }, pets, places, seats)
			end
			expect(check({ "staticat" }, { "budling" }, 1, 1)).toBe(nil)
			expect(check({ "staticat", "bubblin" }, {}, 2, 0)).toBe(nil)
			expect(check({ "inklet" }, {}, 1, 1)).toContain("live here")
			expect(check({ "staticat", "staticat" }, {}, 2, 1)).toContain("only be in the team once")
			expect(check({ "staticat" }, { "staticat" }, 2, 1)).toContain("only be in the team once")
			expect(check({ "staticat", "budling" }, {}, 1, 1)).toContain("plank")
			expect(check({ "staticat" }, { "budling", "bubblin" }, 1, 1)).toContain("seat")
		end)

		it("the Feed button means the lightest jumper, then the crew, then whoever is here", function()
			local pets = { staticat = pet(5000), budling = pet(200), bubblin = pet(10) }
			expect(Rules.suggest(pets, { jump = { "staticat", "budling" }, fly = { "bubblin" } })).toBe(
				"budling"
			)
			expect(Rules.suggest(pets, { jump = {}, fly = { "bubblin" } })).toBe("bubblin")
			expect(Rules.suggest(pets, { jump = {}, fly = {} })).toBe("staticat")
			expect(Rules.suggest({}, { jump = {}, fly = {} })).toBe(nil)
		end)

		it("weighs like the law, with the star rank", function()
			expect(Rules.kg(nil)).toBe(0)
			expect(Rules.kg(pet(0))).toBe(20)
			local born = pet(1000)
			born.rank = 2
			expect(Rules.kg(born)).toBeCloseTo(Laws.kg(16000, 0), 6)
		end)
	end)
end
