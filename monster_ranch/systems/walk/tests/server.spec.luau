-- Who goes where, who has to wait, and what is left of it the next day. With the real big, home, land, mount and hills.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector3 = t.Roblox.Vector3
	local Line, Rules = t.Shared("Walk", "Line"), t.Shared("Walk", "Walk")
	local SYSTEMS = {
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
		"walk",
	}

	local function world(count)
		local w: any = { heard = {}, players = {} }
		local h = t.TestKernel.new({ systems = SYSTEMS })
		w.h = h
		w.Walk, w.Mount, w.Home, w.Hills =
			h:System("Walk"), h:System("Mount"), h:System("Home"), h:System("Hills")
		for _, topic in { "Walk.Left", "Walk.Stood", "Walk.Lay" } do
			h.kernel.Bus:Subscribe(topic, function(p, news)
				table.insert(w.heard, { topic, p, news })
			end)
		end
		for n = 1, count do
			w.players[n] = h:Join()
			h:Call(w.players[n], "Story.Seen", { step = "mama" }) -- as long as she sees a film he goes nowhere
			h:Section(w.players[n], "Home").giant.at = 3
			h:Section(w.players[n], "Walk").walks = 1 -- not his first
		end
		h:Advance(3)
		function w.at(p)
			return w.Walk:Row(p) and Rules.when(w.Walk:Row(p), h.kernel.Clock.Unix())
		end
		-- Until he sleeps again.
		function w.till(p)
			for n = 1, 500 do
				local at = w.at(p)
				if not at or at.act == "done" then
					h:Advance(2)
					return n
				end
				h:Advance(1)
			end
			error("he never arrives")
		end
		return w
	end

	describe("The walk of a ranch", function()
		it("begins by itself when he has got up, and ends in a bed of the nearest open land", function()
			local w = world(1)
			local p, h = w.players[1], w.h
			h:Section(p, "Walk").walks = 0
			expect(w.Home:Site(p) ~= nil).toBe(true)
			h.kernel.Bus:Publish("Home.Rises", p, { site = w.Home:Site(p).id })
			h:Advance(24)
			expect(w.heard[1][1]).toBe("Walk.Left")
			expect(w.at(p).act).toBe("rise")
			w.till(p)
			local last = w.heard[#w.heard]
			expect(last[1]).toBe("Walk.Lay")
			expect(last[3].first).toBe(true)
			expect(last[3].land ~= "toon").toBe(true)
			expect(w.Walk:Land(p)).toBe(last[3].land)
			expect(h:Section(p, "Walk").walks).toBe(1)
			expect(h:Section(p, "Walk").patches[last[3].land]).toBe(true)
			local bed, at = Line.place(last[3].bed), w.Walk:Frame(p).Position
			expect(math.abs(at.X - bed.x) + math.abs(at.Z - bed.z) < 0.1).toBe(true)
		end)

		it("carries whoever stands on him, and nobody else", function()
			local w = world(2)
			local p, below, h = w.players[1], w.players[2], w.h
			h:Call(p, "Walk.Go", { land = "plush" })
			h:Advance(30)
			local place = w.Walk:Frame(p) * Vector3.new(12, 0.5, -20)
			w.Mount:Put(p, place.X, place.Y, place.Z, "test")
			w.Mount:Put(below, place.X, 0, place.Z, "test")
			expect(#w.Walk:On(p)).toBe(1)
			expect(w.Walk:On(p)[1]).toBe(p)
		end)

		it("throws up whoever touches his tail, a guest too, and nobody who is somewhere else", function()
			local w = world(2)
			local p, guest, h = w.players[1], w.players[2], w.h
			h:Call(p, "Walk.Go", { land = "plush" })
			h:Advance(30)
			local far = w.Walk:Frame(p) * Vector3.new(0, 0, 160)
			w.Mount:Put(guest, far.X, 0, far.Z, "test")
			expect(h:Call(guest, "Walk.Tail", { user = p.UserId }).up).toBe(false)
			h:Advance(2)
			local tip = w.Walk:Frame(p) * Vector3.new(0, 0, -138)
			w.Mount:Put(guest, tip.X, 0, tip.Z, "test")
			expect(h:Call(guest, "Walk.Tail", { user = p.UserId }).up).toBe(true)
			-- As fast as he throws her she is believed.
			h:Advance(1)
			local to = w.Walk:Frame(p) * Vector3.new(0, 1, Rules.LAND)
			h:Call(guest, "Mount.Walk", { x = to.X, y = to.Y, z = to.Z, r = 0 })
			expect(#w.Walk:On(p)).toBe(1)
		end)

		it("goes quicker when half of those on board hum, and not for somebody on the ground", function()
			local w = world(2)
			local p, below, h = w.players[1], w.players[2], w.h
			h:Call(p, "Walk.Go", { land = "plush" })
			h:Advance(15)
			h:Call(below, "Walk.Hum", { on = true })
			h:Advance(2)
			expect(w.at(p).pace).toBe(Rules.PACE)
			local place = w.Walk:Frame(p) * Vector3.new(0, 0.5, 0)
			w.Mount:Put(p, place.X, place.Y, place.Z, "test")
			h:Call(p, "Walk.Hum", { on = true })
			h:Advance(2.5) -- he counts once a second
			expect(w.at(p).pace).toBe(Rules.HUM)
		end)

		it("is where he had gone to the next day, even for whoever left on the way", function()
			local w = world(1)
			local p, h = w.players[1], w.h
			h:Call(p, "Walk.Go", { land = "jelly" })
			h:Advance(20)
			local bed = h:Section(p, "Walk").bed
			p = h:Rejoin(p, 3600) or p
			h:Advance(3)
			expect(w.Walk:Land(p)).toBe("jelly")
			expect(w.at(p).act).toBe("done")
			expect(h:Section(p, "Walk").bed).toBe(bed)
			h:Advance(3)
			h:Call(p, "Walk.Go", { land = "toon" })
			w.till(p)
			expect(w.Walk:Row(p)).toBe(nil)
			expect(w.Walk:Land(p)).toBe("toon")
		end)

		it(
			"never gives one bed to two, and in a full land sends the one home who has slept longest",
			function()
				local w = world(5)
				local h = w.h
				for n = 1, 4 do
					h:Call(w.players[n], "Walk.Go", { land = "plush" })
					h:Advance(120)
				end
				local beds = {}
				for n = 1, 4 do
					local bed = h:Section(w.players[n], "Walk").bed
					expect(bed and beds[bed]).toBe(nil)
					beds[bed] = true
				end
				expect(h:Reject(w.players[5], "Walk.Go", { land = "plush" })).toBe(
					"All beds are taken there."
				)
				h:Advance(700)
				h:Call(w.players[5], "Walk.Go", { land = "plush" })
				h:Advance(700)
				expect(w.Walk:Land(w.players[5])).toBe("plush")
				local away = 0
				for n = 1, 4 do
					away += if w.Walk:Land(w.players[n]) == "plush" then 1 else 0
				end
				expect(away).toBe(3)
			end
		)

		it("lets nobody walk into another, and four at most are on their feet", function()
			local w = world(8)
			local h = w.h
			for n, p in w.players do
				h:Call(p, "Walk.Go", { land = if n % 2 == 0 then "plush" else "jelly" })
			end
			local least, most = math.huge, 0
			for _ = 1, 60 do
				h:Advance(1)
				local up = {}
				for _, p in w.players do
					local at = w.at(p)
					if at and at.act ~= "done" then
						table.insert(up, w.Walk:Frame(p).Position)
					end
				end
				most = math.max(most, #up)
				for i = 1, #up do
					for k = i + 1, #up do
						least = math.min(least, ((up[i] - up[k]) * Vector3.new(1, 0, 1)).Magnitude)
					end
				end
			end
			expect(most > 1 and most <= 4).toBe(true)
			expect(least > 100).toBe(true)
			h:Advance(900)
			for _, p in w.players do
				expect(w.Walk:Land(p) ~= "toon").toBe(true)
			end
		end)

		it("says no as long as he sleeps, on the way, and to a land under the wool", function()
			local w = world(1)
			local p, h = w.players[1], w.h
			h:Section(p, "Home").giant.at = 1
			expect(h:Reject(p, "Walk.Go", { land = "plush" })).toBe("He is still asleep.")
			h:Section(p, "Home").giant.at = 3
			h:Advance(3)
			expect(h:Reject(p, "Walk.Go", { land = "toon" })).toBe("He is lying there already.")
			h:Advance(3)
			h:Call(p, "Walk.Go", { land = "plush" })
			h:Advance(3)
			expect(h:Reject(p, "Walk.Go", { land = "jelly" })).toBe("He is on his way.")
		end)
	end)
end
