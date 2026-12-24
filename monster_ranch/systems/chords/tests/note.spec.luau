-- The missing note (way 8): three heights are a chord, a chord is a family, and the family has to be fetched while the chord is kept.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Chords", "Note")

	local function world()
		local w = require("./World")(t)
		w.p = w.Join(150, 150, 0)
		for _, line in { "budling", "staticat", "inklet" } do
			w.Friends:Join(w.p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
		end
		for _, why in { "friend", "toon", "jelly" } do
			w.Big:Grant(w.p, why)
		end
		w.Cap(w.p, "missingNote")
		w.Live(6)
		w.id, w.row = next(w.h.kernel.State:GlobalRoot("Chords").notes)
		-- One of hers on this cushion.
		function w.Seat(n, index, size)
			local x, z = Rules.cushion(w.row, n)
			w.Go(w.p, x, z)
			w.h:Advance(1.2)
			local id = w.Friends:Team(w.p)[index]
			w.h:Call(w.p, "Friends.Set", { id = id })
			w.h:Advance(1.2)
			assert(w.Big:SetSize(w.p, w.Friends:Key(w.p, id), size))
			return w.Friends:Key(w.p, id)
		end
		function w.Sit(n, size)
			local x, z = Rules.cushion(w.row, n)
			w.Go(w.p, x, z, size)
		end
		return w
	end

	describe("A chord", function()
		it("is the name of one family, and no two have the same", function()
			local seen = {}
			for _, line in Rules.LINES do
				local chord = Rules.CHORDS[line]
				local name = table.concat(chord, ",")
				expect(seen[name]).toBeNil()
				seen[name] = true
				expect(Rules.called(chord)).toBe(line)
				expect(Rules.near(chord, line)).toBe(3)
			end
			expect(Rules.called({ 0, 0, 0 })).toBeNil()
			expect(Rules.called({ 1, false, 1 })).toBeNil()
			expect(Rules.pick(2)).toEqual({ "batterfly" })
			expect(#Rules.pick(8)).toBe(3)
		end)
	end)

	describe("The missing note", function()
		it("is called by three heights, fetched, and sits down on the fourth cushion", function()
			local w = world()
			expect(w.row.phase).toBe("waits")
			w.Seat(1, 2, 1)
			w.Seat(3, 3, 1)
			w.Sit(2, 0)
			w.Live(2)
			expect(w.row.phase).toBe("answers")
			expect(w.row.line).toBe("batterfly")
			local key = w.row.key
			expect(w.Wild:Get(key).line).toBe("batterfly")
			w.Go(w.p, w.row.tx + 10, w.row.tz, 0)
			w.Live(1)
			expect(w.row.phase).toBe("comes")
			-- back again, not faster than it runs
			local x, z = w.row.tx, w.row.tz
			for n = 1, 60 do
				if w.row.phase == "sits" then
					break
				end
				local k = math.min(1, n / 40)
				w.Go(w.p, x + (w.row.x - x) * k, z + (w.row.z - z) * k, 0)
				w.Live(0.5)
			end
			expect(w.row.phase).toBe("sits")
			w.Live(12)
			expect(#w.met).toBe(1)
			expect(w.met[1].line).toBe("batterfly")
			expect(w.Mine(w.p).batterfly).toBe("missingNote")
			expect(next(w.h.kernel.State:GlobalRoot("Chords").notes)).toBeNil()
		end)

		it("a wrong chord is a try, the same one is not another, and a broken one is silent", function()
			local w = world()
			w.Sit(1, 1)
			w.Live(2)
			expect({ w.row.phase, w.row.tries }).toEqual({ "waits", 0 }) -- one alone is no chord
			w.Seat(1, 2, 0)
			local right = w.Seat(3, 3, 0)
			w.Sit(2, 0)
			w.Live(2)
			expect({ w.row.phase, w.row.tries }).toEqual({ "sings", 1 })
			w.Live(4)
			expect(w.row.tries).toBe(1)
			w.Sit(2, 1)
			w.Live(2)
			expect(w.row.tries).toBe(2)
			w.Sit(2, 0)
			assert(w.Big:SetSize(w.p, right, 1))
			w.Live(2)
			expect(w.row.tries).toBe(3)
			assert(w.Big:SetSize(w.p, w.Friends:Key(w.p, w.Friends:Team(w.p)[2]), 1))
			w.Live(2)
			expect(w.row.phase).toBe("answers")
			local key = w.row.key
			assert(w.Big:SetSize(w.p, right, 0))
			w.Live(Rules.KEEPS - 2)
			expect(w.row.phase).toBe("answers")
			w.Live(3)
			expect(w.row.key).toBe(false)
			expect(w.Wild:Get(key)).toBeNil()
			expect(#w.met).toBe(0)
		end)
	end)
end
