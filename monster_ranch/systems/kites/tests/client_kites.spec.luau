-- One player on a small phone with the real client: she steps on a reel, flies with one thumb to the end, and what she caught hangs there.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Spot, Wind =
		t.Shared("Kites", "Config"), t.Shared("Kites", "Spot"), t.Shared("Kites", "Wind")
	local FRAME = 1 / 30

	local function phone(seconds)
		local h = t.TestKernel.new({
			systems = { "big", "land", "friends", "mount", "bag", "wild", "hold", "kites" },
			startTime = 1_800_000_720,
		})
		local p = h:Join()
		local w =
			{ h = h, p = p, Mount = h:System("Mount"), Big = h:System("Big"), Kites = h:System("Kites") }
		h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
		h:Advance(1)
		local c = t.ClientHarness.new(h, p, {
			clients = {
				"big",
				"land",
				"friends",
				"mount",
				"bag",
				"hud",
				"folk",
				"wild",
				"hero",
				"hero_studio",
				"kites",
			},
			viewport = t.Roblox.Vector2.new(568, 320),
		})
		w.c = c
		-- In short pieces: in a long one the harness lets the server step only once a second.
		function w.Live(seconds, frame)
			for _ = 1, math.ceil(seconds * 10 - 1e-6) do
				c:Advance(0.1, frame or FRAME)
			end
		end
		w.Live(1)
		w.see = w.Kites:Blow("toon", seconds, "breeze", 7)
		local x, z = Spot.at(Config.HILLS.toon, 0, -6)
		w.Mount:Put(p, x, h:System("Land"):Height(x, z), z, "film")
		w.Live(1)
		w.Client = c.kernel:Get("Kites")
		w.Live(3)
		function w.Goes(side)
			local px, pz = Spot.at(Config.HILLS.toon, side, 0)
			w.Mount:Put(p, px, h:System("Land"):Height(px, pz), pz, "film")
		end
		function w.Tap(size)
			local ladder = c.kernel:Get("Hud"):Find("ladder")
			c:Click(assert(ladder and ladder:FindFirstChild("Size" .. size, true), "no silhouette"))
		end
		function w.Now()
			return h.kernel.Clock.Unix() - w.see.from
		end
		return w
	end

	describe("Kites on a phone", function()
		it("flies from the reel to the washing line, with one thumb", function()
			local w = phone(48)
			local c, p = w.c, w.p
			expect(w.Client:Hill() ~= nil).toBe(true)
			w.Goes(0)
			local waited = 0
			while not w.Client:Mine() and waited < 4 do
				w.Live(0.1)
				waited += 0.1
			end
			local kite = w.Client:Mine()
			if not kite then
				local why = {}
				for i, problem in c:Problems() do
					why[i] = string.sub(tostring(problem), 1, 300)
				end
				error(
					"no kite; the server says "
						.. tostring(w.Mount:Busy(p))
						.. "; "
						.. table.concat(why, " | ", 1, math.min(4, #why))
				)
			end
			expect(waited < 1.6).toBe(true) -- she stands there, and has it
			-- The answer to the thumb: within a tenth of a second it moves.
			w.Tap(1)
			w.Live(1.5)
			local before = kite.flight.y
			w.Tap(0)
			w.Live(0.1)
			expect(kite.flight.vy > 8).toBe(true)
			w.Live(0.5)
			expect(kite.flight.y > before + 5).toBe(true)
			local gusts = Wind.gusts(w.see.seed, w.see.till - w.see.from)
			local items = Wind.stream(w.see.seed, w.Kites:Of(p).place, gusts, w.see.till - w.see.from)
			local most, near = 0, true
			while w.Client:Mine() do
				local now, want = w.Now(), 1
				for _, item in items do
					if item.at > now - 0.15 then
						want = 3 - item.lane
						break
					end
				end
				local gust = Wind.next(gusts, now)
				if gust and now > gust.at - 0.8 then
					want = math.max(want, gust.need)
				end
				if c.kernel:Get("Mount"):Size() ~= want then
					w.Tap(want)
				end
				w.Live(0.2, 0.05) -- twenty pictures a second: a poor phone, and half the work
				local mine, theirs = w.Client:Mine(), w.Kites:Of(p)
				if mine and theirs then
					most = math.max(most, #mine.tail)
					near = near and math.abs(#mine.tail - math.min(theirs.n, Config.SHOWN)) <= 2
				end
			end
			expect(most >= 7).toBe(true)
			expect(near).toBe(true)
			w.Live(4.5)
			expect(w.Mount:Busy(p)).toBeNil()
			expect(c.kernel:Get("Mount"):Busy()).toBeNil()
			expect(#w.Kites:Lines("toon").things >= 7).toBe(true)
			expect(#w.Client:Hill().line).toBe(#w.Kites:Lines("toon").things)
			-- She stands beside her reel, not under the clouds.
			local at = c.kernel:Get("Mount"):Place().Position
			expect(math.abs(at.X - Config.HILLS.toon.x) < 20).toBe(true)
			expect(math.abs(at.Z - Config.HILLS.toon.z) < 20).toBe(true)
			expect(c:Problems()).toEqual({})
		end)
		it("who is too small loses it to the hay, and has it back in five seconds", function()
			local w = phone(36)
			local c = w.c
			w.Goes(0)
			w.Live(1.2)
			local first = Wind.gusts(w.see.seed, w.see.till - w.see.from)[1]
			w.Tap(0)
			w.Live(first.at - w.Now() + 1.4)
			local kite = w.Client:Mine()
			expect(kite.flight.mode).toBe("snap")
			expect(w.Kites:Of(w.p).gone ~= false).toBe(true)
			w.Tap(1)
			w.Live(4.6)
			expect(kite.flight.mode).toBe("fly")
			expect(c:Problems()).toEqual({})
		end)
	end)
end
