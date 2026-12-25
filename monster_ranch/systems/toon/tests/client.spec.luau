-- The toys of Toon Meadows with real neighbours and a phone.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Toon", "Config")

	describe("Toon Meadows on the screen", function()
		it(
			"shoots her out of the hat, carries her under a balloon, hums, and calls Bolster on the stones",
			function()
				local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "toon" } })
				local p = h:Join()
				local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
				for _, land in
					{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
				do
					Big:Grant(p, land)
				end
				local c = t.ClientHarness.new(
					h,
					p,
					{ clients = { "big", "land", "friends", "mount", "toon" }, ground = false }
				)
				c:Advance(1)
				local Toon, Me = c.kernel:Get("Toon"), c.kernel:Get("Mount")
				local function size(to)
					expect((Big:SetSize(p, Mount:Lead(p), to))).toBe(true)
				end
				local function put(x, z, up)
					Mount:Put(p, x, Land:Height(x, z) + (up or 0), z, "test")
					c:Advance(0.6)
				end
				local function at()
					return Me:Place().Position
				end

				-- The cannon.
				local C = Config.CANNON
				size(0)
				put(C.x + 10, C.z - 22)
				expect(Toon._shot:Offer(at()).what).toBe("cannon")
				c.world:Run(function()
					Toon._shot:Load()
				end)
				c:Advance(0.9)
				expect(Me:Busy()).toBe("cannon")
				expect(Toon._shot.mine.phase).toBe("waits")
				c:Advance(8)
				expect(Me:Busy()).toBeNil()
				local far = math.sqrt((at().X - C.x) ^ 2 + (at().Z - C.z) ^ 2)
				expect(math.abs(far - C.shots[1].far) < 25).toBe(true)
				local seen = Mount:Where(p)
				expect(math.abs(seen.x - at().X) + math.abs(seen.z - at().Z) < 8).toBe(true)

				-- The balloon: up as a kitten, down with a bang as a house; the server was told all the way.
				local P = Config.POST
				put(P.x + P.baskets[1][1], P.z + P.baskets[1][2])
				c.world:Run(function()
					Toon._float:Go()
				end)
				c:Advance(16)
				expect(at().Y > 120).toBe(true)
				expect(c:Store("global.Toon.floats.u" .. p.UserId) ~= nil).toBe(true)
				size(2)
				c:Advance(7)
				expect(Toon._float.trip).toBeNil()
				expect(Me:Busy()).toBeNil()
				seen = Mount:Where(p)
				expect(math.abs(seen.x - at().X) + math.abs(seen.z - at().Z) < 8).toBe(true)
				expect(math.abs(at().X - P.x) > 150).toBe(true)

				-- The dents pay once a day.
				local before = h:System("Bag"):Count(p, "star")
				for n = 1, 4 do
					size(n - 1)
					put(Config.DENTS[n].x, Config.DENTS[n].z)
					c:Advance(0.4)
				end
				expect(h:System("Bag"):Count(p, "star") - before).toBe(Config.CHORD)

				-- Bolster's notes.
				local called = 0
				c.kernel:_cue("Toon.Chord"):Connect(function()
					called += 1
				end)
				size(1)
				for _, n in Config.SONG do
					put(Config.STONES[n].x, Config.STONES[n].z, 14)
					put(0, 60)
				end
				expect(called).toBe(1)

				-- Up the beanstalk, a horse and a kitten by turns, and down again with the small cloud.
				local S, Stalk = Config.STALK, t.Shared("Toon", "Stalk")
				before = h:System("Bag"):Count(p, "star")
				local x, y, z = Stalk.spot(1)
				Mount:Put(p, x, y + 1, z, "test")
				local pours = 0
				while at().Y < S.top - 5 and pours < 16 do
					size(1)
					c:Advance(0.5)
					size(0)
					pours += 1
					c:Advance(2)
				end
				c:Advance(1) -- on the cloud, or on the island with the lamp that bobs in it
				expect(math.abs(at().Y - S.top) < 4 and pours <= 13).toBe(true)
				expect(h:System("Bag"):Count(p, "star") - before).toBe(S.stars)
				expect(c:Store("global.Toon.bloom") > c.kernel:Now()).toBe(true)
				seen = Mount:Where(p)
				expect(math.abs(seen.x - at().X) + math.abs(seen.y - at().Y) + math.abs(seen.z - at().Z) < 8).toBe(
					true
				)
				Mount:Put(p, S.lift.x, S.top + 1, S.lift.z, "test")
				c:Advance(1)
				expect(Me:Deck()).toBe("lift")
				size(2)
				c:Advance(5)
				expect(at().Y < S.top - 60).toBe(true)
				local here = at().Y
				size(0)
				c:Advance(2)
				expect(at().Y > here + 20).toBe(true)
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
