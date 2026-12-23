-- Flight, the phone: what a touch does to the hand (clay, thread, the jelly wall).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Laws = t.Content("Laws")
	local Course, Rules, Tally =
		t.Shared("Flight", "Course"), t.Shared("Flight", "Rules"), t.Shared("Flight", "Tally")
	local phone = require("./Phone")(t)

	describe("Flight client, touches", function()
		it("clay is heavy until it drops, a thread snaps, the wall throws into stars", function()
			local h, p, c, flight = phone.start()
			local plan = phone.launch(
				h,
				p,
				c,
				flight,
				{ base = Laws.metres(3.7), egg = false, seconds = { climb = 24 } }
			)
			phone.answer(c, flight, plan)
			local Leg = getmetatable(flight._now().leg).__index
			local source = Rules.plan({ id = 1, seed = 1, base = 500, crew = {} })

			-- One hazard at half a second, the hand jumps to x = 12 right after it. Where is the body, second by second?
			local function hit(kind: string, wish: number, rings: { number }?)
				local items = {
					{
						t = 0.5,
						kind = "hazard",
						hazard = kind,
						size = 2.5,
						x = 0,
						y = 0,
						place = 1,
						value = 0,
					},
				}
				for _, at in rings or {} do
					table.insert(
						items,
						{ t = at, kind = "ring", x = wish, y = 0, place = 1, value = 0, line = true }
					)
				end
				local tally = Tally.new(source, function()
					return 1
				end)
				local leg = Leg.new({
					plan = source,
					course = { seconds = 9, items = items, line = {} },
					tally = tally,
				})
				local freed, reached = nil, nil
				while leg.Now < 4 do
					leg:Step(1 / 60, if leg.Now < 0.5 then 0 else wish, 0)
					if leg.Freed then
						freed = leg.Now
						expect(leg.Freed).toBe(kind)
					end
					reached = reached or (leg.X > wish * 0.9 and leg.Now or nil)
				end
				return freed, reached
			end
			local freed, reached = hit("lump", 12)
			expect(math.abs(freed - 2.5) < 0.05).toBe(true)
			local _, light = hit("blot", 12)
			expect(reached > light + 0.15).toBe(true)
			expect(math.abs(hit("lump", 12, { 1, 1.4 }) - 1.4) < 0.75).toBe(true) -- two rings, 1.4 s less
			expect(hit("yarn", 12) < 0.6).toBe(true) -- pulled away: it snaps
			local held, never = hit("yarn", 6)
			expect({ math.abs(held - 1.5) < 0.05, never > 1.4 }).toEqual({ true, true })

			-- The jelly wall: whoever hits it and keeps the thumb still gets nearly all five stars.
			local walls, stars = 0, 0
			for seed = 1, 30 do
				local way = Rules.plan({ id = 1, seed = seed, base = Laws.metres(1.95), crew = {} })
				local course = Course.climb(way)
				for index, item in course.items do
					if item.toss then
						walls += 1
						local tally = Tally.new(way, function()
							return 1
						end)
						local leg = Leg.new({ plan = way, course = course, tally = tally })
						leg.Now, leg.Index, leg.X, leg.Y = item.t - 0.02, index, item.x, item.y
						tally.now = leg.Now
						local before = 0
						for _ = 1, 70 do
							leg:Step(1 / 60, item.x, item.y)
							for row = 1, leg.Count do
								if leg.Events[row].what == "star" and leg.Events[row].item.spare then
									before += 1
								end
							end
						end
						stars += before
					end
				end
			end
			expect(walls > 20).toBe(true)
			expect(stars / walls > 3.5).toBe(true)

			phone.play(c, flight, plan, { thumb = true }) -- through lumps and yarn, with their shadows
			expect(c:Problems()).toEqual({})
		end)

		it(
			"Big Mama's throw: no record is shouted and no nests stand, she still comes down with an egg",
			function()
				local function top(more)
					local h, p, c, flight = phone.start()
					local seen = { nests = 0, records = 0, egg = false, given = 0 }
					local held, quiet = 0, 0
					c.kernel:_cue("Flight.EggGiven"):Connect(function()
						seen.given += 1
					end)
					c.kernel:_cue("Flight.NestsShown"):Connect(function()
						seen.nests += 1
					end)
					local stage = c.kernel.Core.Stage
					local moment = stage.Moment
					stage.Moment = function(name, ...)
						seen.records += if name == "record" then 1 else 0
						return moment(name, ...)
					end
					more.base, more.seconds = 420, phone.SHORT
					local plan, ended = phone.launch(h, p, c, flight, more)
					phone.answer(c, flight, plan)
					phone.play(c, flight, plan, {
						each = function(inside)
							seen.egg = seen.egg or (inside.phase == "dive" and inside.egg ~= nil)
							if inside.phase == "gift" then
								quiet += 1 / 30
								held += if inside.flyer._egg then 1 / 30 else 0
							end
						end,
					})
					expect(#ended).toBe(1)
					expect(c:Problems()).toEqual({})
					return seen, ended[1], quiet, held
				end
				expect((top({}))).toEqual({ nests = 1, records = 1, egg = true, given = 0 })
				local seen, result, quiet, held = top({ opens = false, nest = false })
				expect(seen).toEqual({ nests = 0, records = 0, egg = true, given = 1 })
				expect({ math.abs(quiet - 2.5) < 0.12, held > 0.6 and held < 1.2 }).toEqual({ true, true })
				expect({ result.record, result.nest > 0 }).toEqual({ false, true })
				local _, _, longer = top({ opens = false, nest = false, quiet = 1.4 })
				expect(math.abs(longer - 3.9) < 0.12).toBe(true)
			end
		)

		it("a flight under the record says so when it is the best of the day, and only then", function()
			local function words(best: number, today: any): { string }
				local h, p, c, flight = phone.start()
				local save = h:Section(p, "Worlds")
				save.best = best
				save.today = today and { day = c.kernel:Now() // 86400 - today.ago, metres = today.metres }
				h.kernel.State:Dirty(p, { "profile", "Worlds" })
				h.kernel.State:FlushAll()
				c:Advance(0.5)
				local said = {}
				local function look(text: string)
					if c:HasText(text) and not table.find(said, text) then
						table.insert(said, text)
					end
				end
				local plan = phone.launch(h, p, c, flight, { base = 420, seconds = phone.SHORT })
				phone.answer(c, flight, plan)
				phone.play(c, flight, plan, {
					each = function()
						look("NEW RECORD!")
						look("BEST OF TODAY!")
					end,
				})
				expect(c:Problems()).toEqual({})
				return said
			end
			expect(words(10, nil)).toEqual({ "NEW RECORD!" })
			expect(words(5000, { ago = 0, metres = 200 })).toEqual({ "BEST OF TODAY!" })
			expect(words(5000, { ago = 0, metres = 4000 })).toEqual({})
			expect(words(5000, { ago = 1, metres = 200 })).toEqual({})
		end)
	end)
end
