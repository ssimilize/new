-- What the client keeps editable once the land stands. An editable mesh costs far more than a baked one, and a phone has room for few: everything
-- is baked and let go of. Of pictures only small ones stay (faces, rings, the film grain). Measured 25 Dec 2026: 0 meshes, 20 pictures, 1.6 MB.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Phone = require("../../systems/odd/tests/Phone")

	describe("Editable objects alive", function()
		it("are at most six meshes and three MB of pictures when the land stands", function()
			local r = Phone.boot(t, { more = { "ring" } })
			r:Go(r:Meadow())
			r.c:Advance(8, 1 / 10)
			local world = r.c.world
			expect(world.liveMeshes).toBeLessThan(7)
			expect(world.livePictures).toBeLessThan(33)
			expect(world.livePixels * 4 / 1e6).toBeLessThan(3) -- MB
		end)
	end)
end
