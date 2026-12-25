-- Where things are: nothing one plays lies on a sleeping Hill, and nothing is carried further than it may be. Pure rules, no server.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Tasks", "Config")
	local Hills, Forms = t.Shared("Hills", "Config"), t.Shared("Hills", "Forms")
	local Form = t.Shared("Hills", "Form")

	-- studs around the middle that belong to the place; its points need POINT
	local WIDE = {
		hole = 9,
		hat = 14,
		copy = 22,
		sumo = 33,
		pudding = 40,
		trail = 10,
		race = 10,
		dash = 10,
		rope = 30,
		flower = 38,
		picnic = 30,
		lamps = 24,
		turnip = 22,
		organ = 48,
	}
	local OTHER, POINT = 16, 10

	-- How much of the round lies on which Hill.
	local function on(land: string, x: number, z: number, wide: number): (number, string)
		local points, who = 0, ""
		for _, row in Hills.Rows do
			if row.land == land then
				local c, s = math.cos(math.rad(row.turn)), math.sin(math.rad(row.turn))
				for a = 0, 345, 15 do
					for _, far in { 0, wide / 2, wide } do
						local dx = x + math.sin(math.rad(a)) * far - row.x
						local dz = z + math.cos(math.rad(a)) * far - row.z
						if Form.feet(Forms[row.form], c * dx - s * dz, s * dx + c * dz) > 0 then
							points += 1
							who = row.name or row.key
						end
					end
				end
			end
		end
		return points, who
	end

	describe("The places", function()
		it("lie on the ground and not on somebody who may get up", function()
			for land, places in Config.PLACES do
				for _, place in places do
					if place.later then
						continue
					end
					local n, who = on(land, place.x, place.z, WIDE[place.kind] or OTHER)
					expect({ place.id, n, who }).toEqual({ place.id, 0, "" })
					for _, list in
						{ place.way or {}, place.beds or {}, if place.out then { place.out } else {} }
					do
						for i, point in list do
							local m, whom = on(land, point[1], point[2], POINT)
							expect({ place.id, i, m, whom }).toEqual({ place.id, i, 0, "" })
						end
					end
				end
			end
		end)

		it("have every bed as near as somebody may be carried, and in sight of the shelf", function()
			for _, places in Config.PLACES do
				for _, place in places do
					for i, bed in place.beds or {} do
						local far = math.sqrt((place.x - bed[1]) ^ 2 + (place.z - bed[2]) ^ 2)
						expect({ place.id, i, far < 245 and far < Config.LOOK }).toEqual({ place.id, i, true })
					end
				end
			end
		end)
	end)
end
