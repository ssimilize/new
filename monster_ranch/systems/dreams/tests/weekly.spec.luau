-- The dream of the week: every week another one, and every floor of it can be done with four lights and nothing else.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local function shared(name)
		return t.Shared("Dreams", name)
	end
	local Config, Make, Solver, Weekly = shared("Config"), shared("Make"), shared("Solver"), shared("Weekly")

	describe("Dreams of the week", function()
		it("is another one every week, and the same whoever asks", function()
			local places, last = {}, nil
			for week = 2900, 2951 do
				local dream = Weekly.of(week)
				expect(dream.seed).toBe(Weekly.of(week).seed)
				expect(dream.seed ~= last).toBe(true)
				last = dream.seed
				places[dream.place] = true
				local seen = {}
				for _, one in dream.sleepers do
					expect(seen[one.line]).toBe(nil)
					seen[one.line] = true
				end
			end
			local n = 0
			for _ in places do
				n += 1
			end
			expect(n >= 12).toBe(true)
		end)

		it("can be ridden by whoever has four lights and three friends, twenty floors deep", function()
			local stuck = {}
			for week = 2900, 2925 do
				local dream = Weekly.of(week)
				dream.kit = Weekly.kit()
				for floor = 1, 20 do
					local made = Make.floor(dream, floor, floor % 3)
					local kit = {
						lights = math.min(Config.WEEK.lights, Make.allows(floor)),
						team = dream.kit.team,
						calls = {},
					}
					for index, room in made.rooms do
						if #Solver.ways(room, made.troubles, kit) == 0 then
							table.insert(stuck, string.format("%d/%d/%d %s", week, floor, index, room.id))
						end
					end
				end
			end
			expect(stuck).toEqual({})
		end)

		it("leaves less time on each floor, but never too little, and has no last one", function()
			expect(Weekly.seconds(1)).toBe(Config.WEEK.long)
			for floor = 2, 40 do
				expect(Weekly.seconds(floor) <= Weekly.seconds(floor - 1)).toBe(true)
				expect(Weekly.seconds(floor) > Config.SHORTEST).toBe(true)
			end
			expect(Make.last(1, 2900)).toBe(Config.WEEK.last)
			expect(Make.last(1, false)).toBe(Config.FLOORS)
		end)

		it("asks for a team that can do it", function()
			local function team(...)
				local list = {}
				for index, hold in { ... } do
					list[index] = { hold = hold, stuff = "ink" }
				end
				return list
			end
			expect(Weekly.fits({ lights = 4, team = team(1, 1, 2) })).toBe(true)
			expect(Weekly.fits({ lights = 3, team = team(3, 3, 3) })).toBe(false)
			expect(Weekly.fits({ lights = 12, team = team(3, 3) })).toBe(false)
			expect(Weekly.fits({ lights = 12, team = team(1, 1, 1) })).toBe(false)
		end)
	end)
end
