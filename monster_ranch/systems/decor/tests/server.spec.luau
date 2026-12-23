-- Decor, the server: hearts, buying, placing, presents, food, saving; and the laziest cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Config = t.Shared("Decor", "Rules"), t.Shared("Decor", "Config")
	local Lines = t.Content("Lines")

	local function start(hearts: number?, lines: { string }?)
		local h =
			t.TestKernel.new({ systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor" } })
		local p = h:Join()
		for _, line in lines or { "staticat" } do
			h:System("Pets"):Welcome(p, line)
		end
		h:System("Pets"):AddHearts(p, "staticat", hearts or 0)
		return h, p, h:System("Decor"), h:Section(p, "Decor")
	end

	describe("Decor server: hearts and the chest", function()
		it("a piece costs hearts once; her own hearts stay with her", function()
			local h, p, decor, save = start(5)
			expect(decor:Hearts(p)).toBe(5)
			expect(h:Call(p, "Decor.Buy", { id = "toon_bouncer", have = 1 })).toEqual({
				count = 2,
				hearts = 4,
			})
			-- The answer got lost and the phone asks again: still one, paid once.
			h:Advance(2)
			expect(h:Call(p, "Decor.Buy", { id = "toon_bouncer", have = 1 })).toEqual({
				count = 2,
				hearts = 4,
			})
			expect(h:System("Pets"):Get(p, "staticat").hearts).toBe(5)
			expect(save.spent).toBe(1)
			expect(decor:SpendHearts(p, 4.5, "x")).toBe(false)
			expect(decor:SpendHearts(p, -4, "x")).toBe(false)
			expect(decor:SpendHearts(p, 5, "x")).toBe(false)
			expect(decor:SpendHearts(p, 4, "x")).toBe(true)
			expect(decor:Hearts(p)).toBe(0)
		end)

		it(
			"no hearts, no piece; a world that is shut sells nothing; nobody orders what does not exist",
			function()
				local h, p, _, save = start(0)
				expect(h:Reject(p, "Decor.Buy", { id = "toon_bouncer", have = 1 })).toContain("hearts")
				h:System("Pets"):AddHearts(p, "staticat", 50)
				h:Advance(2)
				expect(h:Reject(p, "Decor.Buy", { id = "moon_ufo", have = 0 })).toContain("Fly to its world")
				h:Advance(2)
				h:Reject(p, "Decor.Buy", { id = "toon_castle", have = 0 })
				h:Reject(p, "Decor.Buy", { id = "toon_box", have = 0, count = 99 })
				h:Reject(p, "Decor.Buy", { id = "toon_box", have = 0, hearts = 0 })
				expect(save.spent).toBe(0)
				expect(save.owned).toEqual({ toon_bouncer = 1 })
			end
		)

		it("worlds and pages bring presents once, also after a rejoin", function()
			local h, p, _, save = start(0)
			expect(save.owned).toEqual({ toon_bouncer = 1 })
			h:System("Worlds"):Reach(p, 500)
			h:Step()
			expect(save.owned.jelly_whale).toBe(1)
			local open = h:System("Worlds"):Highest(p)
			for _, line in Lines.List do
				if line.world == "toon" then
					h:System("Pets"):Welcome(p, line.id)
				end
			end
			h:Step()
			for _, id in Config.PAGE.toon do
				expect(save.owned[id]).toBe(1)
			end
			local before = table.clone(save.owned)
			p = h:Rejoin(p, 60)
			expect(h:System("Worlds"):Highest(p)).toBe(open)
			expect(h:Section(p, "Decor").owned).toEqual(before)
		end)
	end)

	describe("Decor server: the grass", function()
		it("place, move, put away; the count never changes and neighbours see it", function()
			local h, p, _, save = start(0)
			local spot = h:Call(p, "Decor.Place", { id = "toon_bouncer", x = 0, z = 8, turn = 2 })
			h:Advance(2)
			-- Asked again because the answer got lost: the same one.
			expect(h:Call(p, "Decor.Place", { id = "toon_bouncer", x = 0, z = 8, turn = 2 })).toEqual(spot)
			expect(spot).toEqual({ slot = "s1", x = 0, z = 8, turn = 2 })
			h:Advance(3)
			local plot = "p" .. h:Session(p, "Ranch").plot
			local other = h:Join()
			expect(h:Client(other).global.Ranch.plots[plot].decor.s1.id).toBe("toon_bouncer")
			h:Call(p, "Decor.Move", { slot = "s1", x = 1, z = 9, turn = 7 })
			expect(save.placed.s1).toEqual({ id = "toon_bouncer", x = 1, z = 9, turn = 7 })
			h:Advance(3)
			expect(h:Client(other).global.Ranch.plots[plot].decor.s1.x).toBe(1)
			h:Call(p, "Decor.Away", { slot = "s1" })
			h:Advance(1)
			h:Call(p, "Decor.Away", { slot = "s1" }) -- the answer got lost
			expect(save.placed).toEqual({})
			expect(save.owned).toEqual({ toon_bouncer = 1 })
		end)

		it(
			"the laziest cheats: twice the same piece, on the seesaw, in each other, beyond the fence, somebody else's slot",
			function()
				local h, p, decor, save = start(0)
				h:Reject(p, "Decor.Place", { id = "toon_box", x = 0, z = 8, turn = 0 })
				h:Call(p, "Decor.Place", { id = "toon_bouncer", x = 0, z = 8, turn = 0 })
				h:Advance(1)
				expect(h:Reject(p, "Decor.Place", { id = "toon_bouncer", x = 10, z = 8, turn = 0 })).toContain(
					"chest"
				)
				decor:Give(p, "toon_bouncer", 5, "test")
				h:Advance(1)
				for _, at in
					{ { 1, 8 }, { 2, -17 }, { 28, 28 }, { 29, 0 }, { 0.5, 8 }, { 0 / 0, 8 }, { 1e9, 8 } }
				do
					h:Reject(p, "Decor.Place", { id = "toon_bouncer", x = at[1], z = at[2], turn = 0 })
					h:Advance(1)
				end
				h:Reject(p, "Decor.Place", { id = "toon_bouncer", x = 10, z = 8, turn = 8 })
				h:Advance(1)
				h:Reject(p, "Decor.Move", { slot = "s2", x = 10, z = 8, turn = 0 })
				h:Advance(1)
				h:Reject(p, "Decor.Move", { slot = "s1", x = 2, z = -17, turn = 0 })
				local other = h:Join()
				h:Reject(other, "Decor.Move", { slot = "s1", x = 10, z = 8, turn = 0 })
				h:Call(other, "Decor.Away", { slot = "s1" })
				expect(Rules.count(save.placed)).toBe(1)
				expect(save.placed.s1.x).toBe(0)
			end
		)

		it("no more than forty, and never more than twenty of one", function()
			local h, p, decor, save = start(0)
			expect(decor:Give(p, "toon_box", 1000, "test")).toBe(Config.OWNED)
			for index = 1, Config.MOST do
				save.placed["s" .. index] = { id = "jelly_whale", x = 0, z = 8, turn = 0 }
			end
			expect(h:Reject(p, "Decor.Place", { id = "toon_box", x = 10, z = 8, turn = 0 })).toContain("full")
			expect(decor:Give(p, "toon_castle", 1, "test")).toBe(0)
		end)

		it(
			"a rejoin finds everything where it stood; what cannot stand there any more lies in the chest",
			function()
				local h, p, _, save = start(0)
				h:Call(p, "Decor.Place", { id = "toon_bouncer", x = 0, z = 8, turn = 2 })
				p = h:Rejoin(p, 60)
				save = h:Section(p, "Decor")
				expect(save.placed.s1.turn).toBe(2)
				save.placed.s1.z = -17
				p = h:Rejoin(p, 60)
				expect(h:Section(p, "Decor").placed).toEqual({})
				expect(h:Section(p, "Decor").owned.toon_bouncer).toBe(1)
			end
		)
	end)

	describe("Decor server: food", function()
		it("the first bite of what she loves brings one heart, the thousandth none", function()
			local h, p, decor, save = start(0)
			local love = Rules.favourite("staticat")
			h:System("Worlds"):Reach(p, 5000)
			h:Step()
			local answer = h:Call(p, "Decor.Treat", { line = "staticat", food = love })
			expect(answer).toEqual({ taste = "love", first = true, hearts = 1 })
			for _ = 1, 5 do
				h:Advance(1)
				expect(h:Call(p, "Decor.Treat", { line = "staticat", food = love }).first).toBe(false)
			end
			expect(decor:Hearts(p)).toBe(1)
			expect(save.loved).toEqual({ staticat = love })
		end)

		it("nobody feeds a pet that lives elsewhere, or food from a world that is shut", function()
			local h, p = start(0)
			h:Reject(p, "Decor.Treat", { line = "budling", food = "apple" })
			h:Advance(1)
			h:Reject(p, "Decor.Treat", { line = "staticat", food = "noodles" })
			h:Advance(1)
			h:Reject(p, "Decor.Treat", { line = "staticat", food = "apple", times = 100 })
		end)
	end)
end
