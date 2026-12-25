-- A cheat that works today: Village.Fit from afar. The light that is missing is lent before anybody asks whether she may touch the thing; when
-- she may not, it stays in her hand, and the next request adds as much again.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")
	local BigRules = t.Content("Big")

	-- CHEATS=1 runs a known hole as a plain case, which fails with what is wrong today. Without it the case passes as long as the hole is
	-- there (`says` = how it fails), and fails once it is mended: then make it an `it`. previews/reports/cheats.md
	local function known(name: string, says: string, fn: () -> ())
		it(name, function()
			if process.env.CHEATS then
				return fn()
			end
			local ok, why = pcall(fn)
			if ok then
				error("this hole is mended: make it a plain case")
			elseif not string.find(tostring(why), says, 1, true) then
				error(why, 0)
			end
		end)
	end

	describe("Village and a cheat", function()
		known("a wish that was not made true lends no light", "expected true to be false", function()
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
			-- One request from afar. It is refused, and what was lent for it is still there.
			local why = h:Invoke(p, "Village.Fit", { user = p.UserId, name = "f1" }).err
			local got = Big:Free(p) - before
			h:Advance(1)
			h:Invoke(p, "Big.Size", { key = lead, size = 3 })
			print(
				string.format(
					"village: pool %d; Fit from afar says '%s' and leaves %d lights in her hand; own monster is size %d",
					POOL,
					tostring(why),
					got,
					Big:Size(lead)
				)
			)
			-- Ten minutes of the same two requests.
			local hill, all, most = 0, 0, 0
			for _ = 1, 300 do
				h:Advance(2)
				h:Invoke(p, "Village.Fit", { user = p.UserId, name = "f1" })
				h:Invoke(p, "Big.Size", { key = lead, size = 3 })
				all += 1
				hill += if Big:Size(lead) == 3 then 1 else 0
				most = math.max(most, Big:Free(p) + BigRules.cost(Big:Size(lead)))
			end
			print(
				string.format(
					"village: a hill in %d of %d looks; up to %d lights of her %d",
					hill,
					all,
					most,
					POOL
				)
			)
			expect(got > 0 and hill > 0.9 * all).toBe(false)
		end)
	end)
end
