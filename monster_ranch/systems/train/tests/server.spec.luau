-- The whole story on a server: alone, together, twenty of them, somebody who leaves in the middle, and whoever wants to cheat.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local Config, Room, Plan =
		t.Shared("Train", "Config"), t.Shared("Train", "Room"), t.Shared("Train", "Plan")

	local function small(w)
		local n = 0
		for key in w.Train:Now().got do
			n += if w.Big:Size(key) == 0 then 1 else 0
		end
		return n
	end

	describe("The train on a server", function()
		it(
			"draws in the houses, is stopped by eight lights, crossed alone, and gives everything back",
			function()
				local w = World.new()
				w:Off()
				local p = w:Join(3)
				local see = w.Train:Come("toon", nil, { "sleep", "jars", "loot" })
				local count = 0
				for _ in see.taken do
					count += 1
				end
				expect(count >= 6).toBe(true)
				w:Until(function()
					return small(w) == count
				end, 60)
				w:Size(p, 2)
				local before = select(2, t.Shared("Train", "Run").at(see.run, w:Now()))
				w:Until(function()
					w:Beside(p, -Config.NOSE - 6)
					return see.stood
				end, 60)
				expect(before > 8).toBe(true)
				expect(see.lights + see.folk).toBe(8)
				w:Size(p, 1)
				w:Beside(p, Config.TAIL + 2)
				w.h:Advance(0.5)
				expect(w.Train:Inside(p)).toBe(true)
				expect(w.Mount:Where(p).y).toBe(Config.UNDER)
				local stars = w.Bag:Count(p, "star")
				w:Ride(p)
				expect(see.phase).toBe("popped")
				w.h:Advance(Config.POP.hold + 0.5)
				expect(w.Train:Inside(p)).toBe(false)
				expect(w.Mount:Where(p).y > -20).toBe(true)
				expect(w.Big:Size(w.Mount:Lead(p))).toBe(3)
				expect(w.Bag:Count(p, "star") - stars).toBe(Config.STARS)
				w.h:Advance(12)
				for key in see.taken do
					expect({ key, w.Big:Size(key) }).toEqual({ key, 2 })
				end
				w.h:Advance(Config.GONE + 90)
				expect(w.Train:Now()).toBeNil()
				expect(w.Big:Size(w.Mount:Lead(p)) < 3).toBe(true)
				expect(w.h.kernel.State:GlobalRoot("Train").left ~= false).toBe(true)
				-- once more on the same day: for fun
				w.Train:Come("toon", nil, { "loot", "sleep", "jars" })
				w:Size(p, 1)
				w.h:Advance(2)
				w:Beside(p, Config.TAIL + 2)
				w:Live(0.4)
				local rich = w.Bag:Count(p, "star")
				w:Ride(p)
				w.h:Advance(5)
				expect(w.Bag:Count(p, "star")).toBe(rich)
			end
		)

		it("the other three wagons: upside down, the kitchen and the stoker, crossed alone", function()
			local w = World.new()
			local p = w:Join(3)
			local see = w.Train:Come("jelly", nil, { "upside", "kitchen", "stoker" })
			w:Size(p, 1)
			w.h:Advance(3)
			w:Beside(p, Config.TAIL + 2)
			w:Live(0.4)
			expect(w.Train:Inside(p)).toBe(true)
			w:Ride(p)
			expect(see.phase).toBe("popped")
			expect(see.inside.rooms.r2.got).toBe(6)
			expect(see.inside.rooms.r3.n).toBe(3)
		end)

		it(
			"two share the work and the light; whoever leaves in the middle takes nothing away and gets her lights back",
			function()
				local w = World.new()
				local a, b = w:Join(8), w:Join(1)
				local see = w.Train:Come("plush", nil, { "loot", "jars", "sleep" })
				w.h:Advance(3)
				for _, p in { a, b } do
					w:Size(p, 1)
					w:Beside(p, Config.TAIL + 1)
				end
				w:Live(0.4)
				expect(w.Train:Inside(a) and w.Train:Inside(b)).toBe(true)
				expect({ w.Big:Free(a), w.Big:Free(b) }).toEqual({ 1, 1 })
				-- a takes something and is gone
				local thing = see.inside.rooms.r1.things[1]
				w:Size(a, thing.size)
				local x, z = Room.out("plush", thing.x, thing.z)
				w.Mount:Put(a, x, Config.UNDER, z, "test")
				w:Live(0.4)
				expect(thing.by).toBe("u" .. a.UserId)
				w.h:Call(a, "Train.Leave")
				w:Live(0.4)
				expect(thing.by).toBe(false)
				expect({ w.Train:Inside(a), w.Mount:Where(a).y > -20, w.Big:Pool(a) }).toEqual({
					false,
					true,
					8,
				})
				w:Ride(b)
				expect(see.phase).toBe("popped")
				w.h:Advance(4)
				expect(w.Bag:Count(b, "star") >= Config.STARS).toBe(true)
			end
		)

		it("holds twenty round him and six inside, and a server on which everybody leaves goes on", function()
			local w = World.new()
			local all = {}
			for n = 1, 20 do
				all[n] = w:Join(1)
			end
			w.Train:Come("jelly")
			w.h:Advance(4)
			for _, p in all do
				w:Size(p, 1)
				w:Beside(p, Config.TAIL + 1)
			end
			w:Live(0.4)
			local n = 0
			for _, p in all do
				n += if w.Train:Inside(p) then 1 else 0
			end
			expect(n).toBe(Config.PLACES)
			w:Until(function()
				for i = 7, 20 do
					w:Beside(all[i], -Config.NOSE - 9, (i - 13) * 0.4)
				end
				return w.Train:Now().lights >= 8
			end, 3)
			for _, p in all do
				w.h:Leave(p)
			end
			w.h:Advance(Config.OVER)
			expect(w.Train:Now()).toBeNil()
		end)

		it(
			"nobody comes: the folk hold up their houses until sunrise, and one light makes a house of it",
			function()
				local w = World.new()
				local p = w:Join(3)
				w.Train:Come("toon")
				w:Until(function()
					return not w.Train:Now()
				end, Config.LONG + 160)
				local box = w.h.kernel.State:GlobalRoot("Train").box
				expect(#box.rows >= 6).toBe(true)
				local row = box.rows[2]
				expect(w.Big:Size(row.key)).toBe(0)
				w:Go(p, row.x + 10, row.z)
				w.h:Call(p, "Big.Size", { key = "r_box_2", size = 1 })
				w:Live(0.4)
				expect({ row.home, w.Big:Size(row.key), w.Big:Free(p) }).toEqual({
					true,
					2,
					3 - (w.Big:Size(w.Mount:Lead(p)) == 1 and 1 or 0),
				})
				w.h:Advance(box.till - w:Now() + 2)
				for _, one in box.rows do
					expect({ one.key, w.Big:Size(one.key) }).toEqual({ one.key, 2 })
				end
				expect(w.h.kernel.State:GlobalRoot("Train").box).toBe(false)
			end
		)

		it(
			"the laziest cheat: walls are walls, a cast from the first wagon is no hiccup, a horse that says it is a kitten is a horse",
			function()
				local w = World.new()
				local p = w:Join(3)
				local see = w.Train:Come("toon", nil, { "sleep", "jars", "loot" })
				w.h:Advance(3)
				w:Size(p, 2)
				w:Beside(p, Config.TAIL + 1)
				w:Live(0.4)
				expect(w.Train:Inside(p)).toBe(false) -- a house does not fit in
				w:Size(p, 1)
				w:Beside(p, Config.TAIL + 1)
				w:Live(0.4)
				expect(w.Train:Inside(p)).toBe(true)
				local x, z = Room.out("toon", 0, Room.start(4) + 20)
				w.Mount:Put(p, x, Config.UNDER, z, "test")
				w.h:Call(p, "Powers.Cast", { x = x, z = z + 5 })
				w:Live(0.4)
				expect(see.inside.engine.n).toBe(0)
				local _, ahead = Room.into("toon", 0, w.Mount:Where(p).z)
				expect(ahead < Plan.gate(see.inside)).toBe(true)
				expect(see.inside.room).toBe(1)
			end
		)

		it("held, he is gone before a wonder begins that the land has told already", function()
			local w = World.new()
			local came = nil
			w.h.kernel.Bus:Subscribe("Train.Came", function()
				came = came or w.Train:Now()
			end)
			w.h:Advance(Config.EVERY + 1000)
			if not came then
				return -- his day has not come
			end
			w:Until(function()
				return w.Train:Now() == nil
			end, Config.OVER + 200)
			-- The next time somebody stands in his way, and the Hills have no more time to give: a wonder follows two minutes after his.
			came = nil
			w:Until(function()
				return came ~= nil
			end, Config.EVERY + 1000)
			local p = w:Join(3)
			w:Size(p, 2)
			local Hills, given = w.h:System("Hills"), 0
			function Hills:Claim(from, long)
				given += if long == 0 then 1 else 0
				return if long == 0 then from else from + 700
			end
			w:Until(function()
				local see = w.Train:Now()
				if not see or w:Now() - see.at > Config.LONG + 60 + 110 then
					return true
				end
				w:Beside(p, -Config.NOSE - 6)
				return false
			end, Config.LONG + 300)
			expect({ w.Train:Now() == nil, given >= 1 }).toEqual({ true, true })
		end)

		it("makes room for a Hill that is warmed already, and comes after her", function()
			local w, came, his = World.new(), nil, nil
			w.h.kernel.Bus:Subscribe("Train.Came", function()
				came = came or w.Train:Now().at
			end)
			local Hills = w.h:System("Hills")
			local claim = Hills.Claim
			function Hills:Claim(from, long, who, how)
				local at = claim(self, from, long, who, how)
				his = if who == "train" and long > 0 then at else his
				return at
			end
			w:Until(function()
				return his ~= nil and his - w:Now() > Config.TOLD + 20 -- he has not whistled yet
			end, 2 * Config.EVERY)
			came = nil
			local hers = claim(Hills, his + 20, 480, "warm", { first = true })
			w:Until(function()
				return came ~= nil
			end, 3000)
			expect({ hers < his + 30, came >= hers + 480, came - hers < 480 + 1300 }).toEqual({
				true,
				true,
				true,
			})
		end)

		it("comes by himself after every fifth gong, to one land after the other", function()
			local row = t.Shared
			for _, one in t.Content("Opening").List do
				row = if one.id == "train" then one else row
			end
			if not row.built then
				return -- his day has not come: the client is not finished
			end
			local w = World.new()
			local lands = {}
			w.h.kernel.Bus:Subscribe("Train.Came", function(_, news)
				table.insert(lands, news.land)
			end)
			w.h:Advance(3 * Config.EVERY + 1000)
			expect(#lands >= 3).toBe(true)
			expect(lands[1] ~= lands[2] and lands[2] ~= lands[3]).toBe(true)
		end)
	end)
end
