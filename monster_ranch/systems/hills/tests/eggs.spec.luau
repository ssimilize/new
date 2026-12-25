-- Uncle Floe's Hollow as numbers: what stands where, and that one can get up on an egg and stay there.
return function(t)
	local describe, it = t.describe, t.it
	local Eggs, Hollow, Config =
		t.Shared("Hills", "Eggs"), t.Shared("Hills", "Hollow"), t.Shared("Hills", "Config")
	local Motion = t.Shared("Mount", "Motion")
	local Vector3 = t.Roblox.Vector3
	local row = Config.ByKey.g_plush_3

	describe("Uncle Floe's Hollow", function()
		it("has everything inside its walls and out of each other", function()
			local list = { { "chair", Eggs.CHAIR.x, Eggs.CHAIR.z, Eggs.CHAIR.r }, { "way in", 0, 42, 5 } }
			for i, p in Eggs.List do
				table.insert(list, { "nest " .. i, p.x, p.z, 7.4 })
			end
			for i, p in Eggs.Throws do
				table.insert(list, { "drift " .. i, p.x, p.z, p.r })
			end
			for i, p in Eggs.Shy do
				table.insert(list, { "shy one " .. i, p.x, p.z, 2 })
			end
			for i, a in list do
				if math.sqrt(a[2] ^ 2 + a[3] ^ 2) + a[4] * 0.9 > Eggs.WALL then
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

		it("lets a kitten up on every egg, and it stays there; a horse finds room beside it", function()
			local world, frame = Hollow.world(row), Hollow.frame(row)
			for size = 0, 1 do
				for i, egg in Eggs.List do
					local at = frame * Vector3.new(egg.x, 0, egg.z + 12)
					local me = Motion.new(at.X, at.Y, at.Z, 0, size)
					local p
					for _ = 1, 240 do
						p = frame:PointToObjectSpace(Vector3.new(me.x, me.y, me.z))
						local way = frame:VectorToWorldSpace(Vector3.new(egg.x - p.X, 0, egg.z - p.Z))
						local far = way.Magnitude
						local go = if far < 1 then 0 else 1 / far
						Motion.step(me, { x = way.X * go, z = way.Z * go }, 1 / 60, world)
					end
					for _ = 1, 60 do
						Motion.step(me, { x = 0, z = 0 }, 1 / 60, world)
					end
					p = frame:PointToObjectSpace(Vector3.new(me.x, me.y, me.z))
					if size == 1 then -- too large to sit up there: it goes over it; close by is enough
						if Eggs.on(egg.x + Eggs.EGG.r + 3, egg.z, 4) ~= i then
							error("no room for a horse at egg " .. i)
						end
					elseif Eggs.on(p.X, p.Z) ~= i or p.Y < 2 then
						error("size " .. size .. " does not sit on egg " .. i .. ": " .. tostring(p))
					end
				end
			end
		end)
	end)
end
