-- No light is ever made or lost: in a thing, a hand, the air, a sack or the cart.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Light, Rules = t.Shared("Night", "Light"), t.Shared("Night", "Rules")
	local Big, Rng = t.Content("Big"), t.Package("Rng")

	local function book()
		return Light.new({ hands = { me = 12 }, things = { slide = 1, bed = 2, daisy = 0, tower = 3 } })
	end

	describe("Light", function()
		it("keeps the sum and never pays for a size twice, over 200 wild nights", function()
			for seed = 1, 200 do
				local rng = Rng.new(Rng.seed("light", seed))
				local one = Light.new({
					hands = { a = 12, b = 6 },
					things = { t1 = 0, t2 = 1, t3 = 2, t4 = 3, t5 = 0, t6 = 1 },
				})
				local now, here = 0, false
				local function thing()
					return "t" .. rng:Int(1, 6)
				end
				for _ = 1, 150 do
					now += rng:Float(0, 0.6)
					local who, sack = rng:Pick({ "a", "b" }), "m" .. rng:Int(1, 4)
					local what = rng:Int(1, 10)
					if what <= 4 then
						one:Draw(
							who,
							rng:Pick({ "me", thing() }),
							rng:Pick({ "me", thing(), thing() }),
							rng:Int(0, 3),
							now
						)
					elseif what == 5 then
						one:Shrink(who, thing())
					elseif what == 6 then
						one:Suck(thing(), sack)
					elseif what == 7 then
						one:Grab(who, sack)
					elseif what == 8 then
						if rng:Chance(0.5) then
							one:Burst(sack, who)
						else
							one:Cart(sack)
						end
					elseif what == 9 then
						if rng:Chance(0.5) then
							one:Take(thing())
						else
							one:Tip(who)
						end
					elseif here then
						one:Leave("c", 6, "a")
						here = false
					else
						one:Join("c", 6)
						one:Draw("c", "me", thing(), 2, now)
						here = true
					end
					one:Land(now)
					expect(one:Sum()).toBe(one.total)
					for _, row in one.things do
						expect(row.lights >= 0 and row.coming >= 0).toBe(true)
						expect(row.lights == 0 or row.by ~= nil and one.hands[row.by] ~= nil).toBe(true)
						expect(
							row.lights == 0 or row.awake and row.lights == Light.price(row.natural, row.size)
						).toBe(true)
					end
					for _, lights in one.hands do
						expect(lights >= 0).toBe(true)
					end
				end
			end
		end)

		it("flies a light over, wakes the thing, and gives back what is too much", function()
			local one = book()
			expect(one.things.bed.awake).toBe(false)
			local flight = one:Draw("me", "me", "bed", 2, 0)
			expect(flight.lights).toBe(3)
			expect(#one:Land(0.8)).toBe(0)
			expect(one:Land(0.9)[1].size).toBe(2)
			expect(one.things.bed.awake).toBe(true)
			-- from the panting bed into the slide: only what a horse needs, the rest stays a horse and one in the hand
			one:Draw("me", "bed", "slide", 1, 1)
			expect(one.things.bed.size).toBe(1)
			one:Land(2)
			expect(one.things.slide.size).toBe(1)
			expect(one.hands.me).toBe(12 - 3 + 1)
		end)

		it("pops twice when one stays on it: horse, then house, however it is sent", function()
			local one = book()
			one:Draw("me", "me", "slide", 1, 0)
			one:Draw("me", "me", "slide", 2, 0.05)
			one:Land(5)
			expect(one.things.slide.size).toBe(2)
			expect(one.hands.me).toBe(9)
		end)

		it("pays for a hill as far as the light goes, and says when there is none", function()
			local one = Light.new({ hands = { me = 4 }, things = { slide = 1, bed = 1 } })
			expect(one:Draw("me", "me", "slide", 3, 0).size).toBe(2)
			local flight, why = one:Draw("me", "me", "bed", 2, 0)
			expect(flight.size).toBe(1)
			flight, why = one:Draw("me", "me", "bed", 3, 0)
			expect(flight).toBe(nil)
			expect(why).toBe("short")
			flight, why = one:Draw("me", "nothing", "bed", 1, 0)
			expect(why).toBe("thing")
		end)

		it("wants one light for what is a kitten by nature, none for what one shrinks on purpose", function()
			local one = book()
			one:Draw("me", "me", "daisy", 0, 0)
			one:Land(5)
			expect(one.things.daisy.awake).toBe(true)
			expect(one.hands.me).toBe(11)
			one:Draw("me", "me", "bed", 2, 5)
			one:Land(9)
			expect(one:Shrink("me", "bed")).toBe(true)
			expect(one.things.bed.size == 0 and one.things.bed.awake).toBe(true)
			expect(one.hands.me).toBe(11)
		end)

		it(
			"goes from hill to house to horse under the hose, into the sack, the cart, and home when the machine laughs",
			function()
				local one = book()
				one:Draw("me", "me", "tower", 3, 0)
				one:Land(5)
				expect(one:Suck("tower", "nib")).toBe(5)
				expect(one:Suck("tower", "nib")).toBe(2)
				expect(one.things.tower.size).toBe(1)
				expect(one:Cart("nib")).toBe(7)
				expect(one:Home()).toBe(5)
				expect(one:Suck("tower", "pip")).toBe(1)
				expect(one:Burst("pip", "me")).toBe(1)
				expect(one:Tip("me")).toBe(7)
				expect(one:Home()).toBe(12)
			end
		)

		it("lets a stranger move her own light and nobody else's", function()
			local one = book()
			one:Join("mira", 6)
			one:Strange("mira", true)
			one:Draw("me", "me", "bed", 2, 0)
			one:Land(5)
			expect(one:Shrink("mira", "bed")).toBe(false)
			for _, way in { { "bed", "me", 0 }, { "bed", "slide", 1 }, { "me", "bed", 1 } } do
				local flight, why = one:Draw("mira", way[1], way[2], way[3], 5)
				expect(flight).toBe(nil)
				expect(why).toBe("theirs")
			end
			expect(one.things.bed.size).toBe(2)
			local was = table.clone(one.things.slide)
			expect(one:Draw("mira", "me", "slide", 2, 6) ~= nil).toBe(true)
			one:Land(9)
			expect(one:Shrink("mira", "slide")).toBe(true)
			expect(one.things.slide).toEqual(was) -- as she found it
			expect(one:Leave("mira", 6, "me")).toBe(6)
			expect(one:Sum()).toBe(12)
		end)

		it("lets a guest shrink my thing but not take my light, and take her own lantern home", function()
			local one = book()
			one:Join("mira", 6)
			one:Draw("me", "me", "bed", 2, 0)
			one:Land(5)
			one:Draw("mira", "bed", "me", 0, 5)
			expect(one.hands.me).toBe(12)
			expect(one.hands.mira).toBe(6)
			one:Draw("mira", "me", "slide", 2, 6)
			one:Land(9)
			one:Draw("mira", "me", "bed", 1, 9) -- still in the air
			expect(one:Leave("mira", 6, "me")).toBe(6)
			expect(one:Sum()).toBe(12)
			expect(#one:Land(20)).toBe(0)
		end)

		it("wakes twelve, six more a guest, and the giant lends a small home eight", function()
			expect(Light.awake(2, 0)).toBe(10)
			expect(Light.awake(56, 0)).toBe(Rules.AWAKE)
			expect(Light.awake(56, 5)).toBe(42)
			expect(Big.cost(3) <= Light.awake(0, 0)).toBe(true)
		end)
	end)
end
