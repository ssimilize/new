-- Village.Fit from afar: what is lent for a wish goes back in the same step when she may not touch the thing.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local BigRules = t.Content("Big")

	describe("Village and a cheat", function()
		it("a wish that was not made true lends no light", function()
			local h = t.TestKernel.new({
				systems = {
					"big",
					"bag",
					"land",
					"friends",
					"mount",
					"wild",
					"hold",
					"story",
					"home",
					"village",
				},
			})
			local Big, Mount, Home, Village =
				h:System("Big"), h:System("Mount"), h:System("Home"), h:System("Village")
			local POOL = 4 -- a horse and a house: never a hill, which costs eight
			function Big:Pool()
				return POOL
			end
			local p = h:Join()
			h:Advance(2)
			if Mount:Busy(p) then
				Mount:Give(p, Mount:Busy(p)) -- the film of the first evening is over
			end
			local lead = Mount:Lead(p)
			-- An honest ranch with an honest wish: the fountain as a hill. The home's own lights burn in another thing of hers.
			expect(Home:Add(p, "toon_fountain", 10, -8, 0) ~= nil).toBe(true)
			h:Section(p, "Village").asks.f1 = { wish = "boat", g = 0, who = "mole" }
			local other = Home:Add(p, "toon/cottage", -14, 6, 0)
			Big:SetSize(p, t.Shared("Home", "Rules").key(p.UserId, other), 3)
			Big:SetSize(p, t.Shared("Home", "Rules").key(p.UserId, other), 2)
			h:Advance(3)
			local row = Village:Asks(p).f1
			expect(row ~= nil and row.slot ~= nil and row.size == 3).toBe(true)
			-- She goes far away, and is as large as her own lights allow.
			local site = Home:Site(p)
			Mount:Put(p, site.x + 400, 0, site.z, "test")
			h:Advance(1)
			h:Call(p, "Big.Size", { key = lead, size = 2 })
			h:Advance(1)
			expect(h:Invoke(p, "Big.Size", { key = lead, size = 3 }).ok).toBe(false)
			local before = Big:Free(p)
			-- One request from afar. It is refused, and nothing of what was lent for it is still there.
			expect(h:Invoke(p, "Village.Fit", { user = p.UserId, name = "f1" }).ok).toBe(false)
			local got = Big:Free(p) - before
			h:Advance(1)
			h:Invoke(p, "Big.Size", { key = lead, size = 3 })
			expect(got).toBe(0)
			expect(Big:Size(lead)).toBe(2)
			-- Ten minutes of the same two requests.
			local hill, most = 0, 0
			for _ = 1, 300 do
				h:Advance(2)
				h:Invoke(p, "Village.Fit", { user = p.UserId, name = "f1" })
				h:Invoke(p, "Big.Size", { key = lead, size = 3 })
				hill += if Big:Size(lead) == 3 then 1 else 0
				most = math.max(most, Big:Free(p) + BigRules.cost(Big:Size(lead)))
			end
			expect({ hill, most <= POOL }).toEqual({ 0, true })
		end)
	end)
end
