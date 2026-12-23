-- The shop's server: every purchase arrives once, whatever breaks on the way; and the laziest cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect

	local function start(players: number?)
		local h = t.TestKernel.new({ systems = { "pets", "worlds", "eggs", "decor", "toys", "shop" } })
		local Shop = t.Content("Shop")
		for index, row in Shop.List do
			row.product = 1000 + index
		end
		local out = {}
		for index = 1, players or 1 do
			out[index] = h:Join()
		end
		h:Step()
		return h, Shop, out[1], out[2]
	end
	local function pay(h, player, product: number, receipt: string)
		return h.adapters._processReceipt({
			PlayerId = player.UserId,
			ProductId = product,
			PurchaseId = receipt,
			CurrencySpent = 79,
		})
	end
	local function all(h, player, row): boolean
		for _, id in row.gives do
			if not h:System("Toys"):Has(player, id) then
				return false
			end
		end
		return true
	end

	describe("Shop: what is sold", function()
		it("is only looks that hearts can buy as well, and nothing until it has a product", function()
			local Shop, Rules, Toys = t.Content("Shop"), t.Shared("Shop", "Rules"), t.Content("Toys")
			for _, row in Shop.List do
				row.product = 0
			end
			expect(#Shop.List).toBe(9 + #t.Content("Seasons").List)
			expect(#Rules.sold()).toBe(0)
			expect(Rules.product(0)).toBe(nil)
			for _, row in Shop.List do
				expect(#row.gives >= 3).toBe(true)
				expect(row.robux > 0 and row.robux < 300).toBe(true)
				for _, id in if row.season then {} else row.gives do
					expect((Toys.HatById[id] or Toys.ById[id]).hearts > 0).toBe(true)
				end
			end
		end)
	end)

	describe("Shop: a purchase", function()
		it("is given once, however often the receipt comes", function()
			local h, Shop, p = start()
			local row = Shop.ById.box_jelly
			expect(h:Call(p, "Shop.Plan", { id = row.id, to = 0 }).product).toBe(row.product)
			expect(all(h, p, row)).toBe(false) -- asking is not paying
			expect(pay(h, p, row.product, "r1")).toBe("PurchaseGranted")
			expect(all(h, p, row)).toBe(true)
			expect(h:LastEvent(p, "Shop.Bought").payload).toEqual({ id = row.id })
			expect(pay(h, p, row.product, "r1")).toBe("PurchaseGranted")
			expect(h:Section(p, "Shop").receipts).toEqual({ "r1" })
			expect(#h:Section(p, "Shop").waiting).toBe(0)
		end)

		it("is not called done while the save fails, and is done when it works again", function()
			local h, Shop, p = start()
			local row = Shop.ById.box_clay
			local Data = h.kernel.Data
			local save = Data.Save
			Data.Save = function()
				return false
			end
			expect(pay(h, p, row.product, "r1")).toBe("NotProcessedYet")
			expect(pay(h, p, row.product, "r1")).toBe("NotProcessedYet")
			Data.Save = save
			expect(pay(h, p, row.product, "r1")).toBe("PurchaseGranted")
			expect(all(h, p, row)).toBe(true)
			expect(#h:Section(p, "Shop").receipts).toBe(1)
		end)

		it("waits for a player who is not here, and survives a rejoin", function()
			local h, Shop, p = start()
			local row = Shop.ById.box_moon
			expect(pay(h, { UserId = 999 }, row.product, "r0")).toBe("NotProcessedYet")
			expect(pay(h, p, 424242, "r0")).toBe("NotProcessedYet") -- not a thing of this shop: never swallowed
			expect(pay(h, p, row.product, "r1")).toBe("PurchaseGranted")
			local again = h:Rejoin(p) or p
			expect(all(h, again, row)).toBe(true)
			expect(pay(h, again, row.product, "r1")).toBe("PurchaseGranted")
			expect(#h:Section(again, "Shop").receipts).toBe(1)
		end)

		it("paid twice for the same: the second one is a present to give away", function()
			local h, Shop, p, q = start(2)
			local row = Shop.ById.box_foil
			pay(h, p, row.product, "r1")
			expect(pay(h, p, row.product, "r2")).toBe("PurchaseGranted")
			expect(h:Section(p, "Shop").waiting).toEqual({
				{ receipt = "r2", id = row.id, to = 0, name = "" },
			})
			h:Advance(2)
			h:Invoke(p, "Shop.Send", { receipt = "r2", to = q.UserId })
			expect(all(h, q, row)).toBe(true)
			expect(#h:Section(p, "Shop").waiting).toBe(0)
			h:Advance(2)
			expect(h:Call(p, "Shop.Send", { receipt = "r2", to = q.UserId }).kept).toBe(true) -- a lost answer
			expect(h:Section(q, "Shop").got).toEqual({ "r2" })
		end)
	end)

	describe("Shop: the second side of a season", function()
		it("opens once, for oneself or a friend, and waits for its day", function()
			local h = t.TestKernel.new({
				systems = { "pets", "worlds", "eggs", "decor", "toys", "season", "shop" },
				startTime = 1804345200 - 3600,
			})
			local Shop = t.Content("Shop")
			for index, row in Shop.List do
				row.product = 1000 + index
			end
			local p, q = h:Join(), h:Join()
			h:Step()
			local row = Shop.ById.season_lantern
			expect(h:Reject(p, "Shop.Plan", { id = "season_spring", to = 0 })).toContain("not for sale")
			h:Advance(2)
			h:Call(p, "Shop.Plan", { id = row.id, to = q.UserId })
			expect(pay(h, p, row.product, "r1")).toBe("PurchaseGranted")
			local Season = h:System("Season")
			expect({ Season:Opened(p, "lantern"), Season:Opened(q, "lantern") }).toEqual({ false, true })
			h:Advance(2)
			expect(h:Reject(p, "Shop.Plan", { id = row.id, to = q.UserId })).toContain("already")
			expect(pay(h, p, row.product, "r2")).toBe("PurchaseGranted")
			expect(Season:Opened(p, "lantern")).toBe(true)
			expect(#h:Section(p, "Shop").waiting).toBe(0)
		end)
	end)

	describe("Shop: a present", function()
		it("goes to the friend, not to the buyer, and says who it is from", function()
			local h, Shop, p, q = start(2)
			local row = Shop.ById.box_plush
			h:Invoke(p, "Shop.Plan", { id = row.id, to = q.UserId })
			expect(pay(h, p, row.product, "r1")).toBe("PurchaseGranted")
			expect(all(h, q, row)).toBe(true)
			expect(all(h, p, row)).toBe(false)
			expect(#h:Section(p, "Shop").waiting).toBe(0)
			expect(h:LastEvent(q, "Shop.Present").payload.id).toBe(row.id)
			expect(h:LastEvent(p, "Shop.Sent").payload.id).toBe(row.id)
		end)

		it("waits when the friend has left, arrives when they meet again, and can be kept", function()
			local h, Shop, p, q = start(2)
			local row, other = Shop.ById.box_plush, Shop.ById.box_film
			h:Invoke(p, "Shop.Plan", { id = row.id, to = q.UserId })
			h:Leave(q)
			expect(pay(h, p, row.product, "r1")).toBe("PurchaseGranted")
			expect(#h:Section(p, "Shop").waiting).toBe(1)
			h:Advance(30)
			expect(#h:Section(p, "Shop").waiting).toBe(1)
			local back = h:Join(q.UserId)
			h:Advance(45)
			expect(all(h, back or q, row)).toBe(true)
			expect(#h:Section(p, "Shop").waiting).toBe(0)
			-- The same again, but kept.
			h:Invoke(p, "Shop.Plan", { id = other.id, to = (back or q).UserId })
			h:Leave(back or q)
			pay(h, p, other.product, "r2")
			h:Advance(2)
			expect(h:Call(p, "Shop.Send", { receipt = "r2", to = 0 }).kept).toBe(true)
			expect(all(h, p, other)).toBe(true)
			expect(#h:Section(p, "Shop").waiting).toBe(0)
		end)

		it("comes once even when the friend's save fails the first time", function()
			local h, Shop, p, q = start(2)
			local row = Shop.ById.box_fluff
			local Data = h.kernel.Data
			local save = Data.Save
			Data.Save = function(self, who, release)
				return who ~= q and save(self, who, release)
			end
			h:Invoke(p, "Shop.Plan", { id = row.id, to = q.UserId })
			pay(h, p, row.product, "r1")
			expect(#h:Section(p, "Shop").waiting).toBe(1)
			expect(h:Section(q, "Shop").got).toEqual({ "r1" })
			Data.Save = save
			h:Advance(30)
			expect(#h:Section(p, "Shop").waiting).toBe(0)
			expect(h:Section(q, "Shop").got).toEqual({ "r1" })
		end)
	end)

	describe("Shop: cheats", function()
		it("asking gives nothing; strangers, unknown boxes and full collections are refused", function()
			local h, Shop, p, q = start(2)
			local row = Shop.ById.box_toon
			expect(h:Reject(p, "Shop.Plan", { id = "box_gold", to = 0 })).toContain("BadRequest")
			expect(h:Reject(p, "Shop.Plan", { id = row.id, to = 0, robux = 0 })).toContain("BadRequest")
			expect(h:Reject(p, "Shop.Plan", { id = row.id, to = 77777 })).toContain("not here")
			for _ = 1, 5 do
				h:Advance(2)
				h:Invoke(p, "Shop.Plan", { id = row.id, to = 0 })
			end
			expect(all(h, p, row)).toBe(false)
			h:Advance(2)
			expect(h:Call(p, "Shop.Send", { receipt = "made up", to = q.UserId }).kept).toBe(true)
			expect(all(h, q, row)).toBe(false)
			pay(h, p, row.product, "r1")
			h:Advance(2)
			expect(h:Reject(p, "Shop.Plan", { id = row.id, to = 0 })).toContain("already")
			row.product = 0
			h:Advance(2)
			expect(h:Reject(p, "Shop.Plan", { id = row.id, to = q.UserId })).toContain("not for sale")
		end)

		it("remembers 200 receipts and no more", function()
			local h, _, p = start()
			local Rules = t.Shared("Shop", "Rules")
			local list = h:Section(p, "Shop").receipts
			for index = 1, 250 do
				Rules.remember(list, "r" .. index)
			end
			expect(#list).toBe(200)
			expect(list[200]).toBe("r250")
		end)
	end)
end
