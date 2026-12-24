-- The cloud with two ears (way 30): who gets ears on a cloud, and who sat in it. The sky itself is specced by systems/clouds.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Chords", "Eared")

	local function world()
		local sky = { asked = {} }
		local w = require("./World")(t, {
			stubs = {
				Clouds = {
					Ear = function(_, land, on)
						sky.asked[land] = (sky.asked[land] or 0) + 1
						if on == false then
							sky.land = nil
							return nil
						end
						sky.land = land
						return "toon_1"
					end,
					Maker = function()
						return nil
					end,
					Eared = function(_, land)
						return if sky.land == land
							then { id = "toon_1", x = 40, y = 100, z = 60, by = sky.by }
							else nil
					end,
				},
			},
		})
		w.sky = sky
		function w.Rain(under, coat)
			local ids = {}
			for n, player in under do
				ids[n] = player.UserId
			end
			sky.land = nil
			w.h.kernel.Bus:Publish("Clouds.Soaked", under[1], {
				land = "toon",
				id = "toon_1",
				coat = coat or false,
				x = 40,
				z = 60,
				by = { ids[1] },
				under = ids,
			})
		end
		return w
	end

	describe("A cloud with two ears", function()
		it("is there for whoever has her first own hill, and goes when she does", function()
			local w = world()
			local p = w.Join(150, 150, 0)
			w.Live(6)
			expect(w.sky.land).toBeNil()
			for _, why in
				{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
			do
				if w.Big:Pool(p) < 8 then
					w.Big:Grant(p, why)
				end
			end
			expect(w.Big:Pool(p) >= 8).toBe(true)
			expect(w.Chords:Open(p, "earedCloud")).toBe(true)
			w.Live(6)
			expect(w.sky.land).toBe("toon")
			w.at[p] = nil
			w.sky.by = p -- somebody holds it: it keeps them
			w.h:Advance(45)
			expect(w.sky.land).toBe("toon")
			w.sky.by = nil
			w.h:Advance(10)
			expect(w.sky.land).toBeNil()
		end)

		it("whoever stands in the rain has one of her own, in the weather that was wrung out", function()
			local w = world()
			local p, q = w.Join(150, 150, 3), w.Join(60, 60, 0)
			w.Cap(p, "earedCloud")
			w.Rain({ p, q }, "golden")
			local _, row = next(w.h.kernel.State:GlobalRoot("Chords").soaked)
			expect(row.coat).toBe("golden")
			local wild = w.Wild:Get(row.key)
			expect({ wild.size, wild.coat }).toEqual({ 0, "golden" })
			expect(#w.met).toBe(0)
			w.Live(Rules.SITS + 0.5)
			expect(#w.met).toBe(2)
			expect(w.Wild:Get(row.key)).toBeNil()
			expect(next(w.h.kernel.State:GlobalRoot("Chords").soaked)).toBeNil()
			for _, player in { p, q } do
				local coat = nil
				for _, id in w.Friends:List(player) do
					local one = w.Friends:Get(player, id)
					coat = if one.way == "earedCloud" then one.coat else coat
				end
				expect(coat).toBe("golden")
			end
			-- Again at once: it rests for both of them.
			w.Rain({ p, q })
			expect(next(w.h.kernel.State:GlobalRoot("Chords").soaked)).toBeNil()
		end)

		it("a cap finds a cloud, and it keeps its ears for a while", function()
			local w = world()
			local p = w.Join(150, 150, 0)
			local at = w.h:System("Chords")
			expect(at ~= nil).toBe(true)
			local place = at:Place(p, "earedCloud", "toon")
			expect({ place.x, place.z }).toEqual({ 40, 60 })
			w.h:Advance(60)
			expect(w.sky.land).toBe("toon")
		end)
	end)
end
