-- The cord of a land: who may pull it, what comes of it for everybody, and that no two great things fall together.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Cords, Wonders = t.Shared("Hills", "Cords"), t.Content("Wonders")
	local Calendar, Hearts = t.Content("Calendar"), t.Content("Hearts")
	local HOUR = 3600
	local FROM = 1798200000 // HOUR * HOUR + 1500 -- twenty-five past: the clock has nothing to say for a while

	local function world(count)
		local h = t.TestKernel.new({
			startTime = FROM,
			systems = {
				"big",
				"bag",
				"land",
				"friends",
				"mount",
				"wild",
				"hold",
				"story",
				"home",
				"nests",
				"hills",
			},
		})
		local w: any = { h = h, players = {} }
		w.root = h.kernel.State:GlobalRoot("Hills")
		function w.now()
			return h.kernel.Clock.Unix()
		end
		function w.put(p, land)
			local row = Cords.ById[land]
			h:System("Mount"):Put(p, row.x + 30, h:System("Land"):Height(row.x + 30, row.z), row.z, "test")
		end
		for n = 1, count do
			local p = h:Join()
			h:Invoke(p, "Story.Seen", { step = "mama" })
			w.players[n] = p
		end
		function w.sews(p, land)
			for _, piece in Hearts.List do
				h:System("Story"):Sew(p, land, piece.id)
			end
			expect(h:System("Story"):Hearts(p, land)).toBe(Hearts.ENOUGH)
		end
		function w.pulls(p, land)
			w.put(p, land)
			h:Advance(3)
			return h:Call(p, "Hills.Cord", { land = land })
		end
		return w
	end

	describe("When a land may do it again", function()
		it("is after the notice, ten minutes after another, thirty after the same", function()
			local last = { till = 1000, land = { toon = 1000, plush = 200 } }
			expect(Cords.soonest(5000, "toon", last)).toBe(5000 + Cords.NOTICE)
			expect(Cords.soonest(1000, "plush", last)).toBe(1000 + Cords.SAME - 800)
			expect(Cords.soonest(1000, "jelly", last)).toBe(1000 + Cords.REST)
			expect(Cords.soonest(1000, "toon", last)).toBe(1000 + Cords.SAME)
		end)
	end)

	describe("The cord", function()
		it("wants ten hearts and somebody who is there, and goes once a real day", function()
			local w = world(1)
			local h, p = w.h, w.players[1]
			w.put(p, "toon")
			h:Advance(3)
			expect(h:Invoke(p, "Hills.Cord", { land = "toon" }).ok).toBe(false)
			w.sews(p, "toon")
			w.put(p, "plush")
			h:Advance(3)
			expect(h:Invoke(p, "Hills.Cord", { land = "toon" }).ok).toBe(false)
			expect(w.root.wonder).toBe(false)

			local at = w.pulls(p, "toon").at
			expect(at - w.now() >= Cords.NOTICE - 1 and at - w.now() <= Cords.WAIT).toBe(true)
			expect(h:Section(p, "Hills").pulls.toon).toBe(Calendar.day(w.now()))
			h:Advance(math.max(0, at - Cords.NOTICE - w.now()) + 2)
			expect(w.root.wonder.land).toBe("toon")
			expect(w.root.wonder.by).toBe(p.UserId)
			expect(w.root.next > w.root.wonder.till or w.root.next < w.root.wonder.at).toBe(true) -- no gong falls into it
			h:Advance(3)
			expect(h:Invoke(p, "Hills.Cord", { land = "toon" }).ok).toBe(false)
		end)

		it("is worth a flower and a treat for each guest who stays, and counts as seen", function()
			local w = world(3)
			local h, host = w.h, w.players[1]
			w.sews(host, "toon")
			local Bag, foods = h:System("Bag"), {}
			for _, food in t.Content("Foods").List do
				table.insert(foods, food.id)
			end
			local function treats()
				local n = 0
				for _, id in foods do
					n += Bag:Count(host, "treat", id)
				end
				return n
			end
			local before = treats()
			local at = w.pulls(host, "toon").at
			w.put(w.players[2], "toon")
			w.put(w.players[3], "plush") -- she has something else to do
			h:Advance(at - w.now() + Cords.STAYS + 8)
			expect(w.root.flowers.toon).toBe(1)
			expect(treats() - before).toBe(1)
			h:Advance(60) -- nobody pays twice
			expect(w.root.flowers.toon).toBe(1)
			expect(treats() - before).toBe(1)
			for n, saw in { true, true, false } do
				expect(h:Section(w.players[n], "Hills").wonders.toon ~= nil).toBe(saw)
			end
		end)

		it(
			"is not used up when the land has to rest longer than one may wait, and never two at once",
			function()
				local w = world(2)
				local h, a, b = w.h, w.players[1], w.players[2]
				w.sews(a, "toon")
				w.sews(b, "toon")
				w.sews(b, "jelly")
				local at = w.pulls(a, "toon").at
				local said = w.pulls(b, "toon") -- the same land: half an hour of rest
				expect(said.at).toBe(nil)
				expect(said.rest > Cords.WAIT).toBe(true)
				expect(h:Section(b, "Hills").pulls.toon).toBe(nil)
				-- Another land comes after it, as soon as the wait is short enough.
				local till = at + Wonders.ById.toon.long
				h:Advance(till - w.now() + 30)
				local later = w.pulls(b, "jelly").at
				expect(later >= till + Cords.REST).toBe(true)
				expect(h:Section(b, "Hills").pulls.jelly ~= nil).toBe(true)
				local was, seen = nil, {}
				for _ = 1, 400 do
					h:Advance(5)
					local one = w.root.wonder
					if one and one ~= was then
						if was then
							expect(one.at >= was.till + Cords.REST).toBe(true)
						end
						was = one
						table.insert(seen, one.land)
					end
				end
				expect(table.find(seen, "jelly") ~= nil).toBe(true)
			end
		)
	end)
end
