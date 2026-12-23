-- The basket on a small phone: buying, hats on heads, trails, lost answers, three languages.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")(t)
	local FRAME = World.FRAME
	local Trails = t.Content("Trails")

	local function open(c, toys, tab)
		World.inside(c, function()
			toys:Open(tab)
		end)
		c:Advance(1, FRAME)
	end
	local function tap(c, name)
		c:Click(World.named(c, name))
		c:Advance(1.2, FRAME)
	end

	describe("Toys: the basket", function()
		it(
			"a hat is bought and worn, by the model and by the pet on the grass; a tap takes it off",
			function()
				local h, p, c, toys, parts = World.start({ lines = { "staticat" }, hearts = 9 })
				open(c, toys, "hat")
				tap(c, "Toy_toon_crown")
				local save = h:Section(p, "Toys")
				expect(save.hats).toEqual({ toon_crown = true })
				expect(save.worn).toEqual({ staticat = "toon_crown" })
				expect(parts.hats.on.staticat.id).toBe("toon_crown")
				local model = World.named(c, "Model"):FindFirstChild("toon/hat_crown", true)
				expect(model ~= nil).toBe(true)
				local body = c.kernel:Get("Pets"):Body("staticat")
				local hat = body.model:FindFirstChild("toon/hat_crown", true)
				expect((hat:GetPivot().Position - body:Anchor("head").WorldPosition).Magnitude < 1).toBe(true)
				tap(c, "Toy_toon_crown")
				expect(save.worn).toEqual({})
				expect(next(parts.hats.on)).toBe(nil)
				expect(c.kernel:Get("Decor"):Hearts()).toBe(3)
				World.clean(c)
			end
		)

		it("a food goes from its card into the hand; a trail is put on", function()
			local h, p, c, toys, parts = World.start({ hearts = 200 })
			open(c, toys, "trail")
			local id = Trails.List[1].id
			tap(c, "Toy_" .. id)
			expect(h:Section(p, "Toys").trail).toBe(id)
			c.kernel.Router:Close("Toys.Basket")
			c:Advance(0.5, FRAME)
			open(c, toys, "food")
			tap(c, "Toy_carrot")
			expect(parts.hand.Thing().id).toBe("carrot")
			tap(c, "ToysBasket")
			expect(parts.hand.On()).toBe(false)
			World.named(c, "Toy_carrot")
			World.clean(c)
		end)

		it("worlds that are open are open here, the others say where to fly", function()
			local _, _, c, toys = World.start({
				hearts = 50,
				before = function(h, p)
					h:System("Worlds"):Reach(p, 500)
				end,
			})
			open(c, toys, "toy")
			tap(c, "Toy_jelly_ball")
			expect(toys:_parts().hand.Thing().id).toBe("jelly_ball")
			World.inside(c, function()
				toys:_parts().hand:Close()
			end)
			open(c, toys, "toy")
			tap(c, "Toy_moon_ball")
			expect(c:HasText("Fly to its world first.")).toBe(true)
			World.clean(c)
		end)

		it("a lost answer costs once", function()
			local h, p, c, toys = World.start({ hearts = 9, network = { lag = 0.1, loss = 0.4, seed = 5 } })
			open(c, toys, "toy")
			c:Click(World.named(c, "Toy_toon_disc"))
			c:Advance(40, 0.1)
			local save = h:Section(p, "Toys")
			expect(save.toys.toon_disc).toBe(true)
			expect(h:Section(p, "Decor").spent).toBe(3)
		end)

		for _, locale in { "es-es", "pt-br" } do
			it("every word is there in " .. locale, function()
				local _, _, c, toys = World.start({ hearts = 9, localeId = locale })
				for _, tab in { "food", "toy", "hat", "trail" } do
					open(c, toys, tab)
					c.kernel.Router:Close("Toys.Basket")
					c:Advance(0.4, FRAME)
				end
				World.clean(c)
			end)
		end
	end)
end
