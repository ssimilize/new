-- What things, stuffs and weather make of a power (README, Meetings B to E), through the player's own door.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")
	local Lines, Powers = t.Content("Lines"), t.Content("Powers")
	local Natures = t.Shared("Powers", "Natures")

	local lineOf = {}
	for _, line in Lines.List do
		lineOf[line.trick] = lineOf[line.trick] or line.id
	end

	local RECIPE = {
		mill = "toon/mill",
		lamp = "toon/lantern",
		bell = "toon/decor_gong",
		water = "toon/decor_fountain",
		flower = "toon/flowers",
		tree = "toon/grove",
		oven = "moon/oven",
		balloon = "toon/balloon",
	}

	describe("Chains", function()
		it("13 to 22: a thing gives its own power, as large as the thing is", function()
			for nature, gives in Natures.GIVES do
				for power, other in gives do
					if nature == "lamp" then
						continue
					end
					local w = World.new(t, { things = { { "t_toon_1", RECIPE[nature], 0, -12, 2 } } })
					local p = w:Join({ line = lineOf[power], size = 0, x = 0, z = 0 })
					w:Cast(p, 0, -12, "t_toon_1")
					w.h:Advance(1.5)
					expect(w:Said()).toBe(power .. "0 " .. other .. "2")
					expect(w.casts[2].from).toBe("t_toon_1")
				end
			end
		end)

		it("15: a lamp somebody has poured Big into hands the light on to the next dark one", function()
			local things = {}
			for i = 1, 4 do
				things[i] = { "t_toon_" .. i, "toon/lantern", if i > 2 then 12 else 0, -12 * i, 0 }
			end
			local w = World.new(t, { things = things })
			local p = w:Join({ line = "staticat", size = 0, x = 0, z = 0 })
			w:Cast(p, 0, -12)
			w.h:Advance(9)
			expect(#w.casts).toBe(1) -- as small as it is, it keeps the light
			w.casts = {}
			w.h:Call(p, "Big.Size", { key = "t_toon_1", size = 1 })
			w:Cast(p, 0, -12)
			w.h:Advance(9)
			expect(#w.casts).toBe(2)
			expect(table.find(w.casts[2].keys, "t_toon_2") ~= nil).toBe(true)
		end)

		it("one spark: bolt, mill, a friend's cloud, the garden", function()
			local w = World.new(t, {
				things = {
					{ "t_toon_1", "toon/mill", 0, -12, 2 },
					{ "t_toon_2", "toon/flowers", 0, -300, 2 }, -- only a hill's rain gets there,
				},
			})
			local friend = w:Join({ line = lineOf.cloud, size = 2, x = 200, z = -60 })
			local p = w:Join({ line = "staticat", size = 0, x = 0, z = 0 })
			w:Cast(friend, 200, -60)
			w.h:Advance(9)
			w.casts, w.met = {}, {}
			w:Cast(p, 0, -12)
			w.h:Advance(5)
			expect(w.met[1].meet).toBe("floss")
			expect(w:Said()).toBe("bolt0 updraft2 cloud3 bloom2")
		end)

		it("a chain has an end, also in a land full of mills", function()
			local things = {}
			for i = 1, 60 do
				things[i] = { "t_toon_" .. i, "toon/mill", (i % 8) * 9, -(i // 8) * 9, 2 }
			end
			local w = World.new(t, { things = things })
			local p = w:Join({ line = "staticat", size = 2, x = 0, z = 0 })
			w:Cast(p, 0, -12)
			w.h:Advance(20)
			local seen = {}
			for _, cast in w.casts do
				expect(cast.step <= 6).toBe(true)
				for _, key in cast.keys do
					expect(seen[key]).toBeNil()
					seen[key] = true
				end
			end
			expect(#w.casts <= 61).toBe(true)
		end)

		it("23 to 31: the stuff bends the power", function()
			local things = {}
			for i = -5, 8 do
				table.insert(things, { "t_toon_" .. (i + 6), "toon/bale", 0, -16 * i, 0 })
			end
			local function with(stuff, size)
				local w = World.new(t, { things = things })
				local p = w:Join({ line = "staticat", size = size or 1, x = 0, z = 1, stuff = stuff })
				w:Cast(p, 0, -100)
				w.h:Advance(3)
				return w, #w.casts[1].keys
			end
			local _, plain = with("none")
			local ink = with("ink")
			expect(#ink.casts).toBe(2)
			expect(#ink.casts[2].keys).toBe(plain)
			expect(select(2, with("jelly"))).toBe(plain + 1)
			expect(select(2, with("foil")) > plain).toBe(true)
			expect(select(2, with("moon"))).toBe(plain + 2)
			expect(with("plush").casts[1].awake).toBe(2)
			expect(with("fluff").casts[1].quiet).toBe(true)
			local film = with("film").casts[1].keys
			local straight = with("none").casts[1].keys
			expect(film[1]).toBe(straight[#straight])
			local clay = with("clay")
			clay.h:Advance(12)
			expect(#clay.h:System("Powers"):Airs(0, 0, 30)).toBe(1)
		end)

		it("34 and 37: in thunder every trick is one body larger; a hill makes the weather", function()
			local used = {}
			local w = World.new(t, {
				things = {},
				Clouds = {
					Busy = function()
						return nil
					end,
					Use = function(_, player, coat)
						table.insert(used, { player, coat })
					end,
				},
			})
			local p = w:Join({ line = "staticat", size = 1, x = 0, z = 0 })
			w.coat = "thunder"
			w:Cast(p, 0, -100)
			expect(w.casts[1].shape).toBe("ring")
			expect(w.casts[1].size).toBe(2)
			local small = w:Join({ line = lineOf.comet, size = 0, x = 0, z = 0 })
			w.casts = {}
			w:Cast(small, 0, -100)
			expect({ w.casts[1].shape, w.casts[1].size }).toEqual({ "line", 1 })
			expect(used).toEqual({ { p, "thunder" }, { small, "thunder" } })
			local hill = w:Join({ line = lineOf.bolt, size = 3, x = 0, z = 0 })
			w.casts = {}
			w:Cast(hill, 0, -100)
			expect(w.casts[1].size).toBe(3)
			expect(#used).toBe(2) -- she had nothing from it
			local wind = w:Join({ line = lineOf.updraft, size = 3, x = 0, z = 0 })
			w:Cast(wind, 0, -100)
			expect(w.coat).toBe("clear")
			for _, power in Powers.List do
				expect(lineOf[power.id] ~= nil).toBe(true)
			end
		end)
	end)
end
