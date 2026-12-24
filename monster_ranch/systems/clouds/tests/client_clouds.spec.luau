-- The clouds on the real client: seen, touched with a finger, held, filled, wrung out.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Clouds", "Config")
	local RobloxMock = require("../../../scripts/runtime/RobloxMock")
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
			server._row("toon_1", { x = 60, z = 180 - Config.HEAD - 30, at = server._now() })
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
			server._row("toon_1", { coat = "golden", full = 1 })
			c:Advance(0.5, FRAME)
			h:Call(p, "Clouds.Wring")
			c:Advance(2, FRAME)
			expect(c.kernel.Store:Get("global.Land.weather.toon")).toBe("golden")
			h:Call(p, "Clouds.Drop")
			c:Advance(1, FRAME)
			expect(Clouds:Held()).toBe(nil)
			-- with a button alone: take it, let it go, and a white one is wrung out by a jump
			c:Advance(1, FRAME)
			c:Press("E")
			c:Advance(1.5, FRAME)
			expect(Clouds:Held()).toBe("toon_1")
			c:Press("E")
			c:Advance(1.5, FRAME)
			expect(Clouds:Held()).toBe(nil)
			c:Press("E")
			c:Advance(1.5, FRAME)
			local showers = 0
			h.kernel.Bus:Subscribe("Clouds.Shower", function()
				showers += 1
			end)
			local jump = c.world.game:GetService("UserInputService")
			server._row("toon_1", { coat = "frost", full = 0.5 })
			c:Advance(0.5, FRAME)
			RobloxMock.fire(jump, "JumpRequest")
			c:Advance(1.5, FRAME)
			expect(showers).toBe(0)
			server._row("toon_1", { coat = false, full = 0 })
			c:Advance(0.5, FRAME)
			for _ = 1, 5 do
				RobloxMock.fire(jump, "JumpRequest")
				c:Advance(0.1, FRAME)
			end
			c:Advance(1, FRAME)
			expect(showers).toBe(1)
			-- small again: in no frame does it hang around a kitten, and the server has let go at once
			expect(Clouds:Held()).toBe("toon_1")
			expect((h:System("Big"):SetSize(p, lead, 0))).toBe(true)
			expect(server:Held(p)).toBe(nil)
			c:Advance(3, FRAME)
			expect(Mount:Size()).toBe(0)
			expect(Clouds:Where("toon_1").Y > 90).toBe(true)
			expect((h:System("Big"):SetSize(p, lead, 3))).toBe(true)
			c:Advance(2, FRAME)
			-- held down, the button sends many requests; the cloud is batted once
			server._row("toon_1", { x = 60, z = 180 - Config.HEAD - 30, at = server._now(), path = false })
			h:System("Mount"):Put(p, 60, 4, 180, "test", 0)
			c:Advance(3, FRAME)
			local bats = 0
			local Net = c.kernel.Net
			local real = Net.Request
			Net.Request = function(self, name, ...)
				if name == "Clouds.Bat" then
					bats += 1
				end
				return real(self, name, ...)
			end
			for _ = 1, 8 do
				RobloxMock.fire(jump, "JumpRequest")
				c:Advance(FRAME, FRAME)
			end
			Net.Request = real
			expect(bats).toBe(1)
			c:Advance(8, FRAME)
			server._row("toon_1", { x = 60, z = 180 - Config.HEAD - 30, at = server._now(), path = false })
			h:System("Mount"):Put(p, 60, 4, 180, "test", 0)
			c:Advance(3, FRAME)
			h:Call(p, "Clouds.Bat", { id = "toon_1", x = 0, z = -1 })
			local before = Clouds:Where("toon_1")
			c:Advance(2, FRAME)
			expect((Clouds:Where("toon_1") - before).Magnitude > 60).toBe(true)
			expect(table.concat(c:Problems(), " | ")).toBe("")
		end)
	end)
end
