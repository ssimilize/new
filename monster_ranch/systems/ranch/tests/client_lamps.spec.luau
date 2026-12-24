--# selene: allow(unused_variable)
-- Ranch, the client: the lanterns. Pets light them in the evening, and whoever comes home late finds them burning.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector3 = t.Roblox.Vector3
	local FRAME = 1 / 60
	local HERD = { "staticat", "budling", "inklet", "cometkit" }

	local Yard = require("./Yard")(t)

	describe("Ranch client, the lanterns", function()
		it("in the evening pets light the lanterns, in the morning they go out", function()
			local h, p, c, ranch, parts =
				Yard.world({ lines = HERD, clients = { "ranch", "pets" }, settle = 3 })
			local air = parts.air
			local function lit()
				local count = 0
				for _, lamp in air.lamps do
					count += if lamp.on then 1 else 0
				end
				return count
			end
			Yard.inside(c, function()
				air:Weather(false)
				air:Hour("day")
			end)
			c:Advance(1.5, FRAME)
			expect(#air.lamps).toBe(5)
			Yard.inside(c, function()
				air:Hour("evening")
			end)
			c:Advance(3, FRAME)
			expect(next(parts.friends.guests) ~= nil).toBe(true)
			c:Advance(18, 1 / 30)
			expect(lit()).toBe(5)
			-- Each throws its light on the night: a ball at the glass, a spot on the grass.
			local fixed = air.fixed
			expect(#fixed:GetChildren()).toBe(10)
			expect(#air.lamps[1].light).toBe(2)
			local function clear(): number
				return air.lamps[1].light[2]:FindFirstChildOfClass("ParticleEmitter").Transparency.Keypoints[2].Value
			end
			local dusk = clear()
			Yard.inside(c, function()
				air:Hour("night")
			end)
			c:Advance(2, FRAME)
			expect(air.flies ~= nil).toBe(true)
			expect(clear() < dusk).toBe(true) -- brighter in the dark than on a meadow that is still lit
			Yard.inside(c, function()
				air:Hour("dawn")
			end)
			c:Advance(6, FRAME)
			expect(lit()).toBe(0)
			expect(#fixed:GetChildren()).toBe(0)
			expect(air.flies == nil).toBe(true)
			Yard.stand(c, Vector3.new(28, 0, 14))
			c:Advance(0.2, FRAME)
			c:Click(Yard.named(c, "Lantern_1"))
			expect(lit()).toBe(1)
			expect(c:Problems()).toEqual({})
		end)

		it("who comes home in the evening finds the lanterns burning", function()
			local h, p, c, ranch, parts = Yard.world({
				sky = true,
				cover = true,
				settle = 3,
				before = function(h, p)
					-- The day has 780 seconds and starts 240 before the clock: 580 is evening.
					h:Advance((580 - 240 - h.kernel.Clock.Now()) % 780)
					h:Section(p, "Worlds").best = 60
					h.kernel.State:Dirty(p, { "profile", "Worlds", "best" })
				end,
			})
			expect(parts.air.hour).toBe("evening")
			expect(#parts.air.lamps).toBe(5)
			for _, lamp in parts.air.lamps do
				expect(lamp.on).toBe(true)
			end
			expect(c:Problems()).toEqual({})
		end)
	end)
end
