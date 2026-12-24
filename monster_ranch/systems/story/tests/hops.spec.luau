-- Up onto the hat of the duck: every body, from every side, and between the ribs of the bridge. Numbers only.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Motion = t.Shared("Mount", "Motion")
	local Hops = t.Shared("Story", "Hops")
	local Lands, Vector3 = t.Content("Lands"), t.Roblox.Vector3
	local DT = 1 / 60

	-- She comes over the water to the first cushion with this speed and beside its middle. -> how it went
	local function run(size: number, first: number, side: number): any
		local start, hops = Hops.at(first), Hops.new()
		local world = {
			ground = function()
				return -10
			end,
			floor = function()
				return nil
			end,
			push = function(x, z)
				return x, z
			end,
			roof = function()
				return math.huge
			end,
		}
		local me = Motion.new(start.X + side, 0, start.Z - 30, math.pi, size)
		local out = { thrown = {}, bridge = {}, most = 0, at = nil :: any }
		for _ = 1, 60 * 12 do
			local input = { x = 0, z = if #out.thrown == 0 then 1 else 0, hold = false }
			Motion.step(me, input, DT, world)
			local what, n, push = hops:Step(DT, Vector3.new(me.x, me.y, me.z), me.vx, me.vz)
			if push then
				Motion.fling(me, push.up, push.x, push.z)
			end
			if what == "throw" then
				table.insert(out.thrown, n)
			elseif what == "hat" then
				out.at = Vector3.new(me.x, me.y, me.z)
				break
			end
			out.most = math.max(out.most, me.y)
			if math.abs(me.z - Lands.ById.jelly.z - 330) < 7 then
				table.insert(out.bridge, { x = me.x - Lands.ById.jelly.x, y = me.y })
			end
		end
		return out
	end

	describe("The cushions before the duck", function()
		it("throw a kitten, a horse and a house onto the hat, from every side", function()
			for size = 0, 2 do
				for _, side in { -9, 0, 9 } do
					local went = run(size, 1, side)
					expect(went.thrown).toEqual({ 1, 2, 3 })
					expect(went.at ~= nil and (went.at - Hops.at(4)).Magnitude < 6).toBe(true)
				end
			end
		end)

		it("take her along from the second or the third as well", function()
			expect(run(1, 2, 0).thrown).toEqual({ 2, 3 })
			expect(run(1, 3, 5).thrown).toEqual({ 3 })
		end)

		it("let her fly over the road, between two ribs of the bridge", function()
			for size = 0, 1 do
				local went = run(size, 1, 0)
				expect(#went.bridge > 0).toBe(true)
				for _, at in went.bridge do
					expect(at.y > 14).toBe(true)
					expect(at.x > -23 and at.x < -3).toBe(true) -- they stand at -26 and 0
				end
			end
		end)
	end)
end
