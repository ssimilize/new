-- Where the Hills lie and what is round them: nothing in the wrong land, no door inside a flank, no hiding place under water.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Form, Forms =
		t.Shared("Hills", "Config"), t.Shared("Hills", "Form"), t.Shared("Hills", "Forms")
	local Hollow, Rooms = t.Shared("Hills", "Hollow"), t.Shared("Hills", "Rooms")
	local Ground = t.Shared("Land", "Ground")
	local Lands = t.Content("Lands")

	-- In the frame of a Hill.
	local function own(row, x, z)
		local a = math.rad(row.turn)
		local dx, dz, c, s = x - row.x, z - row.z, math.cos(a), math.sin(a)
		return dx * c - dz * s, dx * s + dz * c
	end

	local function flank(row, x, z)
		local u, v = own(row, x, z)
		local far = math.sqrt(u * u + v * v)
		for back = 0, 40 do
			local k = (far - back) / far
			if Form.feet(Forms[row.form], u * k, v * k) > 1 then
				return back
			end
		end
		return 99
	end

	describe("The places of the Hills", function()
		it("lie in their own land, dry where one hides", function()
			for _, row in Config.Rows do
				for what, list in
					{ storm = row.storm, round = row.round, hides = row.hides, door = { row.door } }
				do
					for i, p in list do
						local label = row.name .. ", " .. what .. " " .. i
						if Lands.at(p[1], p[2]) ~= row.land then
							error(label .. " lies in " .. Lands.at(p[1], p[2]))
						end
						if (what == "hides" or what == "door") and Ground.Height(p[1], p[2]) < 0.5 then
							error(label .. " is under water")
						end
					end
				end
			end
		end)

		it("have a door in the flank, and room before it", function()
			for _, row in Config.Rows do
				local back = flank(row, row.door[1], row.door[2])
				if back < 1 or back > 8 then
					error(row.name .. ": from its door to its flank it is " .. back)
				end
				local x, z = Hollow.outside(row)
				expect(Form.feet(Forms[row.form], own(row, x, z))).toBe(0)
				expect(math.abs(Ground.Height(x, z) - Ground.Height(row.door[1], row.door[2])) < 9).toBe(true)
				expect(Rooms[row.key] ~= nil).toBe(true)
			end
		end)
	end)
end
