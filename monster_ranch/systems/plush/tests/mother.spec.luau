-- The way of the mother and the five wishes of her little one.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Mother = t.Shared("Plush", "Config"), t.Shared("Plush", "Mother")
	local M = Config.MOTHER

	describe("Plush, mother", function()
		it("walks without a jump from the hats to the bear and leaps onto his head", function()
			local x, z, up = Mother.way(0)
			expect({ x, z, up }).toEqual({ M.road[1][1], M.road[1][2], 0 })
			local step, most = 1 / 30, 0
			for i = 1, math.floor(M.walk / step) do
				local nx, nz = Mother.way(i * step)
				most = math.max(most, math.sqrt((nx - x) ^ 2 + (nz - z) ^ 2) / step)
				x, z = nx, nz
			end
			expect(most < 60).toBe(true) -- studs a second: she toddles fast, but she toddles
			local ex, ez, eup, share = Mother.way(Mother.long() + 5)
			expect(math.abs(ex - M.nest.x) + math.abs(ez - M.nest.z) + math.abs(eup - M.nest.up) < 0.01).toBe(
				true
			)
			expect(share).toBe(1)
			local _, _, middle = Mother.way(M.walk + M.leap / 2)
			expect(middle > M.nest.up / 2 + M.high * 0.9).toBe(true)
		end)

		it("has its nest on the cloth of the bear's head, and the hug ends there too", function()
			local Things, Ground = t.Shared("Land", "Things"), t.Shared("Land", "Ground")
			local Solids, Pals = t.Shared("Mount", "Solids"), t.Shared("Plush", "Pals")
			local solids = Solids.new()
			for _, row in Things.of("plush") do
				if row.recipe == "plush/bear" then
					local shape, scale, place = Solids.Shape(row.recipe), row.scale or 1, Things.place(row, 1)
					local _, yaw = place:ToOrientation()
					solids:Set(
						"bear",
						row.recipe,
						place.X,
						place.Y + shape.foot * scale,
						place.Z,
						yaw,
						scale,
						row
					)
				end
			end
			-- How far this height is over his cloth there.
			local function over(x, z, y)
				local wx, wz = Config.at(x, z)
				return y - (solids:Floor(wx, wz, 1e4, 4) or -1000)
			end
			local foot = Ground.Height(Config.at(M.nest.x, M.nest.z))
			for i = 1, 10 do
				local turn = i / 5 * math.pi
				local x, z = M.nest.x + math.sin(turn) * M.nest.r, M.nest.z + math.cos(turn) * M.nest.r
				expect(math.abs(over(x, z, foot + M.nest.up - 1.5)) < 4).toBe(true)
			end
			for n = -5, 5, 5 do -- the three guests, set down there by the server
				expect(math.abs(over(M.nest.x + n, M.nest.z + 4, foot + M.nest.up)) < 2).toBe(true)
			end
			local H = Config.HUG
			local base = Ground.Height(Config.at(H.to.x, H.to.z))
			for i = 0, 20 do
				local x, up, z = Pals.hug(H.lifts + (1 - H.lifts) * i / 20)
				expect(over(x, z, base + up) > 1).toBe(true)
			end
			expect(over(H.to.x, H.to.z, base + H.up) < 6).toBe(true)
		end)

		it("looks for somebody only in the morning", function()
			expect({ Mother.open(6.9), Mother.open(7), Mother.open(8.9), Mother.open(9) }).toEqual({
				false,
				true,
				true,
				false,
			})
		end)

		it("grants a wish only by what it is, and is puzzled by the rest", function()
			local state = Mother.new(0)
			local function step(size, moves, fed)
				return Mother.step(state, 0.5, { size = size, moves = moves, fed = fed })
			end
			expect(step(0, false)).toBe(nil)
			expect(step(1, false)).toBe("puzzled")
			expect(step(1, false)).toBe(nil) -- once is enough
			expect(step(0, false, true)).toBe("glad")
			expect(Mother.wish(state)).toBe("wash")
			expect(step(0, true)).toBe(nil)
			for _ = 1, 3 do
				expect(step(0, false)).toBe(nil)
			end
			expect(step(0, false)).toBe("glad")
			expect(step(2, false)).toBe("glad")
			expect(step(0, false)).toBe("glad")
			local last
			for _ = 1, 6 do
				last = step(0, false)
			end
			expect(last).toBe("done")
			expect(Mother.wish(state)).toBe(nil)
			expect(step(0, false)).toBe(nil)
		end)
	end)
end
