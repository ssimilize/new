-- The twin egg (way 21): two of one size, three gates, and the child of the village for whoever is alone.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Chords", "Twin")

	local function world(people)
		local w = require("./World")(t)
		w.p = w.Join(150, 150, 0)
		for _, why in { "friend", "toon", "jelly" } do
			if w.Big:Pool(w.p) < 3 then
				w.Big:Grant(w.p, why)
			end
		end
		w.Cap(w.p, "twinEgg")
		if people == 2 then
			w.q = w.Join(-500, -500, 0)
			for _, why in { "friend", "toon", "jelly" } do
				if w.Big:Pool(w.q) < 3 then
					w.Big:Grant(w.q, why)
				end
			end
		end
		w.Live(6)
		w.id, w.row = next(w.h.kernel.State:GlobalRoot("Chords").twins)
		-- Beside the egg, on this side, so many studs ahead of it.
		function w.At(player, side, ahead, size)
			local x, z, dx, dz = Rules.at(w.row.path, w.row.s)
			local far = 16 * side
			w.Go(player, x + dx * ahead - dz * far, z + dz * ahead + dx * far, size)
		end
		function w.Wants()
			for _, gate in w.row.gates do
				if not gate.open and w.row.s >= gate.s - Rules.STOP - 1 then
					return gate.size
				end
			end
			return nil
		end
		return w
	end

	describe("The way of the egg", function()
		it("is measured, and left and right of it are what they are", function()
			local path = { { x = 0, z = 0 }, { x = 0, z = 40 }, { x = 30, z = 80 } }
			local all, marks = Rules.long(path)
			expect({ all, marks }).toEqual({ 90, { 0, 40, 90 } })
			local x, z, dx, dz = Rules.at(path, 65)
			expect({ x, z }).toEqual({ 15, 60 })
			local ahead, side = Rules.along(x - dz * 9, z + dx * 9, x, z, dx, dz)
			expect(math.abs(ahead) < 1e-6 and math.abs(side - 9) < 1e-6).toBe(true)
			expect(Rules.holds(0, 15, 1)).toBe(true)
			expect(Rules.holds(12, 0, 1)).toBe(false) -- in front of it nobody can lift it
			expect(Rules.holds(0, 40, 1)).toBe(false)
			for most = 0, 3 do
				for _, size in Rules.gates(most) do
					expect(size <= most).toBe(true)
				end
			end
		end)
	end)

	describe("The twin egg", function()
		it("goes to its nest between two of one size, and each of them has a twin", function()
			local w = world(2)
			expect(w.row.phase).toBe("waits")
			local size = 0
			for _ = 1, 400 do
				if w.row.phase == "nest" then
					break
				end
				size = w.Wants() or size
				w.At(w.p, -1, 4, size)
				w.At(w.q, 1, 4, size)
				w.Live(0.2)
			end
			expect(w.row.phase).toBe("nest")
			for _, gate in w.row.gates do
				expect(gate.open).toBe(true)
			end
			w.Live(Rules.HATCHES + 1)
			expect(#w.met).toBe(2)
			expect(w.met[1].line).toBe(w.met[2].line)
			expect(w.Mine(w.p)[w.met[1].line]).toBe("twinEgg")
			expect(w.Mine(w.q)[w.met[2].line]).toBe("twinEgg")
			expect(next(w.h.kernel.State:GlobalRoot("Chords").twins)).toBeNil()
		end)

		it(
			"tilts and rolls back when they are not of one size, once, and waits at a gate for the right one",
			function()
				local w = world(2)
				local stop = w.row.gates[1].s - Rules.STOP
				for _ = 1, 60 do
					w.At(w.p, -1, 6, 1)
					w.At(w.q, 1, 6, 1)
					w.Live(0.2)
				end
				expect(math.abs(w.row.s - stop) < 0.6).toBe(true) -- a horse does not go through the gate of a kitten
				expect(w.row.gates[1].open).toBe(false)
				w.At(w.p, -1, 0, 0)
				w.Live(1)
				expect(math.abs(w.row.s - stop) < 0.6).toBe(true) -- a beat is given
				w.Live(4)
				expect(math.abs(w.row.s - (stop - Rules.BACK)) < 0.6).toBe(true)
				-- one lets go: it waits
				w.Go(w.q, 0, 0, 0)
				w.Live(0.5)
				expect(w.row.phase).toBe("waits")
				expect(#w.met).toBe(0)
			end
		)

		it("for whoever is alone a child comes, and is a beat later whatever she is", function()
			local w = world(1)
			w.At(w.p, 1, 0, 1)
			w.Live(0.5)
			expect({ w.row.phase, w.row.b }).toEqual({ "waits", false })
			w.Live(Rules.COMES + 0.5)
			expect(w.row.b.child and w.row.b.side).toBe(-1)
			expect(w.row.b.size).toBe(1)
			w.At(w.p, 1, 0, 0)
			w.Live(0.4)
			expect(w.row.b.size).toBe(1)
			w.Live(0.8)
			expect(w.row.b.size).toBe(0)
			expect(w.row.phase).toBe("carried") -- no tilt: it is quick enough
			local size = 0
			for _ = 1, 500 do
				if w.row.phase == "nest" then
					break
				end
				size = w.Wants() or size
				w.At(w.p, 1, 5, size)
				w.Live(0.2)
			end
			expect(w.row.phase).toBe("nest")
			w.Live(Rules.HATCHES + 1)
			expect(#w.met).toBe(1)
			expect(w.Mine(w.p)[w.met[1].line]).toBe("twinEgg")
		end)
	end)
end
