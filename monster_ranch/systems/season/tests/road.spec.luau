-- The road on a small phone: looking, taking, wearing, the second side, two seasons, lost answers, three languages.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2 = t.Roblox.Vector2
	local FRAME = 1 / 30
	local SPRING = 1804345200

	local function start(options: any?)
		local o = options or {}
		local systems = { "pets", "worlds", "eggs", "decor", "toys", "season" }
		local clients = { "pets", "decor", "toys", "season" }
		if o.shop then
			table.insert(systems, "shop")
			table.insert(clients, "shop")
		end
		local h = t.TestKernel.new({ systems = systems, startTime = o.time or SPRING - 86400 * 60 })
		local p = h:Join()
		h:System("Pets"):Welcome(p, "staticat")
		h:System("Season"):Step(p, o.steps or 0)
		if o.shop then
			for index, row in t.Content("Shop").List do
				row.product = 1000 + index
			end
		end
		h:Step()
		local c = t.ClientHarness.new(h, p, {
			clients = clients,
			viewport = Vector2.new(568, 320),
			network = o.network,
			localeId = o.localeId,
		})
		if o.shop then
			local mine = c:require(c.world.game:GetService("ReplicatedStorage").Content.Shop)
			for index, row in mine.List do
				row.product = 1000 + index
			end
		end
		c:Advance(1.5, FRAME)
		c.world:Run(function()
			c.kernel:Get("Season"):Open()
		end)
		c:Advance(1.2, FRAME)
		return h, p, c
	end
	local function find(c, name: string): any
		return c.playerGui:FindFirstChild(name, true)
	end
	local function tap(c, name: string)
		c:Click(find(c, name) or error("nothing is called " .. name, 2))
		c:Advance(1.2, FRAME)
	end
	local function clean(c)
		expect(table.concat(c:Problems(), " ; ")).toBe("")
		expect(table.concat(c.kernel.Core.UI.Gaps(), " ; ")).toBe("")
	end

	describe("Season: the road", function()
		it("opens at what waits; taken, it is put on at once; the next one says how far it is", function()
			local h, p, c = start({ steps = 4 })
			expect(find(c, "Model"):FindFirstChild("lantern/hat_lamp", true) ~= nil).toBe(true) -- tried on before
			tap(c, "TakeIt")
			expect(h:Section(p, "Toys").hats).toEqual({ lantern_lamp = true })
			tap(c, "UseIt")
			expect(h:Section(p, "Toys").worn).toEqual({ staticat = "lantern_lamp" })
			tap(c, "Stop_free2")
			expect(find(c, "TakeIt")).toBe(nil)
			expect(c:HasText("4 more flights or wishes")).toBe(true)
			expect(find(c, "Stop_more1")).toBe(nil) -- no shop: no second side, and no word about it
			clean(c)
		end)

		it("a thing for the ranch goes from the road into the hand", function()
			local h, p, c = start({ steps = 15 })
			tap(c, "Stop_free3")
			tap(c, "TakeIt")
			expect(h:System("Decor"):Count(p, "lantern_tree")).toBe(1)
			tap(c, "UseIt")
			expect(c.kernel.Router:Current() ~= "Season.Road").toBe(true)
			clean(c)
		end)

		it("with the shop: both sides, the way to the shelf, and everything passed can be taken", function()
			local h, p, c = start({ steps = 9, shop = true })
			tap(c, "Stop_more1")
			expect(find(c, "TakeIt")).toBe(nil)
			tap(c, "BothSides")
			expect(c.kernel.Router:Current()).toBe("Shop.Shelf")
			tap(c, "BuyIt")
			local row = t.Content("Shop").ById.season_lantern
			expect(c.world.log.prompts).toEqual({ { kind = "product", id = row.product } })
			h.adapters._processReceipt({ PlayerId = p.UserId, ProductId = row.product, PurchaseId = "r1" })
			c:Advance(1, FRAME)
			expect(h:System("Season"):Opened(p, "lantern")).toBe(true)
			c.kernel.Router:Close("Shop.Shelf")
			c:Advance(0.6, FRAME)
			c.world:Run(function()
				c.kernel:Get("Season"):Open()
			end)
			c:Advance(1, FRAME)
			tap(c, "Stop_more1")
			tap(c, "TakeIt")
			expect(h:System("Toys"):Has(p, "lantern_star")).toBe(true)
			clean(c)
		end)

		for _, locale in { "es-es", "pt-br" } do
			it("two seasons, bad reception, every word in " .. locale, function()
				local h, p, c = start({
					steps = 5,
					time = SPRING + 86400,
					localeId = locale,
					network = { lag = 0.2, loss = 0.3, seed = 7 },
				})
				tap(c, "TakeIt")
				c:Advance(3, FRAME)
				expect(h:System("Toys"):Has(p, "lantern_lamp")).toBe(true)
				tap(c, "Tab_spring")
				c:Advance(3, FRAME)
				expect(h:Section(p, "Season").now).toBe("spring")
				tap(c, "Stop_free2")
				tap(c, "Stop_free3")
				clean(c)
			end)
		end

		it("opens and closes ten times without leaving anything", function()
			local _, _, c = start({ steps = 20 })
			local first
			for index = 1, 10 do
				c.kernel.Router:Close("Season.Road")
				c:Advance(0.8, FRAME)
				if index == 5 then
					first = #c.playerGui:GetDescendants()
				end
				c.world:Run(function()
					c.kernel:Get("Season"):Open()
				end)
				c:Advance(0.8, FRAME)
			end
			c.kernel.Router:Close("Season.Road")
			c:Advance(0.8, FRAME)
			expect(math.max(first, #c.playerGui:GetDescendants())).toBe(first)
			clean(c)
		end)
	end)
end
