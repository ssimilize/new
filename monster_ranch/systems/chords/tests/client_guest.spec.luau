-- The exchange student on a small phone, from the sign to the friend.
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

	describe("On the phone, a guest", function()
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
			expect(w.c:Problems(ALLOWED)).toEqual({})
			expect(w.Until(5, function()
				return w.Things("chords/camp") == 1
			end)).toBe(true)
			set(w, 2, at.size)
			expect(w.Until(8, function()
				return next(w.Rows("guests")) ~= nil
			end)).toBe(true)
			expect(w.Until(4, function()
				return w.Rows("camps")[next(w.Rows("camps"))].lent
			end)).toBeTruthy()
			-- It comes up behind her, and only whoever is in the picture has a body: she turns round to it.
			local packed
			for _ = 1, 4 do
				local _, guest = next(w.Rows("guests"))
				local one = guest and w.h:System("Wild"):Get(guest.key)
				if one then
					w.Go(one.x + 16, one.z + 16, math.pi / 4)
				end
				packed = w.Until(6, function()
					return w.Things("chords/suitcase") == 1
				end)
				if packed then
					break
				end
			end
			expect(packed).toBe(true) -- on its back, no longer at the fire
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
