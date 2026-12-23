-- Tiles: every picture repeats without a seam, is the same every time and as bright near as it is far away.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Tiles = t.Package("Craft.Tiles")
	local N = Tiles.SIZE

	local painted = {}
	local function paint(name: string): any
		painted[name] = painted[name] or Tiles.paint(name)
		return painted[name]
	end

	local function light(value: number): number
		return (value / 255) ^ 2.2
	end

	describe("Tiles", function()
		it("have one for every craft that needs it", function()
			for _, name in { "clay", "plush", "foil", "painted", "fluff", "jelly", "moon" } do
				expect(Tiles.Of[name] ~= nil).toBe(true)
				expect(table.find(Tiles.List, name) ~= nil).toBe(true)
			end
		end)

		it("have the sizes they say", function()
			for _, name in Tiles.List do
				local made = paint(name)
				expect(made.size).toBe(N)
				for _, map in { "over", "base", "normal" } do
					expect(buffer.len(made[map])).toBe(N * N * 4)
				end
				expect(buffer.len(made.rough)).toBe(Tiles.SHINE ^ 2 * 4)
				expect(made.metal ~= nil).toBe(Tiles.Of[name].metal ~= nil)
			end
		end)

		it("repeat without a seam", function()
			-- Across the edge the picture changes no more than between two rows or columns anywhere inside.
			for _, name in Tiles.List do
				local base = paint(name).base
				local function step(across: boolean, at: number): number
					local sum = 0
					for n = 0, N - 1 do
						local a = if across then n * N + at else at * N + n
						local b = if across then n * N + (at + 1) % N else (at + 1) % N * N + n
						sum += math.abs(buffer.readu8(base, a * 4 + 1) - buffer.readu8(base, b * 4 + 1))
					end
					return sum
				end
				for _, across in { true, false } do
					local most = 0
					for at = 3, N - 4, 5 do
						most = math.max(most, step(across, at))
					end
					local edge = step(across, N - 1)
					if edge > most * 1.25 + N * 0.5 then
						error(string.format("%s has a seam: %d, inside at most %d", name, edge, most))
					end
				end
			end
		end)

		it("are as bright near as far away", function()
			-- Near: `over` on the bare paint. Far: `base` times the paint, dimmed by the material of the craft.
			for _, name in Tiles.List do
				local made = paint(name)
				local paintLight = light(150)
				local near, far = 0, 0
				for i = 0, N * N - 1, 7 do
					local a = buffer.readu8(made.over, i * 4 + 3) / 255
					near += paintLight * (1 - a) + light(buffer.readu8(made.over, i * 4 + 1)) * a
					far += paintLight * light(buffer.readu8(made.base, i * 4 + 1)) * (Tiles.Of[name].bright or 1)
				end
				local share = near / far
				if share < 0.9 or share > 1.1 then
					error(string.format("%s: near is %.2f of far", name, share))
				end
			end
		end)

		it("have a still spot, where eyes and threads lie", function()
			local spot = t.Package("Shape").STILL * N
			for _, name in Tiles.List do
				local made = paint(name)
				for dy = -2, 2 do
					for dx = -2, 2 do
						local i = (math.floor(spot + dy) * N + math.floor(spot + dx)) * 4
						-- Only the even veil that makes near as bright as far; the far picture leaves the paint alone.
						if buffer.readu8(made.over, i + 3) > 80 or buffer.readu8(made.base, i + 1) < 249 then
							error(
								string.format(
									"%s is painted at %d %d: %d over, %d under",
									name,
									dx,
									dy,
									buffer.readu8(made.over, i + 3),
									buffer.readu8(made.base, i + 1)
								)
							)
						end
					end
				end
			end
		end)

		it("are the same every time, and let others work in between", function()
			local rests = 0
			local again = Tiles.paint("clay", function()
				rests += 1
			end)
			expect(rests > 20).toBe(true)
			local first = paint("clay")
			for i = 0, N * N * 4 - 4, 1020 do
				if buffer.readu32(first.over, i) ~= buffer.readu32(again.over, i) then
					error("clay differs at byte " .. i)
				end
			end
		end)

		it("grow with the thing, but slower than it does", function()
			expect(Tiles.studs(40) > Tiles.studs(4)).toBe(true)
			expect(Tiles.studs(40) < Tiles.studs(4) * 10).toBe(true)
			local Craft, Shape = t.Package("Craft"), t.Package("Shape")
			local function span(options): number
				return Tiles.span(Craft.clay(Shape.ball(4, 5), options)[1])
			end
			expect(math.abs(span({ grain = 2 }) - span({}) * 2) < 1e-6).toBe(true)
		end)
	end)
end
