-- The clouds on the real client: seen, touched with a finger, held, filled, wrung out.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Clouds", "Config")
	local FRAME = 1 / 30

	describe("Clouds on the screen", function()
		it("a hill takes one, it fills from below and is wrung out; a kitten sees no prompt", function()
			local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "clouds" } })
			local p = h:Join()
			local c = t.ClientHarness.new(
				h,
				p,
				{ clients = { "big", "land", "friends", "mount", "hud", "clouds" } }
			)
			c:Advance(0.5)
			local server, lead = h:System("Clouds"), h:System("Mount"):Lead(p)
			local row = server._row("toon_1")
			row.x, row.z, row.at = 60, 180 - Config.HEAD - 30, server._now()
			h.kernel.State:FlushAll()
			h:System("Mount"):Put(p, 60, 4, 180, "test", 0)
			c:Advance(1, FRAME)
			local Clouds, Mount = c.kernel:Get("Clouds"), c.kernel:Get("Mount")
			expect(Clouds:Where("toon_1") ~= nil).toBe(true)
			expect(Clouds:Near()).toBe(nil)
			h:System("Big"):Play(p, 8, "test")
			expect((h:System("Big"):SetSize(p, lead, 3))).toBe(true)
			h:System("Mount"):Put(p, 60, 4, 180, "test", 0)
			c:Advance(1, FRAME)
			expect(Mount:Size()).toBe(3)
			expect(Clouds:Near()).toBe("toon_1")
			h:Call(p, "Clouds.Take", { id = "toon_1" })
			c:Advance(2, FRAME)
			expect(Clouds:Held()).toBe("toon_1")
			local at, feet = Clouds:Where("toon_1"), Mount:Place().Position
			expect(at.Y > 15 and at.Y < 60).toBe(true)
			expect(math.abs(at.X - feet.X) < 60 and math.abs(at.Z - feet.Z) < 70).toBe(true)
			row.coat, row.full = "golden", 1
			h.kernel.State:FlushAll()
			c:Advance(0.5, FRAME)
			h:Call(p, "Clouds.Wring")
			c:Advance(2, FRAME)
			expect(c.kernel.Store:Get("global.Land.weather.toon")).toBe("golden")
			h:Call(p, "Clouds.Drop")
			c:Advance(1, FRAME)
			expect(Clouds:Held()).toBe(nil)
			h:Call(p, "Clouds.Bat", { id = "toon_1", x = 0, z = -1 })
			local before = Clouds:Where("toon_1")
			c:Advance(2, FRAME)
			expect((Clouds:Where("toon_1") - before).Magnitude > 60).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)
	end)
end
