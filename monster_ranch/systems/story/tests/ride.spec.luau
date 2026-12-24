-- The ride on Big Mama: whoever holds the stick, and whoever does not, meets the small man in time.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Ride, Config, Big = t.Shared("Story", "Ride"), t.Shared("Story", "Config"), t.Content("Big")
	local Rng = t.Package("Rng")

	-- hands(time, me) -> x, z      -> seconds, me
	local function play(hands, dt, size)
		local me, time = Ride.new(), 0
		while time < 120 do
			local x, z = hands(time, me)
			time += dt or 1 / 60
			if Ride.step(me, x, z, dt or 1 / 60, size) then
				break
			end
		end
		return time, me
	end
	local function far(me, at)
		return math.sqrt((me.x - at.x) ^ 2 + (me.z - at.z) ^ 2)
	end
	local function still()
		return 0, 0
	end

	describe("Story ride", function()
		it("trots there alone, through the lake, in less than a minute", function()
			local wet = math.huge
			local time, me = play(function(_, now)
				wet = math.min(wet, far(now, Config.LAKE))
				return 0, 0
			end)
			expect(time > 36 and time < Ride.LAST).toBe(true)
			expect(far(me, Config.BARON) <= Ride.NEAR).toBe(true)
			expect(wet < 40).toBe(true)
		end)

		it("gallops with a thumb down, and is there in half the time", function()
			local time = play(function(_, me)
				local x, z = Ride.at(math.min(1, (me.z + 620) / 1000))
				x, z = x - me.x, z + 60 - me.z
				local long = math.sqrt(x * x + z * z)
				return x / long, z / long
			end)
			expect(time < 30).toBe(true)
		end)

		it("goes wherever the hand points, also back, and that is felt at once", function()
			for _, way in { { 1, 0 }, { -1, 0 }, { 0, 1 }, { 0.7, 0.7 } } do
				local me = Ride.new()
				for _ = 1, 240 do
					Ride.step(me, 0, 1, 1 / 60)
				end
				local x, z = me.x, me.z
				for _ = 1, 240 do
					Ride.step(me, way[1], way[2], 1 / 60)
				end
				expect((me.x - x) * way[1] + (me.z - z) * way[2] > 60).toBe(true)
			end
			local me = Ride.new()
			for _ = 1, 600 do
				Ride.step(me, 0, 1, 1 / 60)
			end
			local z = me.z
			for _ = 1, 480 do
				Ride.step(me, 0, -1, 1 / 60)
			end
			expect(me.z < z - 60).toBe(true)
		end)

		it("is as fast as the body she has, and never leaves the land", function()
			for size = 0, 3 do
				local me = Ride.new()
				local fast = 0
				for _ = 1, 60 * 30 do
					Ride.step(me, -1, -0.2, 1 / 60, size)
					fast = math.max(fast, me.speed)
					expect(math.abs(me.x) <= Ride.EDGE and me.z >= Config.START.z).toBe(true)
				end
				expect(math.abs(fast - Big.SIZES[size + 1].speed) < 1).toBe(true)
			end
		end)

		it("has him come to whoever plays elsewhere, and waits for nobody longer than that", function()
			local rng = Rng.new(7)
			for _, hands in
				{
					function()
						return -1, 0
					end,
					function()
						return 0, -1
					end,
					function(time)
						return math.sin(time * 2), math.cos(time * 2)
					end,
					function()
						return rng:Float(-1, 1), rng:Float(-1, 1)
					end,
				}
			do
				expect(play(hands) <= Ride.LAST + 0.1).toBe(true)
			end
			expect(math.abs(play(function()
				return -1, 0
			end) - Ride.PATIENCE) < 0.1).toBe(true)
			expect(play(still, 1 / 60, 0) <= Ride.LAST + 0.1).toBe(true) -- a kitten that nobody leads
		end)

		it("is the same ride at 20 and at 120 frames", function()
			expect(math.abs(play(still, 1 / 20) - play(still, 1 / 120)) < 1.2).toBe(true)
		end)
	end)
end
