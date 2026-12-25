-- One work each time: the 48 rows, the 36 marks, and the hours in between, counted in one go or in many.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Tables = t.Shared("Work", "Tables")

	local Works, Marks = t.Content("Works"), t.Content("Marks")
	local Lines, Powers = t.Content("Lines"), t.Content("Powers")

	local function near(a, b)
		return math.abs(a - b) < 1e-4
	end
	local function state(places, crate, lamp)
		local list = {}
		for place, size in places do
			list[place] = { size = size, work = 0, speed = 1 }
		end
		return { lamp = lamp or 12, places = list, crate = crate or {} }
	end

	describe("The rows", function()
		it("have four works for each place and one engine for each act of the night", function()
			expect(#Works.List).toBe(48)
			local acts, n = {}, 0
			for _, power in Powers.List do
				for size = 0, 3 do
					local work = Works.At[power.work][size]
					expect({ power.work, work ~= nil and work.size == size }).toEqual({ power.work, true })
					expect({ work.id, (work.where == "line") == (size < 2) }).toEqual({ work.id, true })
					expect({ work.id, (work.act ~= nil) == (size == 2) }).toEqual({ work.id, true })
					if work.act then
						expect(acts[work.act]).toBeNil()
						acts[work.act], n = true, n + 1
					end
				end
			end
			expect(n).toBe(12)
		end)

		it("have a mark for every family", function()
			expect(#Marks.List).toBe(36)
			for _, line in Lines.List do
				expect({ line.id, Marks.ByLine[line.id] ~= nil }).toEqual({ line.id, true })
			end
		end)
	end)

	describe("The hours in between", function()
		it("finish one work of each place, by the size of who makes it", function()
			for size, hours in { [0] = 1 / 3, [1] = 2 / 3, [2] = 3, [3] = 8 } do
				local s = state({ tower = size })
				expect(Tables.run(s, hours - 0.01)).toEqual({})
				expect(Tables.run(s, 0.011)).toEqual({ tower = size })
				expect(Tables.run(s, 100)).toEqual({}) -- she sits beside it
				expect(s.places.tower.done).toBe(size)
			end
		end)

		it("are the same in one go and in a hundred", function()
			local crew = { garden = 1, mill = 0, oven = 3, fetch = 2, press = 1, dye = 2 }
			local once, often = state(crew, { flour = 3 }, 9), state(crew, { flour = 3 }, 9)
			local made, all = Tables.run(once, 14), {}
			for _ = 1, 140 do
				for place, size in Tables.run(often, 0.1) do
					all[place] = size
				end
			end
			expect(all).toEqual(made)
			for _, good in { "fruit", "flour", "bale", "stone" } do
				local a, b = once.crate[good] or 0, often.crate[good] or 0
				expect({ good, a >= 0, near(a, b) }).toEqual({ good, true, true })
			end
			for place, row in once.places do
				expect({ place, near(row.work, often.places[place].work) }).toEqual({ place, true })
			end
		end)

		it("take twice as long when she has to pick everything herself, and never stand still", function()
			local alone = state({ oven = 1 })
			expect(Tables.run(alone, 1.3)).toEqual({})
			expect(Tables.run(alone, 0.04)).toEqual({ oven = 1 })
			local fed = state({ oven = 1 }, { fruit = 3, flour = 3 })
			expect(Tables.run(fed, 0.67)).toEqual({ oven = 1 })
			expect(near(fed.crate.fruit, 0) and near(fed.crate.flour, 0)).toBe(true)
			-- one crate of the two is not enough
			expect(Tables.run(state({ oven = 1 }, { fruit = 3 }), 1.3)).toEqual({})
		end)

		it("make a cake with a door in a night, with a horse at the garden and one at the mill", function()
			local s = state({ oven = 3, garden = 1, mill = 1 }, {}, 12)
			expect(Tables.run(s, 7.9).oven).toBeNil()
			expect(Tables.run(s, 3).oven).toBe(3)
			local first = state({ oven = 3, garden = 0 }, {}, 2)
			first.first = true
			expect(Tables.run(first, 1.9).oven).toBeNil()
			first.lamp = 2
			expect(Tables.run(first, 2).oven).toBe(3) -- the very first one is there whenever she comes
			expect(first.first).toBeNil()
		end)

		it("fill the crates while the lamp burns, and what was begun is still finished", function()
			local s = state({ garden = 1, tower = 3 }, {}, 2)
			local made = Tables.run(s, 24)
			expect(near(s.crate.fruit, 4)).toBe(true)
			expect(made).toEqual({ garden = 1, tower = 3 })
			expect(s.lamp).toBe(0)
			s.places.garden.done = nil
			expect(Tables.run(s, 24)).toEqual({}) -- nobody begins in the dark
		end)

		it("turn bales into stones, one for one", function()
			local s = state({ fetch = 1, press = 1 }, {}, 12)
			s.places.press.done = 1 -- only stones
			Tables.run(s, 10)
			expect(near(s.crate.stone, 20) and near(s.crate.bale, 0)).toBe(true)
			s.places.press.done = 2 -- asleep on her spring
			Tables.run(s, 1)
			expect(near(s.crate.stone, 20) and near(s.crate.bale, 2)).toBe(true)
		end)

		it("make half as many stones when she has to pick the bales herself", function()
			local s = state({ press = 1 }, {}, 12)
			s.places.press.done = 1 -- only stones
			Tables.run(s, 10)
			expect(near(s.crate.stone, 10) and (s.crate.bale or 0) == 0).toBe(true)
		end)

		it("show tomorrow without touching today", function()
			local s = state({ oven = 0 }, { fruit = 1, flour = 1 })
			local later, made = Tables.later(s, 1)
			expect({ made.oven, later.places.oven.done }).toEqual({ 0, 0 })
			expect({ s.places.oven.work, s.crate.fruit, s.lamp }).toEqual({ 0, 1, 12 })
		end)

		it("cost next to nothing after a month", function()
			local s = state(
				{ garden = 0, mill = 0, oven = 3, fetch = 0, press = 3, dye = 3, tower = 1, rain = 0 },
				{},
				12
			)
			local from = os.clock()
			for _ = 1, 100 do
				Tables.later(s, 720)
			end
			expect(os.clock() - from < 1).toBe(true)
		end)
	end)

	describe("Around the tables", function()
		it("the line holds three fine things and two sets, the rest stays", function()
			local s, line = state({ oven = 0, mill = 1, copier = 0 }), {}
			for _ = 1, 3 do
				s.places.oven.done, s.places.mill.done = 0, 1
				Tables.pegs(s, line)
			end
			expect(line).toEqual({ biscuit = 3, leaves = 6 })
			expect({ s.places.oven.done, s.places.mill.done }).toEqual({ [2] = 1 })
			s.places.oven.done = 0
			Tables.pegs(s, line)
			expect(s.places.oven.done).toBe(0)
			line = {}
			expect(Tables.pegs(s, line, "mill")).toEqual({
				{ id = "biscuit", uses = 1 },
				{ id = "leaves", uses = 6 },
			})
			s.places.mill.done = 3
			Tables.pegs(s, line)
			expect(s.places.mill.done).toBe(3) -- a great one waits for her
			Tables.wake(s, "mill")
			expect(s.places.mill.done).toBeNil()
		end)

		it("what somebody has finished lies there also when nobody works there any more", function()
			local s, line = state({ oven = 0 }) :: any, { leaves = 6 }
			s.left = { oven = 0, mill = 1, tower = 3 }
			expect(#Tables.pegs(s, line)).toBe(1) -- the biscuit; there is no peg for leaves
			expect(s.left).toEqual({ mill = 1, tower = 3 })
			line.leaves = nil
			Tables.pegs(s, line)
			expect(s.left).toEqual({ tower = 3 })
		end)

		it("rain and dynamo help who stands near, the copier one of them", function()
			local spots = {
				rain = { x = 0, z = 0 },
				garden = { x = 20, z = 0 },
				dynamo = { x = 20, z = 10 },
				mill = { x = 90, z = 0 },
			}
			spots.oven, spots.copier = { x = 30, z = 10 }, { x = 36, z = 10 }
			local crew = {}
			for id in spots do
				crew[id] = {}
			end
			local times, copied = Tables.helped(crew, spots)
			expect(times).toEqual({ garden = 3, oven = 1.5 })
			expect(copied).toBe("oven")
			crew.rain = nil
			expect(Tables.helped(crew, spots).garden).toBe(1.5)
			expect({ Tables.speed(0), Tables.speed(4), Tables.speed(9), Tables.speed(2, 2) }).toEqual({
				1,
				2,
				2,
				3,
			})
		end)

		it("the line on the grass is golden near, downhill or over something that throws", function()
			local mill, oven = { x = 0, z = 0, y = 5 }, { x = 60, z = 0, y = 5 }
			expect(Tables.gold(mill, oven)).toBeNil()
			expect(Tables.gold(mill, { x = 20, z = 0 })).toBe("near")
			expect(Tables.gold({ x = 0, z = 0, y = 7 }, oven)).toBe("down")
			expect(Tables.gold(mill, oven, { { act = "slide", x = 30, z = 5 } })).toBe("way")
			expect(
				Tables.gold(
					mill,
					oven,
					{ { act = "slide", x = 30, z = 9 }, { act = "house", x = 30, z = 0 } }
				)
			).toBeNil()
		end)

		it("every place has its own price, and the first ones are cheap", function()
			local Config = t.Shared("Work", "Config")
			for _, row in Config.List do
				local price = Config.PRICE[row.id]
				expect({ row.id, price ~= nil and price >= 100 and price <= 600 }).toEqual({ row.id, true })
			end
			expect(math.max(Config.PRICE.mill, Config.PRICE.garden, Config.PRICE.oven) <= 150).toBe(true)
		end)

		it("nobody is larger than the lights that are free", function()
			expect({ Tables.fits(3, 8), Tables.fits(3, 7), Tables.fits(2, 2), Tables.fits(1, 0) }).toEqual({
				3,
				2,
				1,
				0,
			})
		end)
	end)
end
