-- Care on a server: equal lights in the ring, an end, the thanks, and nobody gets anything for nothing or twice.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")
	local Config, Need, Site = t.Shared("Care", "Config"), t.Shared("Care", "Need"), t.Shared("Care", "Site")
	local Firsts, Lands = t.Content("Firsts"), t.Content("Lands")

	describe("Need", function()
		it("gives three lands three needs, and tomorrow another", function()
			for sun = 1000, 1012 do
				local seen = {}
				for _, land in { "toon", "plush", "jelly" } do
					local kind = Need.kind(land, sun)
					expect(seen[kind]).toBeNil()
					seen[kind] = true
					expect(Need.kind(land, sun + 1) ~= kind).toBe(true)
					local key = Need.pick(land, sun, {})
					local other = Need.pick(land, sun, { [key] = true })
					expect(other ~= nil and other ~= key).toBe(true)
				end
			end
		end)
	end)

	describe("Care on the server", function()
		it("feeds a hill, alone", function()
			local w = World(t)
			local p = w.players[1]
			w.h:Advance(0.5)
			expect(w.Big:Givers(p) ~= nil).toBe(true) -- she only stands there: nobody has changed her
			local stars, done = w.Bag:Count(p, "star"), 0
			w.h.kernel.Bus:Subscribe("Care.Done", function(who, news)
				expect(who).toBe(p)
				expect(news.kind).toBe("breakfast")
				done += 1
			end)
			expect(w.Play(260) ~= nil).toBe(true)
			w.h:Advance(1)
			expect(done).toBe(1)
			expect(w.Bag:Count(p, "star") - stars >= Config.LEAST).toBe(true)
			expect(w.Big:Free(p) < Config.LIGHTS or w.Big:Pool(p) == Config.LIGHTS).toBe(true) -- her own again
			-- the same day once more: a tenth
			local first = w.Bag:Count(p, "star") - stars
			stars = w.Bag:Count(p, "star")
			w.Care:Need(w.land, w.key, "breakfast")
			expect(w.Play(260) ~= nil).toBe(true)
			w.h:Advance(1)
			expect(w.Bag:Count(p, "star") - stars <= first * Config.AGAIN + 10).toBe(true)
			expect(done).toBe(2)
		end)

		it("feeds it together, and who only stands there gets nothing", function()
			local w = World(t, { n = 3 })
			local lazy = w.players[3]
			local stars = w.Bag:Count(lazy, "star")
			expect(w.Play(260, function(n, hint)
				return if n == 3 then nil else hint
			end) ~= nil).toBe(true)
			w.h:Advance(1)
			expect(w.Bag:Count(lazy, "star")).toBe(stars)
			expect(w.Bag:Count(w.players[1], "star") > 0).toBe(true)
			expect(w.Bag:Count(w.players[2], "star") > 0).toBe(true)
		end)

		for _, kind in { "bath", "thorn" } do
			it("a " .. kind .. " alone and with three, and nobody is kept", function()
				for _, n in { 1, 3 } do
					local w = World(t, { kind = kind, n = n })
					local took = w.Play(300)
					print(kind, n, took)
					expect({ n, took ~= nil }).toEqual({ n, true })
					w.h:Advance(1)
					for _, p in w.players do
						expect(w.Bag:Count(p, "star") >= Config.LEAST).toBe(true)
						expect(w.Mount:Busy(p) or nil).toBeNil()
					end
				end
			end)
		end

		it("twenty at one pan come to an end, and everybody who did something is thanked", function()
			local w = World(t, { n = 20 })
			local took = w.Play(260)
			print("twenty", took)
			expect(took ~= nil).toBe(true)
			w.h:Advance(1)
			local thanked = 0
			for _, p in w.players do
				thanked += if w.Bag:Count(p, "star") > 0 then 1 else 0
			end
			expect(thanked >= 15).toBe(true)
		end)

		it("goes on when one of two leaves in the middle", function()
			local w = World(t, { n = 2 })
			w.Play(20)
			expect(w.See().stage).toBe("play")
			w.h:Leave(w.players[2])
			w.players[2], w.me[2] = nil, nil
			expect(w.Play(260) ~= nil).toBe(true)
		end)

		it("gives her own lights back wherever she goes", function()
			local w = World(t)
			local p = w.players[1]
			expect(w.h:Invoke(p, "Care.Hand", {}).data.on).toBe(true)
			w.h:Advance(0.5)
			expect(w.Big:Free(p)).toBe(Config.LIGHTS)
			w.Mount:Put(p, -900, 0, 900, "spec")
			w.h:Advance(0.5)
			expect(w.Big:Free(p)).toBe(w.Big:Pool(p))
			expect(w.Big:Givers(p) ~= nil).toBe(true) -- not in a round any more
		end)

		it("she stays the size she has chosen in the ring when she leaves it", function()
			local w = World(t)
			local p = w.players[1]
			w.h:Advance(0.5)
			local at, lead = table.clone(w.Mount:Where(p)), w.Mount:Lead(p)
			w.Mount:Put(p, -900, 0, 900, "spec")
			w.h:Advance(0.5)
			w.h:Call(p, "Big.Size", { key = lead, size = 1 })
			w.Mount:Put(p, at.x, at.y, at.z, "spec")
			w.h:Advance(0.5)
			w.h:Invoke(p, "Care.Hand", {})
			w.h:Advance(1)
			expect(w.Big:Givers(p)).toBe(nil)
			w.h:Call(p, "Big.Size", { key = lead, size = 0 }) -- a kitten, by her own wish
			w.Mount:Put(p, -900, 0, 900, "spec")
			w.h:Advance(1)
			expect(w.Big:Size(lead)).toBe(0)
		end)

		it("chooses one that sleeps, another at sunrise, and puts away what nobody finishes", function()
			local w = World(t)
			local h = w.h
			w.Play(12)
			expect(w.See().stage).toBe("play")
			w.Mount:Put(w.players[1], -900, 0, 900, "spec")
			h:Advance(Config.REST + 2)
			expect(w.See().stage).toBe("asks")
			local seen = {}
			for _ = 1, 4 do
				for _, land in { "toon", "plush", "jelly" } do
					local see = w.Care:Now(land)
					expect(see ~= false and see.sun == Firsts.sun(h.adapters.Clock.Unix())).toBe(true)
					local awake = h:System("Hills"):Awake()
					expect(awake == nil or awake.key ~= see.key).toBe(true)
					seen[see.key] = true
				end
				h:Advance(Lands.DAY)
			end
			local n = 0
			for _ in seen do
				n += 1
			end
			expect(n >= 5).toBe(true)
			expect(Site.of("g_jelly_2").y).toBe(0) -- on the water
		end)
	end)
end
