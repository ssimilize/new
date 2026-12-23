-- Toys, the rules: rows that fit together, and balls that stay on the ranch.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Config = t.Shared("Toys", "Rules"), t.Shared("Toys", "Config")
	local Toys, Worlds = t.Content("Toys"), t.Content("Worlds")
	local Vector3 = t.Roblox.Vector3

	describe("Toys rules", function()
		it("every world has a ball and three hats, and a hat for its full page", function()
			for _, world in Worlds.List do
				local balls, hats = 0, 0
				for _, row in Toys.Toys do
					balls += if row.world == world.id and row.kind == "ball" then 1 else 0
				end
				for _, row in Toys.Hats do
					hats += if row.world == world.id then 1 else 0
				end
				expect(balls).toBe(1)
				expect(hats >= 3).toBe(true)
				expect(Toys.HatById[Config.PAGE[world.id]].world).toBe(world.id)
			end
			expect(Rules.has({}, Config.START)).toBe(true)
			expect(Rules.kind("rainbow")).toBe("trail")
			expect(Rules.kind("toon_sword")).toBe(nil)
		end)

		it("a ball lands where the finger was, hops lower each time and never leaves the grass", function()
			for _, toy in Toys.Toys do
				if toy.kind ~= "ball" then
					continue
				end
				for _, to in
					{
						Vector3.new(20, 0, 5),
						Vector3.new(500, 0, -500),
						Vector3.new(0, 0, 0),
						Vector3.new(-57, 0, 57),
					}
				do
					local path = Rules.path(Vector3.new(0, 4, 0), to, toy)
					local last = math.huge
					for _, hop in path.hops do
						expect(hop.high < last).toBe(true)
						last = hop.high
					end
					expect(path.seconds < 14).toBe(true)
					for step = 0, 40 do
						local at = Rules.at(path, path.seconds * step / 40)
						expect(
							math.abs(at.X) <= Config.FIELD + 0.01 and math.abs(at.Z) <= Config.FIELD + 0.01
						).toBe(true)
						expect(at.Y >= 0.9).toBe(true)
					end
					expect((Rules.at(path, 99) - path.stop).Magnitude < 0.01).toBe(true)
				end
			end
			local near = Rules.path(Vector3.new(0, 4, 0), Vector3.new(20, 0, 5), Toys.ById.toon_ball)
			expect((near.hops[1].to - Vector3.new(20, 1, 5)).Magnitude < 0.01).toBe(true)
		end)
	end)
end
