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
