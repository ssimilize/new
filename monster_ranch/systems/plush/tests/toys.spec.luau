-- The toe, the washer and the sheep.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Kick = t.Shared("Plush", "Config"), t.Shared("Plush", "Kick")
	local Tug, Wash = t.Shared("Plush", "Tug"), t.Shared("Plush", "Wash")

	describe("Kick", function()
		it("curls, then kicks, and forgets whoever stands still", function()
			local rubbed, seen = 0, {}
			for _ = 1, 40 do
				local what
				rubbed, what = Kick.rub(rubbed, 0.1, true)
				if what then
					table.insert(seen, what)
				end
			end
			expect(seen[1]).toBe("curl")
			expect(seen[2]).toBe("kick")
			rubbed = Kick.rub(1.5, 1, false)
			expect(rubbed).toBe(0)
		end)

		it("lands every size where it says, high enough over the foot, and a kitten the highest", function()
			local last = math.huge
			for size = 0, 2 do
				local kick = Kick.of(size)
				local x, y, z = Kick.at(size, Config.TOE.x, 20, Config.TOE.z, 45, 1)
				expect(x == kick.x and z == kick.z and math.abs(y - 45) < 1e-6).toBe(true)
				local _, top = Kick.at(size, Config.TOE.x, 20, Config.TOE.z, 45, 0.5)
				expect(top - 45 < last and top > 60).toBe(true)
				last = top - 45
			end
			expect(Kick.of(3).hug).toBe(true)
		end)
	end)

	describe("Giggle", function()
		local Giggle, G = t.Shared("Plush", "Giggle"), t.Shared("Plush", "Config").GIGGLE
		it("runs once from feet to pillow, six studs high, and is nowhere before and after", function()
			local top, last = 0, math.huge
			for i = 0, 60 do
				local crest = Giggle.crest(100, 100 + i / 10)
				expect(crest <= last).toBe(true)
				last = crest
				top = math.max(top, Giggle.lift(100, 100 + i / 10, crest, 0))
			end
			expect(math.abs(top - G.high) < 0.01).toBe(true)
			for x = -650, 650, 50 do
				expect(Giggle.lift(100, 99.9, x, 0)).toBe(0)
				expect(Giggle.lift(100, 106.1, x, 0)).toBe(0)
				expect(Giggle.lift(100, 103, x, 640)).toBe(0) -- the seam lies still
			end
		end)

		it("has no step in it anywhere: nobody stumbles over a laugh", function()
			for i = 0, 60 do
				for x = -600, 600, 4 do
					local a = Giggle.lift(0, i / 10, x, 40)
					expect(math.abs(Giggle.lift(0, i / 10, x + 1, 40) - a) < 0.45).toBe(true)
				end
			end
		end)

		it("throws a kitten and a horse once, and sways under a house", function()
			for size = 0, 3 do
				local n = 0
				for i = 0, 7 * 60 do
					n += if Giggle.throws(0, i / 60, (i + 1) / 60, 0, 0, size) then 1 else 0
				end
				expect(n).toBe(if size < 2 then 1 else 0)
			end
		end)
	end)

	describe("Wash", function()
		it("lets in who comes in time, one hill, nobody twice", function()
			local wash = Wash.new(100)
			expect(Wash.enter(wash, "a", 3, 101)).toBe(true)
			expect(select(2, Wash.enter(wash, "a", 3, 101))).toBe("twice")
			expect(select(2, Wash.enter(wash, "b", 3, 102))).toBe("full")
			expect(Wash.enter(wash, "b", 0, 102)).toBe(true)
			expect(select(2, Wash.enter(wash, "c", 0, 108.1))).toBe("shut")
			expect(Wash.phase(wash, 108 + 7 * Config.WASH.round + 0.01)).toBe("over")
		end)

		it("throws further whoever holds on at the jerk; mashing and holding all the time do not", function()
			local function play(when)
				local wash = Wash.new(0)
				Wash.enter(wash, "me", 0, 0)
				for i = 0, 7 * 15 do
					local now = Config.WASH.door + i * 0.1 + 0.01
					local _, _, share = Wash.phase(wash, now)
					if when(share) then
						Wash.hold(wash, "me", now)
					end
				end
				return wash.who.me.held
			end
			expect(play(function(share)
				return share > 0.7
			end)).toBe(7)
			expect(play(function()
				return true
			end)).toBe(0)
			-- Whoever answers the jerk, a little later: that is what a hand does.
			expect(play(function(share)
				return share < 0.12
			end) >= 5).toBe(true)
			local good, idle = Wash.new(0), Wash.new(0)
			Wash.enter(good, "me", 0, 0)
			good.who.me.held = 7
			Wash.enter(idle, "me", 0, 0)
			expect(Wash.out(good, "me") > 2 * Wash.out(idle, "me")).toBe(true)
		end)
	end)

	describe("Tug", function()
		-- keen: walks while they get their breath, stands while they heave. dull: walks all the time.
		local function war(force, keen, most)
			local tug = Tug.new()
			for i = 1, most * 10 do
				local dig = keen and Tug.heaves(tug)
				local over = Tug.step(tug, 0.1, if dig then 0 else force, if dig then force else 0)
				if over then
					return over, i / 10
				end
			end
			return "still", most
		end

		it("is lost alone, won by all twelve, and with a hill it is a question of timing", function()
			expect(war(3, true, 120)).toBe("lost")
			expect(war(8, false, 120)).toBe("lost")
			local over, seconds = war(8, true, 120)
			expect(over).toBe("won")
			expect(seconds > 20 and seconds < 60).toBe(true)
			local all, quick = war(12, false, 120)
			expect(all).toBe("won")
			local _, best = war(12, true, 120)
			expect(best < quick and quick < 40).toBe(true)
		end)

		it(
			"goes back to the middle by itself, and after a fall into the buttons there is a breath",
			function()
				local tug = Tug.new()
				tug.rope = -0.99
				expect(Tug.step(tug, 0.1, 1, 0)).toBe("lost")
				expect(Tug.step(tug, 0.1, 12, 0)).toBe(nil)
				for _ = 1, 200 do
					Tug.step(tug, 0.1, 0, 0)
				end
				expect(math.abs(tug.rope) < 0.01).toBe(true)
			end
		)
	end)

	describe("Pals", function()
		local Pals = t.Shared("Plush", "Pals")
		local function smooth(way, seconds)
			local x0, y0, z0 = way(0)
			local most = 0
			for i = 1, 200 do
				local x, y, z = way(i / 200)
				most = math.max(most, math.sqrt((x - x0) ^ 2 + (y - y0) ^ 2 + (z - z0) ^ 2) / (seconds / 200))
				x0, y0, z0 = x, y, z
			end
			return most
		end
		it("the crane goes up without a jerk and ends on its cloud", function()
			local L = Config.LIFT
			expect(smooth(Pals.lift, L.seconds) < 160).toBe(true)
			local x, up, z = Pals.lift(1)
			expect(math.abs(x - L.to.x) + math.abs(up - L.up) + math.abs(z - L.to.z) < 0.01).toBe(true)
		end)
		it("the bear lifts from his arms onto his head", function()
			local H = Config.HUG
			expect(smooth(Pals.hug, H.seconds) < 330).toBe(true)
			local x, up, z, squeeze = Pals.hug(1)
			expect(math.abs(x - H.to.x) + math.abs(up - H.up) + math.abs(z - H.to.z) + squeeze < 0.01).toBe(
				true
			)
			local _, _, _, held = Pals.hug(0.5)
			expect(held).toBe(1)
		end)
		it("the needle takes up from the cushion, knits, shows the open lands and brings back", function()
			local N = Config.NEEDLE
			expect(smooth(Pals.needle, N.seconds) < 160).toBe(true)
			for _, t in { 0, 1 } do
				local x, up, z, stitch = Pals.needle(t)
				expect(
					math.abs(x - N.to.x) + math.abs(up - N.up) + math.abs(z - N.to.z) + math.abs(stitch)
						< 0.01
				).toBe(true)
			end
			local high, low = 0, 1e4
			for i = 20, 80 do
				local x, up, z, stitch = Pals.needle(i / 100)
				expect(math.abs(x - N.knob.x) + math.abs(z - N.knob.z) < 0.01).toBe(true)
				expect(math.abs(up - stitch - N.knob.up) < 0.01).toBe(true)
				high, low = math.max(high, stitch), math.min(low, stitch)
			end
			expect(high > N.stitch * 0.9 and low < -N.stitch * 0.9).toBe(true)
			local lands = Pals.lands()
			expect(#lands >= 2 and #lands <= 3 and lands[1].id == "toon").toBe(true)
			local before = 0
			for i = 0, 100 do
				local n, share = Pals.sees(i / 100, #lands)
				expect(n >= before and n >= 1 and n <= #lands and share >= 0 and share <= 1).toBe(true)
				before = n
			end
			expect(before).toBe(#lands)
		end)
		it("knows the pig from the sheep and the cushion from both", function()
			local x, z = Config.SHEEP.x, Config.SHEEP.z
			expect(Pals.pig(x + 60, 50, z)).toBe(true)
			expect(Pals.pig(x + 60, 150, z)).toBe(false)
			expect(Pals.pig(x + 90, 50, z)).toBe(false)
			expect(Pals.top(x + 20, 366, z)).toBe(true)
			expect(Pals.top(x + 20, 300, z)).toBe(false)
		end)
		it("the sheep warns before she shakes", function()
			local before
			for i = 0, 480 do
				local phase = Pals.sheep(i / 10)
				if phase == "shakes" and before ~= "shakes" then
					expect(before).toBe("looks")
				end
				before = phase
			end
		end)
	end)
end
