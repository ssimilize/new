-- The Hollow of Bolster as numbers: what lies where, the shaft, and the way of the little one.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Den, Hollow, Config =
		t.Shared("Hills", "Den"), t.Shared("Hills", "Hollow"), t.Shared("Hills", "Config")
	local row = Config.Rows[1]
	local WELL = Den.WELL

	local function toWell(x, z)
		return math.sqrt((x - WELL.x) ^ 2 + (z - WELL.z) ^ 2)
	end

	-- Everything that stands on the floor: name, x, z, how far it reaches.
	local function standing()
		local out = { { "slipper", Den.HOME.x, Den.HOME.z, 9 } }
		for i, p in Den.Lost do
			table.insert(out, { "lamp " .. i, p[2], p[3], 2.5 })
		end
		for i, p in Den.Throws do
			table.insert(out, { "sock " .. i, p.x, p.z, p.r * 0.7 })
		end
		for i, p in Den.Shy do
			table.insert(out, { "shy one " .. i, p.x, p.z, 2 })
		end
		return out
	end

	describe("Bolster's Hollow", function()
		it("has everything inside its walls, out of the shaft and out of each other", function()
			local list = standing()
			for i, a in list do
				if math.sqrt(a[2] ^ 2 + a[3] ^ 2) + a[4] > Den.WALL + 1 then
					error(a[1] .. " stands in the wall")
				end
				if toWell(a[2], a[3]) < WELL.r + a[4] * 0.8 then
					error(a[1] .. " hangs over the shaft")
				end
				for k = i + 1, #list do
					local b = list[k]
					if math.sqrt((a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2) < (a[4] + b[4]) * 0.75 then
						error(a[1] .. " stands in " .. b[1])
					end
				end
			end
		end)

		it("is soft to walk on: no step a kitten would stumble over", function()
			for x = -50, 50, 0.5 do
				for z = -50, 50, 0.5 do
					if x * x + z * z < 50 * 50 and toWell(x, z) > WELL.r + 2 then
						expect(math.abs(Den.height(x + 0.5, z) - Den.height(x, z)) < 0.9).toBe(true)
					end
				end
			end
		end)

		it("lets the little one go round the shaft from every lamp to every other", function()
			for _, a in Den.Lost do
				for _, b in Den.Lost do
					local x, z, steps = a[2], a[3], 0
					while math.sqrt((x - b[2]) ^ 2 + (z - b[3]) ^ 2) > 6.5 and steps < 80 do
						local tx, tz = Den.way(x, z, b[2], b[3])
						local dx, dz = tx - x, tz - z
						local long = math.max(0.01, math.sqrt(dx * dx + dz * dz))
						x, z = x + dx / long * math.min(3.4, long), z + dz / long * math.min(3.4, long)
						steps += 1
						if Den.over(x, z) then
							error(a[1] .. " to " .. b[1] .. ": into the shaft")
						end
					end
					expect(steps < 80).toBe(true)
				end
			end
		end)

		it("goes down a hundred studs, with a wall all the way", function()
			local world = Hollow.world(row)
			local frame = Hollow.frame(row)
			local Vector3 = t.Roblox.Vector3
			local mid = frame * Vector3.new(WELL.x, 0, WELL.z)
			expect(world.ground(mid.X, mid.Z) < frame.Position.Y - 100).toBe(true)
			for deep = 5, WELL.deep - 10, 7 do
				local far = frame * Vector3.new(WELL.x + 30, 0, WELL.z)
				local x, z = world.push(far.X, far.Z, 1, frame.Position.Y - deep, frame.Position.Y - deep + 3)
				local back = frame:PointToObjectSpace(Vector3.new(x, frame.Position.Y, z))
				expect(toWell(back.X, back.Z) <= Den.wide(-deep)).toBe(true)
			end
			-- And the place still counts as the Hollow down there.
			expect(Hollow.roof(row).low < frame.Position.Y - WELL.deep).toBe(true)
		end)
	end)
end
