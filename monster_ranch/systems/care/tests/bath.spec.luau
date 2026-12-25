-- The bath by rules alone: from the first foam to the sigh, on every one of the nine.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local B, Rng, Site = t.Shared("Care", "Bath"), t.Package("Rng"), t.Shared("Care", "Site")
	local Config = t.Shared("Care", "Config")
	local Bots = require("./Bots")

	local function run(n, more)
		local o = more or {}
		o.n, o.rng, o.Site = n, o.rng or Rng.new(7), Site
		o.site = o.site or Site.of("g_toon_1")
		return Bots.play(B, o)
	end

	describe("The bath", function()
		it("every one of them has room for its spots", function()
			for key in Config.PLACE do
				for seed = 1, 4 do
					local n = #B.places(Site.of(key), Rng.new(seed))
					expect({ key, seed, n >= 6 }).toEqual({ key, seed, true })
				end
			end
		end)

		it("ends, alone or with twenty", function()
			for _, row in { { 1, 50, 400 }, { 2, 30, 300 }, { 6, 25, 240 }, { 20, 20, 240 } } do
				local out = run(row[1])
				print(
					"bath",
					row[1],
					out.seconds,
					out.facts.shake,
					out.facts.rinse,
					out.facts.arc,
					out.facts.found
				)
				expect({ row[1], out.seconds ~= nil }).toEqual({ row[1], true })
				expect(out.seconds > row[2] and out.seconds < row[3]).toBe(true)
				expect((out.facts.found or 0) >= 1).toBe(true)
			end
		end)

		it("the ticklish one shakes everybody off, but not for ever", function()
			local rng, site = Rng.new(3), Site.of("g_toon_1")
			local play = B.new(rng, site)
			local spot
			for _, one in play.spots do
				spot = if one.tickle then one else spot
			end
			local me =
				{ user = 1, x = 500, z = 500, hx = spot.x, hz = spot.z, up = 0, size = 0, was = 0, moved = 2 }
			local now, shakes = 10, 0
			for _ = 1, 400 do
				now += 0.1
				for _, fact in B.step(play, now, 0.1, { me }, rng, site) do
					shakes += if fact.what == "shake" then 1 else 0
				end
			end
			expect(shakes).toBe(2)
			expect(spot.foam).toBe(1)
		end)

		it("only a dripping horse takes the foam away", function()
			local rng, site = Rng.new(3), Site.of("g_plush_1")
			local play = B.new(rng, site)
			local spot = play.spots[1]
			spot.foam = 1
			local me =
				{ user = 1, x = 500, z = 500, hx = spot.x, hz = spot.z, up = 0, size = 1, was = 1, moved = 2 }
			for n = 1, 20 do
				B.step(play, 10 + n / 10, 0.1, { me }, rng, site)
			end
			expect(spot.clean).toBe(false)
			me.x, me.z = 0, 0
			B.step(play, 13, 0.1, { me }, rng, site)
			me.x = 500
			for n = 1, 10 do
				B.step(play, 13 + n / 10, 0.1, { me }, rng, site)
			end
			expect(spot.clean ~= false).toBe(true)
		end)
	end)
end
