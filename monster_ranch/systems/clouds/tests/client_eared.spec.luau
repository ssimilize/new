-- The cloud with two ears on the real client: ears and shadow come with it, it giggles when it is pushed, and nothing stays behind.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Clouds", "Config")
	local FRAME = 1 / 30

	describe("The cloud with two ears on the screen", function()
		it("is seen by a kitten, giggles when a hill pushes it, waits on a hilltop, is wrung out", function()
			local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "clouds" } })
			local p = h:Join()
			local c = t.ClientHarness.new(
				h,
				p,
				{ clients = { "big", "land", "friends", "mount", "hud", "clouds" } }
			)
			c:Advance(0.5)
			local server, Mount = h:System("Clouds"), h:System("Mount")
			server._row("toon_1", { x = 60, z = 180 - Config.HEAD - 30, at = server._now() })
			Mount:Put(p, 60, 4, 180, "test", 0)
			c:Advance(1, FRAME)
			local Clouds = c.kernel:Get("Clouds")
			expect(Clouds:Eared("toon")).toBe(nil)
			for _, other in { "toon_2", "toon_3" } do -- so that it is this one
				server._row(other, { full = 0.5, coat = "candy" })
			end
			expect(server:Ear("toon")).toBe("toon_1")
			c:Advance(1, FRAME)
			expect(Clouds:Eared("toon")).toBe("toon_1")
			local giggles = 0
			local Sound = c.kernel.ctx and c.kernel.ctx.Stage.Sound
				or require(c.world.game.ReplicatedStorage.Core.Stage).Sound
			local real = Sound.Play
			Sound.Play = function(self, name, ...)
				if name == "giggle" then
					giggles += 1
				end
				return real(self, name, ...)
			end
			h:System("Big"):Play(p, 8, "test")
			expect((h:System("Big"):SetSize(p, Mount:Lead(p), 3))).toBe(true)
			for n = 1, 3 do
				server._row(
					"toon_1",
					{ x = 60, z = 180 - Config.HEAD - 30, at = server._now(), path = false, low = false }
				)
				Mount:Put(p, 60, 4, 180, "test", 0)
				c:Advance(1, FRAME)
				h:Call(p, "Clouds.Bat", { id = "toon_1", x = 1, z = 0 })
				c:Advance(4, FRAME)
				expect(giggles).toBe(n)
			end
			c:Advance(10, FRAME)
			local one = server:Eared("toon")
			expect(one.waits).toBe(true)
			expect((Clouds:Where("toon_1") - Vector3.new(one.x, one.y, one.z)).Magnitude < 6).toBe(true)
			Mount:Put(p, one.x, 4, one.z + Config.HEAD, "test", 0)
			c:Advance(1, FRAME)
			h:Call(p, "Clouds.Take", { id = "toon_1" })
			c:Advance(1, FRAME)
			h:Call(p, "Clouds.Wring")
			c:Advance(1, FRAME)
			expect(Clouds:Eared("toon")).toBe(nil)
			Sound.Play = real
			expect(#c:Problems()).toBe(0)
		end)
	end)
end
