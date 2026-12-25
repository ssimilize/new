-- What goes wrong when a real day, a week or a land day turns while people play. The table of all clocks and the cures: previews/reports/midnight.md.
-- A case that begins with a number is a fault of that report and is red until it is mended; "sound:" cases hold already and must go on doing so.
local fs = require("@lune/fs")
local luau = require("@lune/luau")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Calendar, Lands, Opening = t.Content("Calendar"), t.Content("Lands"), t.Content("Opening")
	local HOUR, DAY, WEEK = 3600, 86400, 604800
	local TURN = (1800000000 // DAY) * DAY + 5 * HOUR -- a real day begins (05:00 UTC)
	local SATURDAY = (1800000000 // WEEK) * WEEK + 2 * DAY + 5 * HOUR -- 1970 began on a Thursday

	-- Two or more at home, with stand-ins for the neighbours (as in systems/home/tests/wake.spec.luau).
	local function homes(start: number)
		local at = {}
		local h = t.TestKernel.new({
			startTime = start,
			systems = { "big", "bag", "home" },
			stubs = {
				Land = {
					Height = function()
						return 0
					end,
				},
				Mount = {
					Where = function(_, p)
						return at[p.UserId]
					end,
					Near = function()
						return true
					end,
					Busy = function()
						return nil
					end,
					Fresh = function()
						return true
					end,
					Put = function(_, p, x, y, z)
						at[p.UserId] = { x = x, y = y, z = z }
					end,
				},
				Story = {
					Did = function(_, _, step)
						return step == "mama"
					end,
				},
				Friends = {
					List = function()
						return { "m1", "m2", "m3", "m4", "m5", "m6" }
					end,
					Team = function()
						return { "m1", "m2", "m3" }
					end,
					Get = function(_, _, id)
						return { line = "line_" .. id, stuff = "ink", coat = false, hat = false }
					end,
					Key = function(_, p, id)
						return "m_" .. p.UserId .. "_" .. string.sub(id, 2)
					end,
				},
			},
		})
		local function back(p, seconds)
			p = h:Rejoin(p, seconds)
			at[p.UserId] = { x = 0, y = 0, z = 60 }
			h:Advance(4)
			return p
		end
		local function open(p): number -- scenes of the night at her gate that nobody has helped with yet
			local n = 0
			for _, one in h:Session(p, "Home").pranks or {} do
				n += if one.done then 0 else 1
			end
			return n
		end
		return h, back, open
	end

	describe("The clocks", function()
		it("sound: a day turns at 05:00 UTC, also at New Year and in February, a week on Saturday", function()
			for _, unix in { 1798779600, 1803790800, 1835413200, 1835499600, TURN } do -- 1 Jan 27, 28 Feb 27, 29 Feb 28, 1 Mar 28
				expect(unix % DAY).toBe(5 * HOUR)
				expect(Calendar.day(unix) - Calendar.day(unix - 1)).toBe(1)
				expect(Calendar.day(unix + DAY - 1)).toBe(Calendar.day(unix))
			end
			expect(Calendar.week(SATURDAY) - Calendar.week(SATURDAY - 1)).toBe(1)
		end)

		it("8: the kernel's own day (ctx:Day) turns with the day of the game", function()
			local Context = t.Core("server", "Context")
			local function day(unix: number): number
				return Context.Day({
					Clock = {
						Now = function()
							return unix
						end,
					},
				})
			end
			expect(day(TURN) - day(TURN - 1)).toBe(1)
			expect(day(TURN - 4 * HOUR) - day(TURN - 6 * HOUR)).toBe(0)
		end)
	end)

	describe("Home", function()
		it("sound: whoever comes back the next morning finds two new scenes", function()
			local h, back, open = homes(TURN + HOUR)
			local p = h:Join()
			h:Advance(2)
			p = back(p, DAY)
			expect(open(p)).toBe(2)
		end)

		it("1: whoever plays on through 05:00 gets the scenes of the new day, too", function()
			local h, back, open = homes(TURN + HOUR)
			local p = h:Join()
			h:Advance(2)
			p = back(p, 16 * HOUR)
			expect(open(p)).toBe(2)
			for n = 1, 2 do
				h:Advance(2)
				h:Call(p, "Home.Prank", { n = n })
			end
			expect(open(p)).toBe(0)
			h.adapters.advance(DAY)
			h:Advance(120)
			expect(open(p)).toBe(2)
		end)

		it("1: whoever leaves at 04:59 and is back at 05:01 gets them, too", function()
			local h, back, open = homes(TURN - HOUR)
			local p = h:Join()
			h:Advance(HOUR - 60)
			p = back(p, 120)
			h:Advance(120)
			expect(open(p)).toBe(2)
		end)

		local function lanterns(late: boolean): boolean
			local h, back = homes(TURN + HOUR)
			local a, b = h:Join(), h:Join()
			h:Advance(4)
			local function befriend()
				h.adapters.friends[a.UserId] = { [b.UserId] = true }
				h.adapters.friends[b.UserId] = { [a.UserId] = true }
			end
			if late then
				befriend()
				b = back(b, HOUR)
			else
				local other
				h, back = homes(TURN + HOUR)
				a = h:Join()
				other = a.UserId + 1
				h.adapters.friends[a.UserId] = { [other] = true }
				h.adapters.friends[other] = { [a.UserId] = true }
				h:Advance(4)
				b = h:Join(other)
				h:Advance(4)
			end
			return (h:Session(b, "Home").friends or {})["u" .. a.UserId] == true
		end
		it("sound: two friends on Roblox see each other's lantern", function()
			expect(lanterns(false)).toBe(true)
		end)
		it("3: two who become friends after they have met here once see it as well", function()
			expect(lanterns(true)).toBe(true)
		end)
	end)

	describe("Folk", function()
		local World = require("../../systems/folk/tests/World")
		local function row(start: number): (number, number)
			local w = World.new(t, { start = start })
			local p = w:Join()
			w.h:Advance(2)
			local fire = w.h:Client(p).global.Folk.camps.toon
			w.at[p] = { x = fire.x + 5, z = fire.z }
			w.pool[p] = 4
			w.h:Call(p, "Folk.Greet", { who = "camp_toon" })
			w:End(true)
			w.h:Advance(2)
			local before = w.h:Section(p, "Folk").row.now
			w.h:Advance(70)
			return before, w.h:Section(p, "Folk").row.now
		end
		it("sound: a row from fire to fire lasts as long as she sits there", function()
			expect({ row(TURN + HOUR) }).toEqual({ 1, 1 })
		end)
		it("5: it does not end at 05:00 under somebody who sits there", function()
			expect({ row(TURN - 60) }).toEqual({ 1, 1 })
		end)

		it("4: a Muchling walks on when the day of the land turns, it is not suddenly elsewhere", function()
			local Cast = t.Shared("Folk", "Cast")
			local midnight = (TURN // Lands.DAY + 1) * Lands.DAY
			local w = World.new(t, { start = midnight - 3 })
			w:Join()
			local Folk = w.h:System("Folk")
			local was, far, jumps = {}, {}, 0
			for who in Cast.Muchlings do
				local x, z = Folk:Where(who)
				was[who] = { x = x, z = z }
			end
			w.h:Advance(6)
			for who, at in was do
				local x, z = Folk:Where(who)
				local studs = math.sqrt((x - at.x) ^ 2 + (z - at.z) ^ 2)
				if studs > 60 then
					jumps += 1
					table.insert(far, `{who} {math.round(studs)}`)
				end
			end
			table.sort(far)
			expect({ jumps, far }).toEqual({ 0, {} }) -- six seconds: at most sixty studs
		end)
	end)

	describe("The lost egg", function()
		local function given(early: number): number
			local Rules = t.Shared("Tasks", "Rules")
			local turn = TURN
			while Rules.egg("toon", turn - 1) ~= "drain" or Rules.egg("toon", turn) == "drain" do
				turn += DAY
			end
			local World = require("../../systems/tasks/tests/World")(t)
			local w, n = World.make(), 0
			w.stubs.Nests = {
				Give = function()
					n += 1
					return "e" .. n
				end,
			}
			w:Use(t.TestKernel.new({ systems = World.SYSTEMS, stubs = w.stubs, startTime = turn - early }))
			local p, place = w:Join(3), w.Tasks:Place("drain")
			w:Go(p, place.x, place.z)
			w:Size(p, 0)
			w.h:Call(p, "Tasks.Begin", { task = "drain" })
			w:Play(p, "drain", 40)
			return n
		end
		it("sound: it goes with whoever has been in its hole", function()
			expect(given(HOUR)).toBe(1)
		end)
		it("6: also when it is 05:00 while she is in there and sees it", function()
			expect(given(1)).toBe(1)
		end)
	end)

	describe("The stars of the great things", function()
		it("sound: the first of a day is worth more, and the next day again", function()
			local Pay, days = t.Shared("Hills", "Pay"), {}
			expect({ (Pay.take("gong", days, 7)), (Pay.take("gong", days, 7)), (Pay.take("gong", days, 8)) }).toEqual({
				500,
				150,
				500,
			})
		end)
		it("9: a clock that jumps back over 05:00 does not make a second first one", function()
			local Pay, days = t.Shared("Hills", "Pay"), {}
			expect({ (Pay.take("gong", days, 8)), (Pay.take("gong", days, 7)), (Pay.take("gong", days, 8)) }).toEqual({
				500,
				150,
				150,
			})
		end)
	end)

	describe("A server that runs for days", function()
		it("10: forgets whose noses have touched when they have gone", function()
			local Noses = t.Server("Mount", "Noses")
			local now, here = TURN, {}
			local ctx = {
				Net = { FireAll = function() end },
				Bus = { Publish = function() end },
			}
			function ctx:Exact()
				return now
			end
			function ctx:Players()
				return here
			end
			function ctx:GetSystem()
				return { Shine = function() end }
			end
			local at = {}
			local noses = Noses.new(ctx, function(p)
				return at[p]
			end)
			for n = 1, 200 do
				local a, b = { UserId = 2 * n }, { UserId = 2 * n + 1 }
				at[a], at[b] = { x = 0, z = 0, tall = 4 }, { x = 1, z = 0, tall = 4 }
				here = { a, b }
				noses:Look()
				here = {}
				noses:Gone(a)
				noses:Gone(b)
				now += 2 * Lands.DAY
			end
			local left = 0
			for _ in noses.paid do
				left += 1
			end
			expect(left <= 1).toBe(true)
		end)
	end)

	describe("Dreams of the week", function()
		-- The world of its own spec, which is local there.
		local function dreams()
			local text = fs.readFile("systems/dreams/tests/server.spec.luau")
			local cut = string.find(text, "\n\tlocal IDS =", 1, true)
			assert(cut, "systems/dreams/tests/server.spec.luau has another shape now")
			local chunk = string.sub(text, 1, cut) .. "\tt.DreamWorld = world\nend\n"
			luau.load(chunk, { debugName = "@systems/dreams/tests/server.spec" })()(t)
			return t.DreamWorld()
		end
		it(
			"7: friends who finish last week's dream after Saturday 05:00 keep the depth of the new one",
			function()
				local w = dreams()
				local p, q = w.join(9), w.join(9)
				w.friends(p, q)
				w.notes.site[p], w.notes.site[q] = { x = 0, z = 0 }, { x = 0, z = 0 }
				local clock = w.h.adapters.Clock
				w.h.adapters.advance((SATURDAY - 5 - clock.Unix()) % WEEK)
				local ids = { ids = { "m1", "m2", "m3" }, week = true }
				local old = w.h:Call(p, "Dreams.Begin", ids).dream
				w.h:Advance(8)
				local new = w.h:Call(q, "Dreams.Begin", ids).dream
				local week = Calendar.week(clock.Unix())
				expect({ w.row(p).week, w.row(q).week }).toEqual({ week - 1, week })
				local function floor(rider, id, n)
					w.solve(rider)
					w.h:Advance(26)
					w.door(rider, 0)
					w.h:Call(rider, "Dreams.Reach", { dream = id, floor = n, door = 0 })
				end
				floor(q, new, 2)
				w.h:Call(q, "Dreams.Wake")
				expect(w.h:Section(q, "Dreams").week).toEqual({ id = week, depth = 1 })
				w.h:Advance(3)
				w.h:Call(q, "Dreams.Enter", { dream = old })
				w.stand(q, w.made(q).rooms[1], 0, 0)
				w.h:Advance(1)
				w.stand(q, w.made(q).rooms[1], 0, t.Shared("Dreams", "Config").ROOM.long / 2)
				w.h:Advance(1)
				floor(p, old, 2)
				w.h:Invoke(q, "Dreams.Wake") -- fault 11 may answer with an error here; what she keeps is written before it
				expect(w.h:Section(q, "Dreams").week).toEqual({ id = week, depth = 1 })
			end
		)
	end)

	describe("Dreams of the week, whoever goes first", function()
		it(
			"11: a friend may leave it while another dreams on: the server finds what the other can do",
			function()
				local Make, Solver, Weekly =
					t.Shared("Dreams", "Make"), t.Shared("Dreams", "Solver"), t.Shared("Dreams", "Weekly")
				local errors, rooms = 0, 0
				for week = 2900, 2925 do
					local dream = Weekly.of(week)
					dream.kit = Weekly.kit()
					local made = Make.floor(dream, 1, 1)
					for _, room in made.rooms do
						rooms += 1
						errors += if pcall(Solver.ways, room, made.troubles, Weekly.kit()) then 0 else 1 -- as server/init.luau, wake
					end
				end
				expect({ rooms > 0, errors }).toEqual({ true, 0 })
			end
		)
	end)

	describe("What opens", function()
		it(
			"sound: the giants, the nights and the dreams open for a server that has run since yesterday",
			function()
				for _, id in { "dusk", "night", "dreams", "small_cup" } do
					local day = Opening.ById[id].day
					Opening.pretend(day - 1)
					local before = Opening.open(id, TURN)
					Opening.pretend(day)
					local after = Opening.open(id, TURN)
					Opening.pretend(nil)
					expect({ id, before, after }).toEqual({ id, false, true })
				end
			end
		)
		it("2: a land that opens today is there, or the map still says when it comes", function()
			local row = Opening.ById.painted
			local built = row.built
			row.built = true -- as on the day it is ready
			local ok, err = pcall(function()
				Opening.pretend(row.day - 1)
				Lands.choose(Opening.lands(TURN)) -- boot/server/Main.server.luau, once for each server
				local function told()
					for _, one in Opening.next(TURN, 99) do -- systems/hud Screens/Map.luau, mornings()
						if one.id == "painted" then
							return true
						end
					end
					return Lands.open("painted")
				end
				expect(told()).toBe(true)
				Opening.pretend(row.day)
				expect(told()).toBe(true)
			end)
			row.built = built
			Opening.pretend(nil)
			Lands.choose(Lands.FIRST)
			assert(ok, err)
		end)
	end)
end
