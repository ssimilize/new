-- The zip on the true shapes of the land: a house gets it open, and whoever is small falls in between the halves.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Quilt, Pull, Lining =
		t.Shared("Plush", "Config"),
		t.Shared("Plush", "Quilt"),
		t.Shared("Plush", "Pull"),
		t.Shared("Plush", "Lining")
	local Things, Ground = t.Shared("Land", "Things"), t.Shared("Land", "Ground")
	local Solids, Motion, Stuffs =
		t.Shared("Mount", "Solids"), t.Shared("Mount", "Motion"), t.Content("Stuffs")
	local ZIP = Config.ById.zip
	local SIDES = { ["plush/belly_in"] = -1, ["plush/belly_out"] = 1 }

	-- open = how far each of the two lengths stands open; pulls = the quilt carries whoever pulls
	local function world(open, pulls)
		local solids, count = Solids.new(), {}
		for index, row in Things.of("plush") do
			local shape = Solids.Shape(row.recipe)
			local lies = math.abs(row.pitch or 0) > 0.35 or math.abs(row.roll or 0) > 0.35
			if shape and not lies and not (pulls and row.recipe == "plush/slider") then
				local place, scale, side = Things.place(row, 1), row.scale or 1, SIDES[row.recipe]
				local _, yaw = place:ToOrientation()
				count[row.recipe] = (count[row.recipe] or 0) + 1
				local shift = if side then side * Quilt.shift(open[count[row.recipe]]) else 0
				solids:Set(
					"p" .. index,
					row.recipe,
					place.X,
					place.Y + shape.foot * scale,
					place.Z + shift,
					yaw,
					scale,
					row
				)
			end
		end
		local own = {
			ground = function(x, z)
				local y = Ground.Height(x, z)
				return if pulls then y + Quilt.lift(x - Config.LAND.x, z - Config.LAND.z) else y
			end,
		}
		for _, name in { "Floor", "Push", "Roof" } do
			own[string.lower(name)] = function(...)
				return solids[name](solids, ...)
			end
		end
		return own
	end

	describe("Plush, the quilt and the zip", function()
		it(
			"opens as the zip goes: the east length with the first half, the west one with the rest",
			function()
				expect(Quilt.parts(0)).toEqual({ 0, 0 })
				local half = Quilt.parts(0.5)
				expect(half[1]).toBe(1)
				expect(half[2]).toBe(0)
				expect(Quilt.parts(1)).toEqual({ 1, 1 })
				-- She is led up onto it and down again: nowhere a step.
				for x = -330, -50 do
					expect(math.abs(Quilt.lift(x, ZIP.z) - Quilt.lift(x + 1, ZIP.z)) < 2.2).toBe(true)
				end
				expect({ Quilt.lift(-50, ZIP.z), Quilt.lift(-330, ZIP.z), Quilt.lift(-200, 90) }).toEqual({
					0,
					0,
					0,
				})
			end
		)

		it(
			"lets a house of every stuff pull it as far as a kitten needs, from wherever she took it",
			function()
				local around = world({ 0, 0 }, true)
				for _, stuff in Stuffs.List do
					for _, from in { { -74, ZIP.z }, { -80, 6 }, { -78, -24 } } do
						local x, z = Config.at(from[1], from[2])
						local me = Motion.new(x, Ground.Height(x, z), z, 0, 2)
						me.law = stuff.move
						local state = Pull.new(ZIP)
						expect(Pull.grab(state, "me", Config.FORCE[3], from[1], from[2], Config.WIDE[3])).toBe(
							true
						)
						for _ = 1, 60 * 12 do
							Motion.step(me, { x = -1, z = 0, hold = false }, 1 / 60, around)
							Pull.put(
								state,
								"me",
								Config.FORCE[3],
								me.x - Config.LAND.x,
								me.z - Config.LAND.z,
								Config.WIDE[3]
							)
							Pull.step(state, 1 / 60)
						end
						if state.out < 0.49 then
							error(
								string.format(
									"%s from %d,%d: only %.2f, she is at %.0f,%.0f",
									stuff.id,
									from[1],
									from[2],
									state.out,
									me.x - Config.LAND.x,
									me.z - Config.LAND.z
								)
							)
						end
					end
				end
			end
		)

		it("lets a kitten and a horse fall in who walk onto the light from the padding", function()
			local around = world(Quilt.parts(0.5), false)
			local x0, x1 = Lining.mouth(0.5)
			for size = 0, 1 do
				for _, side in { -1, 1 } do
					local x, z = Config.at((x0 + x1) / 2, ZIP.z + side * 26)
					local me = Motion.new(x, Ground.Height(x, z) + 24, z, 0, size)
					me.law = Stuffs.ById.ink.move
					local fell = false
					for _ = 1, 60 * 4 do
						Motion.step(me, { x = 0, z = -side, hold = false }, 1 / 60, around)
						local px, pz = me.x - Config.LAND.x, me.z - Config.LAND.z
						if Lining.enters(size, px, pz, 0.5) and me.y < Ground.Height(me.x, me.z) + 34 then
							fell = true
							break
						end
					end
					expect(fell).toBe(true)
				end
			end
		end)
	end)
end
