-- Whoever leaves while the giant is still here is thanked, but not again each time she comes back and leaves.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Wishes = t.Shared("Dusk", "Config"), t.Shared("Dusk", "Wishes")

	describe("Dusk and a cheat", function()
		it("one visit of the king thanks her once, however often she leaves and comes back", function()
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
			expect(thanked).toBe(1)
			expect(gifts).toBe(1)
			expect(stars <= Config.STARS[2]).toBe(true)
		end)

		-- Three do what the sheep wish; the fourth goes round and round, on the grass or in the train below it.
		for _, deep in { 0, -400 } do
			it(
				if deep == 0
					then "control: whoever runs along on the meadow has a small part in it"
					else "whoever goes round in the train far below him has none",
				function()
					local one = require("./Evening")(t).play("sheep", 4, {
						last = function(see: any, seconds: number)
							return see.x + 150 * math.cos(seconds / 8),
								deep,
								see.z + 150 * math.sin(seconds / 8)
						end,
					})
					expect(#one.granted >= 2).toBe(true)
					expect(one.thanked[one.players[1]]).toBe(1)
					expect(one.thanked[one.players[4]]).toBe(if deep == 0 then 1 else nil)
				end
			)
		end
	end)
end
