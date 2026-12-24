-- The ride on the hill: whoever holds the stick, and whoever does not, comes to the small man in time.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Ride, Config = t.Shared("Story", "Ride"), t.Shared("Story", "Config")
	local Rng = t.Package("Rng")

	-- hands(time, me) -> x, z      -> seconds, how far aside she was, the longest stay below walking speed
	local function play(hands, dt)
		local me, time, aside, slow = Ride.new(), 0, 0, 0
		local last = 0
		while true do
			local x, z = hands(time, me)
			local arrived = Ride.step(me, x, z, dt or 1 / 60)
			time += dt or 1 / 60
			expect(me.share >= last).toBe(true)
			last = me.share
			local wx, wz = Ride.at(me.share)
			aside = math.max(aside, math.sqrt((me.x - wx) ^ 2 + (me.z - wz) ^ 2))
			if me.speed < 12 and not arrived and time > 1 then
				slow += 1
			end
			if arrived or time > 120 then
				return time, aside, slow, me
			end
		end
	end

	describe("Story ride", function()
		it("finds the way alone in about twenty seconds", function()
			local time, aside, _, me = play(function()
				return 0, 0
			end)
			expect(time > 20 and time < 31).toBe(true)
			expect(aside < 30).toBe(true)
			local end_ = Config.WAY[#Config.WAY]
			local left = math.sqrt((me.x - end_.x) ^ 2 + (me.z - end_.z) ^ 2)
			expect(left < 40).toBe(true)
		end)

		it("follows the hand, and the hand is felt at once", function()
			local me = Ride.new()
			for _ = 1, 60 do
				Ride.step(me, 1, 0, 1 / 60)
			end
			expect(me.yaw < math.rad(180) and math.abs(me.yaw) < math.rad(170)).toBe(true) -- from south towards east
			for _ = 1, 60 do
				Ride.step(me, 1, 0, 1 / 60)
			end
			expect(me.x > 18).toBe(true)
			local other = Ride.new()
			for _ = 1, 120 do
				Ride.step(other, -1, 0, 1 / 60)
			end
			expect(other.x < -18).toBe(true)
		end)

		it("arrives with hands that pull aside, back, or both at random", function()
			local rng = Rng.new(7)
			local all = {
				function()
					return 1, 0
				end,
				function()
					return -1, 0
				end,
				function()
					return 0, -1
				end,
				function(time)
					return math.sin(time * 2), math.cos(time * 2)
				end,
				function(time)
					return if time % 8 < 4 then 1 else -1, -1
				end,
				function()
					return rng:Float(-1, 1), rng:Float(-1, 1)
				end,
			}
			for _, hands in all do
				local time, aside = play(hands)
				expect(time < 62).toBe(true)
				expect(aside < Ride.ASIDE + 25).toBe(true)
			end
		end)

		it("is the same ride at 20 and at 120 frames", function()
			local slow = play(function()
				return 0.5, 1
			end, 1 / 20)
			local fast = play(function()
				return 0.5, 1
			end, 1 / 120)
			expect(math.abs(slow - fast) < 1.2).toBe(true)
		end)
	end)
end
