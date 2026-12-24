-- Ground that moves: into its numbers and out again is the same place, and nobody loses or wins speed by getting on.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Frames, Motion = t.Shared("Mount", "Frames"), t.Shared("Mount", "Motion")
	local CF = t.Roblox.CFrame

	local PACE = 18
	-- a giant that walks north-east in a wide curve, rocks, and carries his deck 64 studs over the ground
	local function giant(now: number): any
		local turn = now * 0.12
		return CF.new(100 + math.sin(turn) * 150, 64 + math.sin(now * 2) * 0.5, -40 + math.cos(turn) * 150)
			* CF.Angles(0, turn + 1, 0)
			* CF.Angles(math.sin(now) * 0.06, 0, math.cos(now) * 0.05)
	end

	describe("Frames", function()
		it("in and out again is the same place, at any second", function()
			local frames = Frames.new()
			frames:Set("h_1_0", giant)
			for now = 0, 60, 7 do
				local x, y, z, yaw = frames:In("h_1_0", now, 130, 70, 95, 2.5)
				local ox, oy, oz, back = frames:Out("h_1_0", now, x, y, z, yaw)
				expect(
					math.abs(ox - 130) + math.abs(oy - 70) + math.abs(oz - 95) + math.abs(back - 2.5) < 1e-3
				).toBe(true)
			end
			expect(frames:In("h_2_0", 0, 1, 2, 3)).toBe(nil)
			frames:Set("h_1_0", nil)
			expect(frames:Out("h_1_0", 0, 1, 2, 3)).toBe(nil)
		end)

		it("the deck stays level however he rocks: who stands still on it does not slide", function()
			local frames = Frames.new()
			frames:Set("h_1_0", giant)
			local least, most = math.huge, -math.huge
			for step = 0, 240 do
				local now = step / 60
				local _, y = frames:Out("h_1_0", now, 40, 0, -40, 0)
				local _, middle = frames:Out("h_1_0", now, 0, 0, 0, 0)
				least, most = math.min(least, y - middle), math.max(most, y - middle)
			end
			expect(most - least < 1e-3).toBe(true)
		end)

		it("knows whose deck a place is, the nearest when two giants stand close", function()
			local frames = Frames.new()
			frames:Set("a", function()
				return CF.new(0, 10, 0)
			end, { half = 60, low = -6, high = 200 })
			frames:Set("b", function()
				return CF.new(100, 10, 0)
			end, { half = 60, low = -6, high = 200 })
			expect(frames:Find(0, 45, 12, 0)).toBe("a")
			expect(frames:Find(0, 55, 12, 0)).toBe("b")
			expect(frames:Find(0, 20, 0, 0)).toBe(nil) -- under his belly
			expect(frames:Find(0, 300, 12, 0)).toBe(nil)
		end)

		it("who jumps off flies on with his speed, and a horse on deck runs as on the ground", function()
			local frames = Frames.new()
			frames:Set("h_1_0", function(now)
				return CF.new(now * PACE, 64, 0) * CF.Angles(0, 0.7, 0)
			end)
			local vx, vy, vz = frames:Way("h_1_0", 3, 20, -10)
			expect(math.abs(vx - PACE) + math.abs(vy) + math.abs(vz) < 0.05).toBe(true)
			-- a second over the deck, in his numbers; in the world his way comes on top of hers
			local me = Motion.new(0, 0, 0, 0, 1)
			local world = {
				ground = function()
					return 0
				end,
				floor = function()
					return nil
				end,
				push = function(x, z)
					return x, z, nil, 0
				end,
				roof = function()
					return math.huge
				end,
			}
			local ax, _, az = frames:Out("h_1_0", 0, me.x, me.y, me.z, 0)
			for _ = 1, 60 do
				Motion.step(me, { x = 0, z = -1, hold = false }, 1 / 60, world)
			end
			local bx, _, bz = frames:Out("h_1_0", 1, me.x, me.y, me.z, 0)
			local run = -me.z
			expect(run > 40).toBe(true)
			expect(math.abs((bx - ax) - (PACE - math.sin(0.7) * run)) < 0.1).toBe(true)
			expect(math.abs((bz - az) + math.cos(0.7) * run) < 0.1).toBe(true)
			-- a speed goes in and out without a loss
			local ix, iz = frames:Turn("h_1_0", 1, 30, -12, true)
			local ox, oz = frames:Turn("h_1_0", 1, ix, iz, false)
			expect(math.abs(ox - 30) + math.abs(oz + 12) < 1e-3).toBe(true)
		end)
	end)
end
