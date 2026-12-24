-- Burble's Hollow as numbers: what stands where, and the bubbles up to the shelves.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Deep, Hollow, Config =
		t.Shared("Hills", "Deep"), t.Shared("Hills", "Hollow"), t.Shared("Hills", "Config")
	local Toss, Motion = t.Shared("Hills", "Toss"), t.Shared("Mount", "Motion")
	local row = Config.ByKey.g_jelly_1
	local GLASS = Deep.GLASS

	describe("Burble's Hollow", function()
		it("has everything inside its walls, off the window and out of each other", function()
			local list = { { "window", GLASS.x, GLASS.z, GLASS.r + 1 } }
			for i, p in Deep.vents do
				table.insert(list, { "clam " .. i, p.x, p.z, p.r })
			end
			for i, p in Deep.Throws do
				table.insert(list, { "jelly " .. i, p.x, p.z, p.r })
			end
			for i, p in Deep.Shy do
				table.insert(list, { "shy one " .. i, p.x, p.z, 2 })
			end
			table.insert(list, { "castle", 37, 32, 4.5 })
			for i, a in list do
				if math.sqrt(a[2] ^ 2 + a[3] ^ 2) + a[4] * 0.9 > Deep.WALL then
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

		it("carries a kitten and a horse up in a bubble, and sets them down on the shelf", function()
			local world, frame = Hollow.world(row), Hollow.frame(row)
			local Vector3 = t.Roblox.Vector3
			for size = 0, 1 do
				for i, vent in Deep.vents do
					local shelf, deck = Deep.shelves[i], Deep.decks[#Deep.shelves + i]
					deck.y = Deep.height(vent.x, vent.z) + 0.9
					local at = frame * Vector3.new(vent.x, deck.y + 1, vent.z)
					local me = Motion.new(at.X, at.Y, at.Z, 0, size)
					me.air = true
					local function step()
						Motion.step(me, { x = 0, z = 0 }, 1 / 60, world)
						return frame:PointToObjectSpace(Vector3.new(me.x, me.y, me.z))
					end
					for _ = 1, 30 do
						step()
					end
					local p
					while deck.y < shelf.y + 3 do
						deck.y += 9 / 60
						p = step()
						if math.abs(p.Y - deck.y) > 1.2 then
							error("size " .. size .. " falls out of bubble " .. i .. " at " .. deck.y)
						end
					end
					deck.y = Deep.AWAY
					local way = frame:VectorToWorldSpace(Vector3.new(shelf.x - p.X, 0, shelf.z - p.Z))
					way *= 1 - 2 / math.max(4, way.Magnitude)
					local vx, vz = Toss(size, way.X, way.Z, shelf.y - p.Y, 34, 60)
					Motion.fling(me, 34, vx - me.vx, vz - me.vz)
					for _ = 1, 150 do
						p = step()
					end
					if math.abs(p.Y - shelf.y) > 0.5 then
						error("size " .. size .. " misses shelf " .. i .. ": " .. tostring(p))
					end
				end
			end
		end)

		it("holds whoever stands on the window, and has a ceiling", function()
			local world, frame = Hollow.world(row), Hollow.frame(row)
			local Vector3 = t.Roblox.Vector3
			local at = frame * Vector3.new(GLASS.x, 0, GLASS.z)
			expect(math.abs(world.ground(at.X, at.Z) - at.Y - GLASS.y) < 0.01).toBe(true)
			expect(math.abs(world.roof(at.X, at.Z) - at.Y - Deep.ROOF) < 0.01).toBe(true)
		end)
	end)
end
