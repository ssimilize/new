-- The missing note and the exchange student on a small phone, from the sign to the friend.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local ALLOWED = { "^%[Kit%]" }

	local function has(w, way)
		local Friends = w.h:System("Friends")
		for _, id in Friends:List(w.p) do
			if Friends:Get(w.p, id).way == way then
				return true
			end
		end
		return false
	end

	local function join(w, lines)
		for _, line in lines do
			w.h:System("Friends"):Join(w.p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
		end
		w.Live(0.5)
	end

	-- Down with one of hers, and it is this large: both by the server, the screen has them in the wheel of friends.
	local function set(w, index, size)
		local Friends = w.h:System("Friends")
		local id = Friends:Team(w.p)[index]
		w.h:Call(w.p, "Friends.Set", { id = id })
		w.Live(1.2)
		assert(w.Big:SetSize(w.p, Friends:Key(w.p, id), size))
		return id
	end

	describe("On the phone, two more", function()
		it("three heights sing, somebody answers, and she leads it to the fourth cushion", function()
			local Rules = t.Shared("Chords", "Note")
			local w = require("./Play")(t, { lights = 3 })
			join(w, { "staticat", "inklet" })
			w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "missingNote", land = "toon", x = 0, z = 0 })
			local function row()
				local _, one = next(w.Rows("notes"))
				return one
			end
			expect(w.Until(12, row)).toBeTruthy()
			w.Go(Rules.cushion(row(), 1))
			set(w, 2, 1)
			w.Go(Rules.cushion(row(), 3))
			set(w, 3, 1)
			w.Go(Rules.cushion(row(), 2))
			w.Size(0)
			expect(w.Until(6, function()
				return row().phase == "answers"
			end)).toBe(true)
			expect(w.Things("chords/stage")).toBe(1)
			local at = row()
			w.Go(at.tx + 8, at.tz)
			expect(w.Until(4, function()
				return row().phase == "comes"
			end)).toBe(true)
			local n = 0
			expect(w.Until(70, function()
				n = math.min(1, n + 0.005)
				if row() and row().phase == "comes" then
					w.Mount:Put(w.p, at.tx + (at.x - at.tx) * n, 4, at.tz + (at.z - at.tz) * n, "film")
				end
				return has(w, "missingNote")
			end)).toBe(true)
			w.Live(1)
			expect(w.Things("chords/stage") + w.Things("chords/cushion4")).toBe(0)
			expect(w.c:Problems(ALLOWED)).toEqual({})
		end)

		it("one of hers stays at the fire, one with a suitcase comes along, and unpacks", function()
			local w = require("./Play")(t, { lights = 3 })
			join(w, { "staticat" })
			w.h.kernel.Bus:Publish("Caps.Rose", w.p, { id = "exchange", land = "toon", x = 0, z = 0 })
			local function row()
				local _, one = next(w.Rows("camps"))
				return one
			end
			expect(w.Until(12, row)).toBeTruthy()
			local at = row()
			w.Go(at.x + 8, at.z + 8)
			expect(w.Things("chords/camp")).toBe(1)
			set(w, 2, at.size)
			expect(w.Until(8, function()
				return next(w.Rows("guests")) ~= nil
			end)).toBe(true)
			w.Live(1)
			expect(w.Things("chords/suitcase")).toBe(1) -- it is on its back, no longer at the fire
			w.Go(at.x + 30, at.z + 30)
			w.Live(3)
			for _, kind in { "race", "pond", "herd" } do
				w.h.kernel.Bus:Publish("Tasks.Done", w.p, { kind = kind })
				w.Live(1)
			end
			expect(w.Until(8, function()
				return has(w, "exchange")
			end)).toBe(true)
			w.Live(1)
			expect(next(w.Rows("guests"))).toBeNil()
			expect(w.c:Problems(ALLOWED)).toEqual({})
		end)
	end)
end
