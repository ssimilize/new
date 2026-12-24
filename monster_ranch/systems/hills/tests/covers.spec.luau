-- Granny Bun's Hollow: what stands where as numbers.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Covers, Hollow, Config =
		t.Shared("Hills", "Covers"), t.Shared("Hills", "Hollow"), t.Shared("Hills", "Config")
	local Motion = t.Shared("Mount", "Motion")
	local Vector3 = t.Roblox.Vector3
	local row = Config.ByKey.g_plush_2

	describe("Granny Bun's Hollow", function()
		it("has everything inside its walls and out of each other", function()
			local list = {
				{ "heap", 0, 0, Covers.WIDE },
				{ "oven", Covers.OVEN.x, Covers.OVEN.z, Covers.OVEN.r },
				{ "way in", 0, 40, 5 },
			}
			for i, p in Covers.Throws do
				table.insert(list, { "buns " .. i, p.x, p.z, p.r })
			end
			for i, p in Covers.Shy do
				table.insert(list, { "shy one " .. i, p.x, p.z, 2 })
			end
			for i, a in list do
				if math.sqrt(a[2] ^ 2 + a[3] ^ 2) + a[4] * 0.9 > Covers.WALL then
					error(a[1] .. " stands in the wall")
				end
				for k = i + 1, #list do
					local b = list[k]
					if math.sqrt((a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2) < (a[4] + b[4]) * 0.95 then
						error(a[1] .. " stands in " .. b[1])
					end
				end
			end
		end)

		it("has room to pull at every corner, and a hook for each blanket", function()
			for n, corner in Covers.CORNERS do
				local far = math.sqrt(corner.x ^ 2 + corner.z ^ 2)
				if far + Covers.PULL > Hollow.WIDE - 3 then
					error("no room at corner " .. n)
				end
				for _, p in Covers.Throws do
					if (p.x - corner.x) ^ 2 + (p.z - corner.z) ^ 2 < (p.r + 2) ^ 2 then
						error("corner " .. n .. " lies in the buns")
					end
				end
				for k = n + 1, Covers.MANY do
					local a, b = Covers.HOOKS[n].Position, Covers.HOOKS[k].Position
					if (a - b).Magnitude < 20 then
						error("blankets " .. n .. " and " .. k .. " hang over one another")
					end
				end
			end
		end)

		it("gets lower with every blanket, and one can walk over it", function()
			local before = math.huge
			for left = Covers.MANY, 0, -1 do
				local high = Covers.mound(0, 0, left)
				expect(high < before).toBe(true)
				before = high
			end
			expect(before).toBe(0)
			local world, frame = Hollow.world(row), Hollow.frame(row)
			for size = 0, 1 do
				local at = frame * Vector3.new(0, 0, 32)
				local me = Motion.new(at.X, at.Y, at.Z, 0, size)
				local way, top = frame:VectorToWorldSpace(Vector3.new(0, 0, -1)), 0
				for _ = 1, 300 do
					Motion.step(me, { x = way.X, z = way.Z }, 1 / 60, world)
					top = math.max(top, me.y - at.Y)
				end
				if top < Covers.mound(0, 0, 9) * 0.8 then
					error("size " .. size .. " comes only to " .. top)
				end
			end
		end)
	end)
end
