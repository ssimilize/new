-- The cord of a land: who may pull it, what comes of it for everybody, and that no two great things fall together.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Cords = t.Shared("Hills", "Cords")
	local Calendar, Hearts = t.Content("Calendar"), t.Content("Hearts")
	local known = require("./Known")
	local HOUR = t.Content("Wonders").HOUR
	local FROM = 1798200000 // HOUR * HOUR + t.Content("Wonders").FIRST + HOUR / 2 - 300 -- the clock has nothing to say for a while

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
			known(h, p)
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
		it("is after the notice, eleven minutes after another, thirty after the same", function()
			local last = { till = 1000, land = { toon = 1000, plush = 200 } }
			expect(Cords.soonest(5000, "toon", last)).toBe(5000 + Cords.NOTICE)
			expect(Cords.soonest(1000, "plush", last)).toBe(1000 + Cords.SAME - 800)
			expect(Cords.soonest(1000, "jelly", last)).toBe(1000 + Cords.REST)
			expect(Cords.soonest(1000, "toon", last)).toBe(1000 + Cords.SAME)
		end)

		it("is the turn of the land with the most hands, of those that are ready", function()
			local free = { toon = 100, plush = 100, jelly = 900 }
			local function first(hands)
				return Cords.first(100, hands, function(land)
					return free[land]
				end)
			end
			expect(first({})).toBe(nil)
			expect(first({ toon = {} })).toBe(nil)
			expect(first({ toon = { 1 }, plush = { 2, 3 } })).toBe("plush")
			expect(first({ toon = { 1 }, jelly = { 2, 3 } })).toBe("toon")
			expect(first({ jelly = { 2, 3 } })).toBe(nil)
		end)
	end)

	describe("The ten threads", function()
		local function sew(...)
			local bits = 0
			for _, id in { ... } do
				bits = Hearts.sew(bits, id)
			end
			return bits
		end

		it("are one for each kind of heart, and lit as soon as that heart is whole", function()
			local kinds = {}
			for _, piece in Hearts.List do
				kinds[string.match(piece.id, "^%a+")] = true
			end
			for _, kind in Cords.KINDS do
				expect(kinds[kind]).toBe(true)
				kinds[kind] = nil
			end
			expect(next(kinds)).toBe(nil)
			expect(Cords.lit(0)).toBe(0)
			expect(Cords.lit(sew("wrong1"))).toBe(0) -- half a heart
			local bits = Cords.lit(sew("wrong1", "wrong3", "champion2", "hill"))
			for n = 1, 10 do
				expect(Cords.has(bits, n)).toBe(n == 2 or n == 3 or n == 6)
			end
		end)

		it("all shine for a full patch, also for one that has left four hearts out", function()
			local bits = sew("baron", "wrong1", "wrong2", "wrong3", "champion1", "champion2", "champion3")
			bits = bit32.bor(bits, sew("hill", "game", "shape", "rain1", "rain2"))
			expect(Hearts.count(bits) >= 9).toBe(true)
			expect(Cords.lit(bits) ~= Cords.ALL).toBe(true)
			for n = 1, 8 do
				bits = Hearts.sew(bits, "rain" .. n)
			end
			expect(Hearts.count(bits)).toBe(Hearts.ENOUGH)
			expect(Cords.lit(bits)).toBe(Cords.ALL)
		end)
	end)

	describe("The cord", function()
		it("falls for two friends who have ten different hearts together, and pays both", function()
			local w = world(2)
			local h, a, b = w.h, w.players[1], w.players[2]
			local Story, Bag = h:System("Story"), h:System("Bag")
			local hers = { baron = true, wrong = true, hole = true, hill = true }
			for _, piece in Hearts.List do
				local mine = hers[string.match(piece.id, "^%a+")] == true
				Story:Sew(if mine then a else b, "toon", piece.id)
			end
			-- b has far more than ten: she would do it alone. Without her champions and her weathers she would not.
			local save = h:Section(b, "Story")
			local bits = 0
			for _, id in { "champion1", "family1", "family2", "family3", "family4", "game", "shape" } do
				bits = Hearts.sew(bits, id)
			end
			for n = 1, 4 do
				bits = Hearts.sew(Hearts.sew(bits, "rain" .. n), "dream" .. n)
			end
			save.sewn.toon = bits
			h:Advance(6)
			expect(w.root.reach.toon).toBe(true)
			expect(w.pulls(a, "toon").at).toBe(nil)
			expect(w.root.threads.toon).toBe(1 + 2 + 16 + 32)
			expect(w.root.could.toon["3"]).toBe(b.UserId)
			expect(w.root.could.toon["1"]).toBe(nil)
			h:Advance(60)
			expect(w.root.hands.toon).toEqual({ a.UserId }) -- alone she waits, and nothing is used up
			local stars = { Bag:Count(a, "star"), Bag:Count(b, "star") }
			local at = w.pulls(b, "toon").at
			expect(at ~= nil).toBe(true)
			expect(w.root.threads.toon).toBe(Cords.ALL)
			h:Advance(at - w.now() + 2)
			expect(w.root.wonder.by).toEqual({ a.UserId, b.UserId })
			expect(w.root.threads.toon).toBe(0)
			for n, p in { a, b } do
				expect(h:Section(p, "Hills").pulls.toon).toBe(Calendar.day(w.now()))
				expect(Bag:Count(p, "star")).toBe(stars[n] + 500)
			end
		end)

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
			expect(math.abs(at - w.now() - Cords.NOTICE) < 3).toBe(true)
			expect(w.root.wonder.land).toBe("toon")
			expect(w.root.wonder.by).toBe(true)
			expect(w.root.hands.toon).toEqual({ p.UserId })
			expect(w.root.next > w.root.wonder.till or w.root.next + 420 < w.root.wonder.at).toBe(true) -- no gong falls into it
			expect(h:Section(p, "Hills").pulls.toon).toBe(nil) -- not before it goes
			h:Advance(at - w.now() + 2)
			expect(h:Section(p, "Hills").pulls.toon).toBe(Calendar.day(w.now()))
			expect(w.root.wonder.by).toEqual({ p.UserId })
			expect(w.root.hands.toon).toEqual({})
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
			w.put(host, "jelly")
			w.put(w.players[2], "toon")
			w.put(w.players[3], "plush") -- she has something else to do
			h:Advance(at - w.now() + Cords.STAYS + 3)
			expect(w.root.flowers.toon).toBe(1)
			expect(treats() - before).toBe(1)
			h:Advance(60) -- nobody pays twice, but the folk come: three people are few
			expect(w.root.flowers.toon).toBe(Cords.FOLK)
			expect(treats() - before).toBe(Cords.TREATS)
			for n, saw in { false, true, false } do
				expect(h:Section(w.players[n], "Hills").wonders.toon ~= nil).toBe(saw)
			end
		end)

		it(
			"keeps every hand until the land can: the next wonder is that of all, and whoever leaves has used up nothing",
			function()
				local w = world(4)
				local h, a, b, c, d = w.h, w.players[1], w.players[2], w.players[3], w.players[4]
				for _, p in w.players do
					w.sews(p, "toon")
				end
				w.sews(b, "jelly")
				local at = w.pulls(a, "toon").at
				h:Advance(at - w.now() + 5)
				local till = w.root.wonder.till
				for _, p in { b, c, d } do
					local said = w.pulls(p, "toon")
					expect(said.at).toBe(nil)
					expect(said.rest >= till + Cords.SAME).toBe(true)
				end
				expect(w.root.hands.toon).toEqual({ b.UserId, c.UserId, d.UserId })
				w.pulls(b, "jelly") -- one hand here, three there; but this land has not slept yet
				h:Leave(d)
				expect(w.root.hands.toon).toEqual({ b.UserId, c.UserId })
				local was, seen = w.root.wonder, {}
				for _ = 1, 700 do
					h:Advance(5)
					local one = w.root.wonder
					if one and one.at ~= was.at then
						expect(one.at >= was.till + Cords.REST).toBe(true)
						was = one
					end
					if one and type(one.by) == "table" and seen[one.land] == nil and one.at > till then
						seen[one.land] = one.by
					end
					if seen.toon and seen.jelly then
						break
					end
				end
				expect(seen.jelly).toEqual({ b.UserId })
				expect(seen.toon).toEqual({ b.UserId, c.UserId })
			end
		)
	end)
end
