-- The places of the first minute, by numbers: what the film leaves behind lies where the land has it, and nothing of anybody stands
-- where the eye comes close to the ground (design/wild/CAMERA.md).
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Toon, Tasks =
		t.Shared("Story", "Config"), t.Shared("Toon", "Config"), t.Shared("Tasks", "Config")
	local Things, Solids = t.Shared("Land", "Things"), t.Shared("Mount", "Solids")

	describe("the places of the first minute", function()
		it("the pops leave the four dents that hum later on", function()
			for i, dent in Config.DENTS do
				local hums = Toon.DENTS[5 - i]
				expect(math.abs(dent.x - hums.x) + math.abs(dent.z - hums.z) < 3).toBe(true)
			end
		end)

		it("nothing stands within twelve studs of the two in the grass", function()
			local near = {}
			local function ask(what: string, x: number, z: number, wide: number)
				if math.sqrt((x - Config.SNEEZE.x) ^ 2 + (z - Config.SNEEZE.z) ^ 2) - wide < 12 then
					table.insert(near, what)
				end
			end
			for _, row in Things.of("toon") do
				local shape = Solids.Shape(row.recipe)
				if shape then
					local at = Things.place(row, 1).Position
					ask(
						row.recipe,
						at.X,
						at.Z,
						math.max(shape.x1 - shape.x0, shape.z1 - shape.z0) / 2 * (row.scale or 1)
					)
				end
			end
			local function search(rows: any)
				for key, row in rows do
					if type(row) == "table" then
						if type(row.x) == "number" and type(row.z) == "number" then
							ask("tasks " .. tostring(row.id or key), row.x, row.z, 4)
						else
							search(row)
						end
					end
				end
			end
			search(Tasks)
			expect(near).toEqual({})
		end)
	end)
end
