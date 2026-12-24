-- Blot's Hollow as numbers: what she runs round, and what gets up then.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Sketch = t.Shared("Hills", "Sketch")

	-- A line as her paws draw it: out from a tail, round, and back over itself.
	local function run(rx, rz, tail, share)
		local points = {}
		for i = tail, 1, -1 do
			table.insert(points, { rx + i * 1.6, 0 })
		end
		local steps = math.floor(math.pi * (rx + rz) / 1.6)
		for i = 0, math.floor(steps * (share or 1)) do
			local a = i / steps * 2 * math.pi
			table.insert(points, { math.cos(a) * rx, math.sin(a) * rz })
		end
		return points
	end

	describe("What she draws", function()
		it("gets up when the line comes round to itself: small, larger, very large, long", function()
			for _, one in { { 3.4, 3.4, "chick" }, { 7, 7, "bunny" }, { 15, 14, "whale" }, { 16, 3, "worm" } } do
				local loop = Sketch.loop(run(one[1], one[2], 0))
				if not loop or loop.kind ~= one[3] then
					error(one[3] .. " is " .. tostring(loop and loop.kind))
				end
				expect(math.abs(loop.x) < 1.5 and math.abs(loop.z) < 1.5).toBe(true)
			end
		end)

		it(
			"does not count the tail of the line, and nothing that is still open or only there and back",
			function()
				local loop = Sketch.loop(run(7, 7, 14))
				expect(loop.kind).toBe("bunny")
				expect(math.abs(loop.x) < 1.5).toBe(true)
				expect(Sketch.loop(run(7, 7, 6, 0.8))).toBe(nil)
				local back = {}
				for i = 0, 40 do
					table.insert(back, { if i < 20 then i * 1.6 else (40 - i) * 1.6, i % 2 * 0.2 })
				end
				expect(Sketch.loop(back)).toBe(nil)
				expect(Sketch.loop({})).toBe(nil)
			end
		)

		it("has everything inside the walls, out of the ink and out of each other", function()
			local list = {
				{ "ink", Sketch.PUDDLE.x, Sketch.PUDDLE.z, Sketch.PUDDLE.r },
				{ "easel", Sketch.EASEL.x, Sketch.EASEL.z, 9 },
			}
			for i, p in Sketch.Throws do
				table.insert(list, { "ball " .. i, p.x, p.z, p.r })
			end
			for i, p in Sketch.Shy do
				table.insert(list, { "shy one " .. i, p.x, p.z, 2 })
			end
			for i, a in list do
				if math.sqrt(a[2] ^ 2 + a[3] ^ 2) + a[4] * 0.9 > Sketch.WALL then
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
	end)
end
