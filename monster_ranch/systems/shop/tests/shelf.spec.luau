-- The shelf on a small phone: trying on, buying, a present for a friend, a closed window, lost answers, three languages.
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Vector2 = t.Roblox.Vector2
	local FRAME = 1 / 30

	local function start(options: any?)
		local o = options or {}
		local h = t.TestKernel.new({ systems = { "pets", "worlds", "eggs", "decor", "toys", "shop" } })
		local Shop = t.Content("Shop")
		for index, row in Shop.List do
			row.product = 1000 + index
		end
		local p = h:Join()
		h:System("Pets"):Welcome(p, "staticat")
		h:System("Pets"):Welcome(p, "cindlet")
		local q = if o.friend then h:Join(nil, "Mika") else nil
		h:Step()
		local c = t.ClientHarness.new(h, p, {
			clients = { "pets", "decor", "toys", "shop" },
			viewport = o.viewport or Vector2.new(568, 320),
			network = o.network,
			localeId = o.localeId,
		})
		-- The phone has its own copy of the content.
		local mine = c:require(c.world.game:GetService("ReplicatedStorage").Content.Shop)
		for index, row in mine.List do
			row.product = 1000 + index
		end
		if q then
			local there = c.Instance.new("Player")
			there.Name, there.DisplayName, there.UserId = q.Name, q.DisplayName or q.Name, q.UserId
			there.Parent = c.world.game:GetService("Players")
		end
		c:Advance(1.5, FRAME)
		local shop = c.kernel:Get("Shop")
		return h, Shop, p, c, shop, q
	end
	local function inside(c, fn)
		c.world:Run(fn)
		c:Advance(1, FRAME)
	end
	local function named(c, name: string): any
		return c.playerGui:FindFirstChild(name, true) or error("nothing is called " .. name, 2)
	end
	local function tap(c, name: string)
		c:Click(named(c, name))
		c:Advance(1, FRAME)
	end
	local function clean(c)
		expect(table.concat(c:Problems(), " ; ")).toBe("")
		expect(table.concat(c.kernel.Core.UI.Gaps(), " ; ")).toBe("")
	end
	local function shut(c, p, product: number, paid: boolean)
		local market = c.world.game:GetService("MarketplaceService")
		RobloxMock.fire(market, "PromptProductPurchaseFinished", p.UserId, product, paid)
	end
	local function pay(h, p, product: number, receipt: string)
		return h.adapters._processReceipt({ PlayerId = p.UserId, ProductId = product, PurchaseId = receipt })
	end

	describe("Shop: the shelf", function()
		it(
			"the pet tries on what is in the box; the platform asks; the box comes with the receipt",
			function()
				local h, Shop, p, c, shop = start()
				inside(c, function()
					shop:Open()
				end)
				tap(c, "Box_box_jelly")
				expect(named(c, "Model"):FindFirstChild("jelly/hat_duck", true) ~= nil).toBe(true)
				c:Advance(1.8, FRAME)
				expect(named(c, "Model"):FindFirstChild("jelly/hat_duck", true)).toBe(nil)
				tap(c, "BuyIt")
				expect(c.world.log.prompts).toEqual({ { kind = "product", id = Shop.ById.box_jelly.product } })
				expect(shop.Buying()).toBe("box_jelly")
				tap(c, "BuyIt") -- busy: no second window
				expect(#c.world.log.prompts).toBe(1)
				pay(h, p, Shop.ById.box_jelly.product, "r1")
				c:Advance(1, FRAME)
				expect(shop.Buying()).toBe(false)
				expect(c:HasText("You have all of this already.")).toBe(true)
				tap(c, "BuyIt")
				expect(#c.world.log.prompts).toBe(1)
				clean(c)
			end
		)

		it("a window that is closed without paying costs nothing and leaves nothing hanging", function()
			local h, Shop, p, c, shop = start()
			inside(c, function()
				shop:Open("box_clay")
			end)
			tap(c, "BuyIt")
			shut(c, p, Shop.ById.box_clay.product, false)
			c:Advance(0.5, FRAME)
			expect(shop.Buying()).toBe(false)
			expect(next(h:Section(p, "Toys").hats)).toBe(nil)
			tap(c, "BuyIt")
			shut(c, p, Shop.ById.box_clay.product, true)
			c:Advance(27, 1 / 10)
			expect(shop.Buying()).toBe(false) -- said that it is on its way
			clean(c)
		end)

		it("a present: who gets it, paid, waiting, and kept in the end", function()
			local h, Shop, p, c, shop, q = start({ friend = true })
			inside(c, function()
				shop:Open("box_plush")
			end)
			tap(c, "ForAFriend")
			expect(c:HasText("Mika")).toBe(true)
			tap(c, "Friend_" .. q.UserId)
			h:Leave(q)
			pay(h, p, Shop.ById.box_plush.product, "r1")
			c:Advance(1, FRAME)
			tap(c, "Waits")
			tap(c, "KeepIt")
			expect(h:System("Toys"):Has(p, "plush_bunny")).toBe(true)
			expect(c.playerGui:FindFirstChild("Waits", true)).toBe(nil)
			clean(c)
		end)

		for _, locale in { "es-es", "pt-br" } do
			it("every word is there in " .. locale .. ", also with bad reception", function()
				local h, Shop, p, c, shop =
					start({ localeId = locale, network = { lag = 0.2, loss = 0.3, seed = 5 } })
				inside(c, function()
					shop:Open()
				end)
				tap(c, "ForAFriend")
				tap(c, "GiftBack")
				tap(c, "BuyIt")
				c:Advance(3, FRAME)
				pay(h, p, Shop.ById.box_toon.product, "r1")
				pay(h, p, Shop.ById.box_toon.product, "r2")
				c:Advance(3, FRAME)
				named(c, "Waits")
				clean(c)
			end)
		end

		it("opens and closes ten times without leaving anything", function()
			local _, _, _, c, shop = start()
			local function count(): number
				return #c.playerGui:GetDescendants()
			end
			local first
			for index = 1, 10 do
				inside(c, function()
					shop:Open()
				end)
				c.kernel.Router:Close("Shop.Shelf")
				c:Advance(1, FRAME)
				if index == 5 then
					first = count()
				end
			end
			expect(math.max(count(), first)).toBe(first)
			clean(c)
		end)
	end)
end
