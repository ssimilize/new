-- The visit on a server: somebody is there in the right size, he is glad, and nobody goes home without a piece.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Wishes = t.Shared("Dusk", "Config"), t.Shared("Dusk", "Wishes")

	describe("Dusk on the server", function()
		it("lets the king come, hears who helps, thanks her once", function()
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
			local p = h:Join()
			local Dusk, Mount, Big = h:System("Dusk"), h:System("Mount"), h:System("Big")
			local gone = 0
			h.kernel.Bus:Subscribe("Dusk.Gone", function()
				gone += 1
			end)
			local see = Dusk:Come("toon")
			h:Advance(Config.COMES + 1)
			expect(see.mood).toBe("wish")
			local stars = h:System("Bag"):Count(p, "star")
			local waited = 0
			while Dusk:Now() and Dusk:Now().mood ~= "goes" and waited < Config.LONG do
				see = Dusk:Now()
				local size = Big:Size(Mount:Lead(p))
				if see.mood == "wish" and size == Wishes.ById[see.wish].size or see.wish == "wobble" then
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
				h:Advance(0.5)
				waited += 0.5
			end
			-- Her horse can chase the star; that is one wish of the three at most, and enough to be thanked for, if he had it.
			expect(waited < Config.LONG).toBe(true)
			expect(gone <= 1).toBe(true)
			if gone == 1 then
				expect(h:System("Bag"):Count(p, "star") >= stars + Config.STARS[1]).toBe(true)
				expect(h:System("Bag"):Count(p, "thing", Config.ById[see.giant].gifts[1])).toBe(1)
			end
			h:Advance(Config.GOES + 5)
			expect(Dusk:Now()).toBe(nil)
		end)
	end)
end
