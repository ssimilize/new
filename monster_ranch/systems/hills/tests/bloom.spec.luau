-- Posy's Hollow as numbers: what stands where, and the way up through her ear.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Bloom, Hollow, Config =
		t.Shared("Hills", "Bloom"), t.Shared("Hills", "Hollow"), t.Shared("Hills", "Config")
	local Toss, Motion = t.Shared("Hills", "Toss"), t.Shared("Mount", "Motion")
	local row = Config.Rows[2]

	describe("Posy's Hollow", function()
		it("has everything inside the petals, on dry moss, out of each other and out of the vine", function()
			local list =
				{ { "acorn", Bloom.HOME.x, Bloom.HOME.z, 6 }, { "vine", Bloom.EAR.x, Bloom.EAR.z, 13 } }
			for i, p in Bloom.Lost do
				table.insert(list, { "flower " .. i, p[2], p[3], 3 })
			end
			for i, p in Bloom.Throws do
				table.insert(list, { "toadstool " .. i, p.x, p.z, p.r })
			end
			for i, p in Bloom.Shy do
				table.insert(list, { "shy one " .. i, p.x, p.z, 2 })
			end
			table.insert(list, { "bridge", Bloom.BRIDGE.x, Bloom.BRIDGE.z, 4 })
			for i, a in list do
				if math.sqrt(a[2] ^ 2 + a[3] ^ 2) + a[4] * 0.9 > Bloom.WALL then
					error(a[1] .. " stands in the wall")
				elseif a[1] ~= "vine" and a[1] ~= "bridge" and Bloom.brook(a[2], a[3]) < 2.6 + a[4] * 0.6 then
					error(a[1] .. " stands in the brook")
				end
				for k = i + 1, #list do
					local b = list[k]
					if math.sqrt((a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2) < (a[4] + b[4]) * 0.95 then
						error(a[1] .. " stands in " .. b[1])
					end
				end
			end
		end)

		it("throws a kitten and a horse from leaf to leaf, up to the daisy in her ear", function()
			local world, frame = Hollow.world(row), Hollow.frame(row)
			local Vector3 = t.Roblox.Vector3
			for size = 0, 1 do
				local first = Bloom.decks[1]
				local at = frame * Vector3.new(first.x, first.y + 2, first.z)
				local me = Motion.new(at.X, at.Y, at.Z, 0, size)
				me.air = true
				local on, clock = 0, 0
				Bloom.down = false
				while on < #Bloom.decks and clock < 30 do
					Motion.step(me, { x = 0, z = 0 }, 1 / 60, world)
					clock += 1 / 60
					local p = frame:PointToObjectSpace(Vector3.new(me.x, me.y, me.z))
					for i, deck in Bloom.decks do
						if
							not me.air
							and math.abs(p.Y - deck.y) < 1
							and (p.X - deck.x) ^ 2 + (p.Z - deck.z) ^ 2 < deck.r ^ 2
						then
							on = math.max(on, i)
							local next_ = Bloom.decks[i + 1]
							if next_ then
								local way =
									frame:VectorToWorldSpace(Vector3.new(next_.x - p.X, 0, next_.z - p.Z))
								local vy = Bloom.UP
								local vx, vz = Toss(size, way.X, way.Z, next_.y - p.Y, vy, 60)
								Motion.fling(me, vy, vx - me.vx, vz - me.vz)
							end
							break
						end
					end
				end
				if on < #Bloom.decks then
					error("size " .. size .. " gets no further than leaf " .. on)
				end
				expect(clock < 12).toBe(true)
			end
		end)
	end)
end
