-- Mizzle's Hollow as numbers: what stands where, and that a kitten and a horse get into the drum by its tongue and by nothing else.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Wash, Hollow, Config =
		t.Shared("Hills", "Wash"), t.Shared("Hills", "Hollow"), t.Shared("Hills", "Config")
	local Motion = t.Shared("Mount", "Motion")
	local Vector3 = t.Roblox.Vector3
	local row = Config.ByKey.g_plush_1
	local M = Wash.MACHINE

	describe("Mizzle's Hollow", function()
		it("throws back whoever leans on a button, and never at the way out", function()
			for n = 1, Wash.BUTTON.many do
				local a = (n - 0.5) / Wash.BUTTON.many * 2 * math.pi
				local x, z = math.cos(a) * 51, math.sin(a) * 51
				expect(Wash.button(x, z)).toBe(n)
				expect(Wash.button(x * 0.9, z * 0.9)).toBe(nil)
			end
			for x = -Hollow.EXIT, Hollow.EXIT do
				expect(Wash.button(x, 53)).toBe(nil)
			end
			for n, one in Wash.PUDDLES do
				expect(Wash.puddle(one.x, one.z)).toBe(n)
				expect((one.x - Wash.MAT.x) ^ 2 + (one.z - Wash.MAT.z) ^ 2 > (Wash.MAT.r + one.r) ^ 2).toBe(
					true
				) -- not where one waits
			end
		end)

		it("has everything inside its walls and out of each other", function()
			local list = { { "tongue", 0, -36, 6 }, { "way in", 0, 40, 5 } }
			for i, p in Wash.Throws do
				table.insert(list, { "tub " .. i, p.x, p.z, p.r })
			end
			for i, p in Wash.LAMBS do
				table.insert(list, { "lamb " .. i, p.x, p.z, 4 })
			end
			for i, p in Wash.Shy do
				table.insert(list, { "shy one " .. i, p.x, p.z, 2 })
			end
			for i, a in list do
				if math.sqrt(a[2] ^ 2 + a[3] ^ 2) + a[4] * 0.9 > Wash.WALL then
					error(a[1] .. " stands in the wall")
				end
				for k = i + 1, #list do
					local b = list[k]
					if math.sqrt((a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2) < (a[4] + b[4]) * 0.95 then
						error(a[1] .. " stands in " .. b[1])
					end
				end
			end
			expect(#Wash.PEGS).toBe(#Wash.LAMBS + 2)
			expect(#Wash.KINDS).toBe(#Wash.LAMBS)
		end)

		local function walk(size, x, z, tx, tz, seconds)
			local world, frame = Hollow.world(row), Hollow.frame(row)
			local at = frame * Vector3.new(x, Wash.height(x, z), z)
			local me = Motion.new(at.X, at.Y, at.Z, 0, size)
			local p
			for _ = 1, seconds * 60 do
				p = frame:PointToObjectSpace(Vector3.new(me.x, me.y, me.z))
				local way = frame:VectorToWorldSpace(Vector3.new(tx - p.X, 0, tz - p.Z))
				local far = math.max(1, way.Magnitude)
				Motion.step(me, { x = way.X / far, z = way.Z / far }, 1 / 60, world)
			end
			return frame:PointToObjectSpace(Vector3.new(me.x, me.y, me.z))
		end

		it("lets her up the tongue into the drum", function()
			for size = 0, 1 do
				local p = walk(size, 0, -20, 0, M.z - 6, 4)
				if not Wash.drum(p.X, p.Z) or p.Y > M.y or p.Y < 2 then
					error("size " .. size .. " is at " .. tostring(p))
				end
			end
		end)

		it("and keeps the machine shut everywhere else", function()
			for size = 0, 1 do
				for _, x in { -14, 14 } do
					local p = walk(size, x, -24, x, M.z - 6, 3)
					if p.Z < M.z or p.Y > 4 then
						error("size " .. size .. " got in at " .. x .. ": " .. tostring(p))
					end
				end
			end
		end)
	end)
end
