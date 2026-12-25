--[[
	previews/reports/bugs_server_hills.md: the faults of the Hills, dusk, walk and plush servers, one case each. A case says what should be true:
	it is red until its row is mended. The controls beside them are green.
]]
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Event, Clock = t.Shared("Hills", "Event"), t.Shared("Hills", "Clock")
	local Config, Round = t.Shared("Hills", "Config"), t.Shared("Hills", "Round")
	local Wonders, Calendar, Lands = t.Content("Wonders"), t.Content("Calendar"), t.Content("Lands")
	local Bots = require("../../systems/hills/tests/bots")(t)
	local HOUR, HALF = Wonders.HOUR, Wonders.HOUR / 2 -- from one wonder to the next (D169)
	local FROM = 1797000000 // HOUR * HOUR + Wonders.FIRST
	local LONG = Clock.rows[1].long
	local LAND =
		{ "big", "bag", "land", "friends", "mount", "wild", "hold", "story", "home", "nests", "hills" }

	local function with(...)
		local list = table.clone(LAND)
		for _, id in { ... } do
			table.insert(list, id)
		end
		return list
	end

	-- A dusk that is due soon after the middle between two hours, when the dog gets up for somebody who has not seen him this week.
	local function dusk(land: string): (number, number)
		local Visit = t.Shared("Dusk", "Visit")
		local at = FROM
		while true do
			local due = Visit.due(at)
			local slot = due - (due - FROM - HALF) % HOUR
			local list = Wonders.of(Calendar.day(slot))
			if due - slot < 600 and #list == 1 and list[1] == land then
				return slot, due
			end
			at = due + 1
		end
	end

	-- He books his time twenty minutes ahead, so the wonder that was to come just before him waits until he has gone.
	local function evening(land: string)
		local slot, due = dusk(land)
		local h = t.TestKernel.new({ startTime = slot - 400, systems = with("dusk") })
		require("../../systems/hills/tests/Known")(h, h:Join())
		local root = h.kernel.State:GlobalRoot("Hills")
		h:Advance(due + 30 - h.kernel.Clock.Unix())
		expect(h:System("Dusk"):Now() and h:System("Dusk"):Now().at < due + 60).toBe(true) -- he keeps his sunset
		h:Advance(100)
		local away = root.next - h.kernel.Clock.Unix()
		if away > 2 * HOUR then
			error("the next gong is " .. math.floor(away / HOUR * 10) / 10 .. " hours away")
		end
		local waits = 0
		while not (root.wonder and root.wonder.land == land) and waits < HOUR do
			h:Advance(10)
			waits += 10
		end
		if waits >= HOUR then
			error("the wonder that had to wait for him never comes")
		end
		expect(root.wonder.at >= due + t.Shared("Dusk", "Config").LONG).toBe(true)
	end

	describe("Hills and dusk", function()
		it(
			"1: the giant keeps his sunset, the long wonder comes behind him, and the gong within two hours",
			function()
				evening("toon")
			end
		)

		it("1, control: the same with a short one", function()
			evening("jelly")
		end)
	end)

	-- One who plays the storm as a house, and others who only stand beside it as kittens.
	local function storm(idle: number)
		local row = Config.Rows[1]
		local bumps, caught = 0, 0
		local run = Bots.run(1 + idle, 8, 3, {
			row = row,
			play = function(b, see, _, now, dt)
				if b.user == 1 then
					return Bots.play(b, see, row, now, dt)
				end
				b.moved, b.pull, b.tap, b.size, b.lights = 0, 0, 0, 0, 0
				b.x, b.z = Event.at(see.leg, now)
				b.x += 60
			end,
			watch = function(event)
				if event.see.size == 2 and event.see.mood == "run" then
					caught = math.max(caught, event.see.caught)
				end
				return false
			end,
		})
		for _, fact in run.facts do
			bumps += if fact.what == "bump" then 1 else 0
		end
		return bumps, caught
	end

	describe("The event of a Hill", function()
		it("2: a kitten that only looks on does not end the storm for the one house that plays", function()
			local bumps = storm(1)
			expect(bumps >= 2).toBe(true)
		end)

		it("2, control: alone she stops it", function()
			expect((storm(0)) >= 2).toBe(true)
		end)

		it("3: is over before what was booked behind it begins", function()
			local run = Bots.run(1, 8, 3, {
				play = function(b, see, row, now, dt)
					if see.mood == "itch" and see.size == 3 and now < 60 then
						return Bots.play(b, see, row, now, dt)
					end
					b.moved, b.pull, b.tap = 0, 0, 0
				end,
			})
			-- Marvel:_soonest and :Claim begin at busy() + QUIET, busy() = woke + LONG.
			if run.seconds > LONG + Clock.QUIET then
				error(
					"it sleeps after " .. math.floor(run.seconds) .. " s, booked are " .. LONG + Clock.QUIET
				)
			end
		end)
	end)

	describe("The round of the friend Hill", function()
		it("4: no wonder of a land begins while its friend Hill walks there", function()
			-- Sunset is six minutes before the hour, and somebody who has the silver piece comes a little later: its walk ends after the hour.
			local slot, land = FROM, nil
			for _ = 1, 2000 do
				slot += HOUR
				land = Wonders.plan(slot - 200, 0, {})
				local row, late = Round.ById[land], slot - Wonders.NOTICE - 6
				if row and late - Round.due(late) < Round.LATE - 5 and Round.till(row, late) > slot + 5 then
					break
				end
				land = nil
			end
			expect(land ~= nil).toBe(true)
			local late = slot - Wonders.NOTICE - 6
			local h = t.TestKernel.new({ startTime = late - 60, systems = LAND })
			local p = h:Join()
			h:Invoke(p, "Story.Seen", { step = "mama" })
			h:Advance(late - 1 - h.kernel.Clock.Unix())
			h:System("Story"):AddHeart(p, land, 120, "test") -- silver comes on top of ten hearts
			h:System("Story"):Sew(p, land, "ride")
			local root = h.kernel.State:GlobalRoot("Hills")
			local both, walked = false, false
			for _ = 1, 360 do
				h:Advance(1)
				local now, wonder = h.kernel.Clock.Unix(), root.wonder
				walked = walked or root.rounds[land] ~= false
				both = both or root.rounds[land] and wonder and wonder.land == land and now >= wonder.at
			end
			expect(walked).toBe(true)
			expect(both or false).toBe(false)
		end)
	end)

	describe("Marvel", function()
		it(
			"5: what is booked behind somebody awake does not fall into a wonder that is told already",
			function()
				local now, global = 1000, {}
				local ctx = {
					Global = function()
						return global
					end,
					Exact = function()
						return now
					end,
					DirtyGlobal = function() end,
				}
				-- A gong at 1000 (rightly: the wonder is 700 away); the giant is due at 1130.
				local marvel = t.Server("Hills", "Marvel").new(ctx, {
					quiet = function() end,
					busy = function()
						return 1000 + LONG
					end,
				})
				global.wonder = { land = "toon", at = 1700, till = 1700 + Wonders.ById.toon.long }
				expect(marvel:Free(1000, LONG)).toBe(1000)
				local at = marvel:Claim(1130, 440)
				expect(at + 440 <= global.wonder.at or at >= global.wonder.till).toBe(true)
			end
		)
	end)

	describe("Walk", function()
		it("6: a giant whose player came back a moment ago keeps his bed for ten minutes", function()
			local h = t.TestKernel.new({ systems = with("walk") })
			local list = {}
			for n = 1, 5 do
				local p = h:Join()
				h:Call(p, "Story.Seen", { step = "mama" })
				h:Section(p, "Home").giant.at = 3
				h:Section(p, "Walk").walks = 1
				list[n] = p
			end
			h:Advance(3)
			for n = 1, 4 do
				h:Call(list[n], "Walk.Go", { land = "plush" })
				h:Advance(120)
			end
			for n = 1, 4 do
				list[n] = h:Rejoin(list[n], 2)
			end
			h:Advance(5)
			for n = 1, 4 do
				expect(h:System("Walk"):Land(list[n])).toBe("plush")
			end
			expect(h:Reject(list[5], "Walk.Go", { land = "plush" })).toBe("All beds are taken there.")
		end)
	end)

	-- The mother alone, on a shelf of her own.
	local function nursery(stays: boolean)
		local Plush, hour, spawned = t.Shared("Plush", "Config"), 8, 0
		local M = Plush.MOTHER
		local now, global, sessions, busy, one = 0, {}, {}, {}, nil
		local x, z = Plush.at(M.nest.x, M.nest.z)
		local a = { UserId = 1 }
		local where = { [a] = { x = x, y = 24 + M.nest.up, z = z } }
		local look
		local shelf = {
			ctx = {
				Global = function()
					return global
				end,
				DirtyGlobal = function() end,
				Exact = function()
					return now
				end,
				Session = function(_, p)
					sessions[p] = sessions[p] or {}
					return sessions[p]
				end,
				DirtySession = function() end,
			},
			Mount = {
				Where = function(_, p)
					return where[p]
				end,
				Take = function(_, p)
					busy[p] = true
					return true
				end,
				Give = function(_, p)
					busy[p] = nil
				end,
				Put = function(_, p, px, py, pz)
					where[p] = { x = px, y = py, z = pz }
				end,
			},
			Land = {
				Hour = function()
					return hour
				end,
				Floor = function()
					return 24
				end,
			},
			Wild = {
				RegisterWay = function(_, _, fn)
					look = fn
				end,
				Get = function()
					return one
				end,
				Spawn = function(_, row)
					one = row
					spawned += 1
					return "w"
				end,
				Remove = function()
					one = nil
				end,
				Tell = function() end,
			},
			has = function() end,
			tell = function() end,
			size = function()
				return 0
			end,
			anybody = function()
				return true
			end,
		}
		local mother = t.Server("Plush", "Mother").new(shelf)
		look()
		expect(spawned).toBe(1)
		mother:Take({ [a] = true })
		local function runs(seconds)
			for _ = 1, seconds do
				now += 1
				mother:Step(1, { [a] = { moves = false } })
			end
		end
		runs(60)
		if not stays then
			where[a] = { x = 0, y = 24, z = 0 }
			runs(1)
		end
		-- The next morning of the land.
		runs(Lands.DAY - 60)
		look()
		return spawned
	end

	describe("The mother of the plush land", function()
		it("7: comes again the next morning, also when somebody still sits in the nest", function()
			expect(nursery(true)).toBe(2)
		end)

		it("7, control: and when she has jumped off", function()
			expect(nursery(false)).toBe(2)
		end)
	end)

	-- Hide and seek alone, on a shelf of its own: the great round of a Saturday begins at `hour`, and again two hours later. She is found in the
	-- fourth look when `caught`.
	local function seeks(hour: number, caught: boolean): number
		local Seek = t.Shared("Plush", "Seek")
		local at = FROM - FROM % 86400 + hour * 3600
		while (Calendar.day(at) + 3) % 7 ~= 5 do
			at += 86400
		end
		-- The first one after that hour which is hers; the wonders keep a clock of their own (D169) and take turns with the dog of Toon.
		at += (Wonders.FIRST - at) % HOUR
		if Wonders.plan(at - 100, 0, {}) ~= "plush" then
			at += HOUR
		end
		expect((Wonders.plan(at - 100, 0, {}))).toBe("plush")
		expect((Wonders.plan(at + 2 * HOUR - 100, 0, {}))).toBe("plush")
		expect(Calendar.day(at)).toBe(Calendar.day(at + 2 * HOUR))
		local now, global, stars, p = at, {}, 0, { UserId = 1 }
		local save = { seek = { small = 0, week = 0 } }
		local L = t.Shared("Plush", "Config").LAND
		local place = { x = L.x + 300, y = 24, z = L.z + 300 }
		local hunt = t.Server("Plush", "Hunt").new({
			ctx = {
				Global = function()
					return global
				end,
				DirtyGlobal = function() end,
				Dirty = function() end,
				Exact = function()
					return now
				end,
				Now = function()
					return math.floor(now)
				end,
				Section = function()
					return save
				end,
				Bus = { Publish = function() end },
			},
			Bag = {
				Add = function(_, _, _, _, n)
					stars += n
					return n
				end,
			},
			Mount = {
				Where = function()
					return place
				end,
				Busy = function() end,
			},
			Land = {
				Rows = function()
					return {}
				end,
			},
			size = function()
				return 0
			end,
			tell = function() end,
			wave = function() end,
		})
		for _, began in { at, at + 2 * HOUR } do
			now = began
			Wonders.set({ land = "plush", at = began, till = began + Wonders.ById.plush.long })
			for _ = 1, 460 / 0.25 do
				now += 0.25
				local state = global.seek
				if
					caught
					and state
					and Seek.phase({ kind = "week", began = state.began }, now) == "seek"
					and state.n >= 4
				then
					place.x, place.z = L.x + state.x, L.z + state.z
				else
					place.x, place.z = L.x + 300, L.z + 300
				end
				hunt:Step(0.25, { [p] = { moves = true } })
			end
			expect(global.seek).toBe(false)
		end
		Wonders.set(false)
		return stars
	end

	describe("The game of the week", function()
		it("8: is paid once a real day, also when the first round of the day ends early", function()
			local once = seeks(7, true)
			expect(once > 0).toBe(true)
			expect(seeks(5, true)).toBe(once)
		end)
	end)
end
