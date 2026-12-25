-- The evening in the shadow of the giant washing: it comes softly, the deeper she walks in, and the hills in the sun stay as they are.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("./Phone")
	local Config = t.Shared("Story", "Config")
	local FRAME = 1 / 30

	describe("The shadow of the giant washing", function()
		it(
			"begins at its rim with nothing, is deepest in the middle, and leaves the sun and the sky alone",
			function()
				local W = Config.WASHING
				local phone = Phone.start(t, { x = W.x - 200, z = W.z, friend = true })
				local c = phone.c
				local Light, Lighting = c.kernel.Core.Stage.Light, c.world.game:GetService("Lighting")
				local sun = Lighting:GetSunDirection()
				-- Where the middle of the shadow lies on the grass.
				local dark = { x = W.x - sun.X / sun.Y * 78, z = W.z - sun.Z / sun.Y * 78 }
				local function stand(x: number, z: number): (number, number, number)
					phone:Go(x, z)
					c:Advance(2.5, FRAME)
					return Light.Now.exposure, Light.Now.bright, Light.Now.sunGlow
				end
				local bare, bright, glow = stand(dark.x - 150, dark.z)
				local last, deepest = bare, bare
				for step = -90, 0, 10 do
					local now, strong, shine = stand(dark.x + step, dark.z)
					expect(now <= last + 0.02).toBe(true)
					expect(last - now < 0.16).toBe(true) -- ten studs are never a jump
					expect(math.abs(strong - bright) < 0.02 and math.abs(shine - glow) < 0.02).toBe(true)
					last, deepest = now, math.min(deepest, now)
				end
				expect(bare - deepest > 0.1).toBe(true)
				expect(bare - deepest < 0.36).toBe(true) -- half as strong as evening
				local out = stand(dark.x - 150, dark.z)
				expect(math.abs(out - bare) < 0.02).toBe(true)
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
