-- The evening before Suction Night: for whom the hat hangs there, and where the one goes who comes a day too early. Pure.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Eve, Opening = t.Shared("Night", "Eve"), t.Content("Opening")

	local function act(recipe)
		return if string.find(recipe, "bouncer")
			then "bounce"
			elseif recipe == "toon_gong" then "music"
			else "plain"
	end
	local MILL = { recipe = "work_mill", x = -14, z = 4, size = 1 }
	local MUSHROOM = { recipe = "toon_bouncer", x = 16, z = 22, size = 1 }

	local function walks(pieces)
		local plan, did, last, far = Eve.plan(pieces, act), {}, nil, 0
		for i = 0, math.ceil(Eve.long(plan) * 10) + 5 do
			local x, z, what, leg = Eve.at(plan, i / 10)
			if last then
				far = math.max(far, math.sqrt((x - last[1]) ^ 2 + (z - last[2]) ^ 2))
			end
			last = { x, z }
			if what and did[#did] ~= what then
				table.insert(did, what)
			end
			if what == "joke" then
				return did, leg, x, z, far, plan
			end
		end
		error("he never gets there")
	end

	describe("The evening before Suction Night", function()
		it("begins the day before the bell, for whoever has a yard for it and has not won a night", function()
			Opening.pretend(12)
			expect(Eve.on(0, 3, 0)).toBe(false)
			Opening.pretend(13)
			expect(Eve.on(0, 3, 0)).toBe(true)
			expect(Opening.open("night", 0, { step = 3 })).toBe(false) -- it does not ring yet
			expect(Eve.on(0, 2, 0)).toBe(false)
			Opening.pretend(40)
			expect(Eve.on(0, 3, 0)).toBe(true) -- whoever starts later has her own evening before
			expect(Eve.on(0, 3, 1)).toBe(false)
			Opening.pretend(nil)
			expect({ Eve.comes(12), Eve.comes(18), Eve.comes(20), Eve.comes(2), Eve.comes(6) }).toEqual({
				false,
				false,
				true,
				true,
				false,
			})
		end)

		it("hops for his hat, sucks at the mill, and steps on the mushroom she was given", function()
			local gong = { recipe = "toon_gong", x = 4, z = -10, size = 1 } -- nearer to the bell, and yet not the first joke
			local did, leg, x, z, far, plan = walks({ a = MILL, b = MUSHROOM, c = gong })
			expect(did).toEqual({ "hop", "suck", "joke" })
			expect(leg.slot).toBe("b")
			expect(plan.legs[2].slot).toBe("a")
			expect(math.sqrt((x - MUSHROOM.x) ^ 2 + (z - MUSHROOM.z) ^ 2) < 12).toBe(true)
			expect(far < 1.2).toBe(true) -- he walks, also from one thing to the next
			expect(Eve.long(plan) > 10 and Eve.long(plan) < 40).toBe(true)
		end)

		it("finds his joke in every yard: the bell, when nothing else plays", function()
			local did, leg = walks({ a = MILL })
			expect(did).toEqual({ "hop", "suck", "joke" })
			expect(leg.slot).toBe(nil)
			did = walks({})
			expect(did).toEqual({ "hop", "joke" })
			did, leg = walks({ c = { recipe = "toon_gong", x = 4, z = -10, size = 1 } })
			expect(leg.slot).toBe("c")
		end)
	end)
end
