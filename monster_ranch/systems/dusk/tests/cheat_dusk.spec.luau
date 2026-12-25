-- A cheat that works today: whoever leaves while the giant is still here is thanked, and thanked again each time she comes back and leaves.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local process = require("@lune/process")
	local Config, Wishes = t.Shared("Dusk", "Config"), t.Shared("Dusk", "Wishes")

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

	describe("Dusk and a cheat", function()
		known(
			"one visit of the king thanks her once, however often she leaves and comes back",
			"expected 6 to be 1",
			function()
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
						"nests",
						"hills",
						"dusk",
					},
				})
				local Dusk, Mount, Big, Bag =
					h:System("Dusk"), h:System("Mount"), h:System("Big"), h:System("Bag")
				function Big:Pool()
					return 12
				end
				local p = h:Join()
				local thanked = 0
				h.kernel.Bus:Subscribe("Dusk.Gone", function()
					thanked += 1
				end)
				Dusk:Come("toon")
				h:Advance(Config.COMES + 1)
				-- Honest work until the first wish has moved.
				local waited = 0
				while Dusk:Now() and Dusk:Now().share < 0.3 and waited < 60 do
					local see = Dusk:Now()
					if see.mood == "wish" then
						local key, row = Mount:Lead(p), Wishes.ById[see.wish]
						if Big:Size(key) ~= row.size then
							Big:SetSize(p, key, row.size)
						end
						local x, z = Wishes.seat(see, 1)
						if see.wish == "cherry" then
							x, z = Wishes.cake(see, see.spot)
						elseif see.wish == "race" then
							x, z = Wishes.star(see, h.kernel.Clock.Unix())
						elseif see.wish == "hug" then
							x, z = Wishes.biscuit(see)
						end
						Mount:Put(p, x, h:System("Land"):Height(x, z), z, "test")
					end
					h:Advance(0.25)
					waited += 0.25
				end
				expect(Dusk:Now().share >= 0.3).toBe(true)
				local before = Bag:Count(p, "star")
				-- Six times out and in; she does nothing else.
				for _ = 1, 6 do
					p = h:Rejoin(p, 5)
					h:Advance(1)
				end
				expect(Dusk:Now() ~= nil).toBe(true) -- still the same visit
				local stars = Bag:Count(p, "star") - before
				local gifts = 0
				for _, id in Config.Giants[1].gifts do
					gifts += Bag:Count(p, "thing", id)
				end
				print(
					string.format(
						"dusk: thanked %d times, %d stars, %d gifts in one visit",
						thanked,
						stars,
						gifts
					)
				)
				expect(thanked).toBe(1)
			end
		)
	end)
end
