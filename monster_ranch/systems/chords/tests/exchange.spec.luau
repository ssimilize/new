-- The exchange student (way 20): one of hers for a day, one of theirs along, three things it has never done.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules = t.Shared("Chords", "Exchange")

	local function world()
		local w = require("./World")(t)
		w.p = w.Join(150, 150, 0)
		for _, line in { "budling", "staticat" } do
			w.Friends:Join(w.p, { line = line, stuff = "ink", way = "giveBack", start = 1 })
		end
		for _, why in { "friend", "toon", "jelly" } do
			w.Big:Grant(w.p, why)
		end
		w.Cap(w.p, "exchange")
		w.Live(6)
		w.id, w.row = next(w.h.kernel.State:GlobalRoot("Chords").camps)
		w.save = w.h:Section(w.p, "Chords")
		function w.Lend(size)
			w.Go(w.p, w.row.x + 8, w.row.z + 8)
			w.h:Advance(1.2)
			local id = w.Friends:Team(w.p)[2]
			w.h:Call(w.p, "Friends.Set", { id = id })
			w.h:Advance(1.2)
			assert(w.Big:SetSize(w.p, w.Friends:Key(w.p, id), size))
			return id
		end
		function w.Tell(topic, payload)
			w.h.kernel.Bus:Publish(topic, w.p, payload or {})
			w.Live(0.5)
		end
		return w
	end

	describe("The exchange student", function()
		it("sits by a fire with four others and wants one of yours in one size", function()
			local w = world()
			expect(#w.row.keys).toBe(5)
			for _, key in w.row.keys do
				expect(w.Wild:Get(key) ~= nil).toBe(true)
			end
			for most = 0, 3 do
				for day = 1, 6 do
					expect(Rules.sign(most, day) <= most).toBe(true)
				end
			end
			w.Lend((w.row.size + 1) % 3)
			w.Live(Rules.STEADY + 2)
			expect(w.save.guest).toBe(false) -- the wrong size is no bridge
		end)

		it("comes along for one of hers, sees three new things and stays; hers is never lost", function()
			local w = world()
			local before = #w.Friends:List(w.p)
			local id = w.Lend(w.row.size)
			w.Live(Rules.STEADY + 1.5)
			local guest = w.save.guest
			expect({ guest.id, guest.line, guest.back }).toEqual({ id, w.row.line, false })
			expect(table.find(w.Friends:Team(w.p), id)).toBeNil()
			expect(#w.Friends:List(w.p)).toBe(before)
			expect(w.Friends:Get(w.p, id) ~= nil).toBe(true)
			local walk = w.h.kernel.State:GlobalRoot("Chords").guests["u" .. w.p.UserId]
			expect(w.Wild:Get(walk.key).line).toBe(guest.line)
			w.Tell("Tasks.Done", { kind = "race" })
			w.Tell("Tasks.Done", { kind = "race" }) -- it has seen that already
			expect(walk.did).toBe(1)
			-- One whistle, and hers is back; the guest stays all the same.
			local team = w.Friends:Team(w.p)
			table.insert(team, id)
			expect(w.Friends:Order(w.p, team)).toBe(true)
			w.Live(1)
			expect(w.save.guest.back).toBe(true)
			expect(w.Friends:Get(w.p, id).memories.night ~= nil).toBe(true)
			w.Tell("Tasks.Done", { kind = "pond" })
			w.Go(w.p, w.row.x + 20, w.row.z + 20, 3) -- a giant, right beside it
			w.Live(1)
			expect(walk.did).toBe(3)
			w.Live(Rules.UNPACKS + 1.5)
			expect(#w.met).toBe(1)
			expect(w.save.guest).toBe(false)
			expect(w.Mine(w.p)[w.met[1].line]).toBe("exchange")
			expect(#w.Friends:List(w.p)).toBe(before + 1)
			expect(next(w.h.kernel.State:GlobalRoot("Chords").guests)).toBeNil()
		end)

		it(
			"whose family is no more becomes another one of its land, and one whose giving breaks stays",
			function()
				local w = world()
				local before = #w.Friends:List(w.p)
				w.Lend(w.row.size)
				w.Live(Rules.STEADY + 1.5)
				w.save.guest.line = "nobodyling" -- taken out of content/Lines since then
				w.save.guest.did = { leap = true, weather = true }
				local p = w.h:Rejoin(w.p, 30)
				w.at[w.p] = nil
				w.p, w.save = p, w.h:Section(p, "Chords")
				w.Go(p, w.row.x + 8, w.row.z + 8, 0)
				w.Live(2)
				local guest = w.save.guest
				expect(table.find(t.Content("Lands").ById.toon.homes, guest.line) ~= nil).toBe(true)
				expect(guest.did).toEqual({ leap = true, weather = true })
				local real, asked = w.Wild.Give, 0
				w.Wild.Give = function()
					asked += 1
					error("no room in the world")
				end
				w.Tell("Tasks.Done", { kind = "race" })
				w.Live(Rules.UNPACKS + 1.5)
				expect(asked).toBe(1)
				expect(w.save.guest ~= false).toBe(true)
				expect(#w.met).toBe(0)
				expect(#w.Friends:List(p)).toBe(before)
				w.Wild.Give = real
				w.Live(31)
				expect(w.save.guest).toBe(false)
				expect(#w.met).toBe(1)
				expect(#w.Friends:List(p)).toBe(before + 1)
			end
		)

		it("is there again when she comes back, with everything it has seen", function()
			local w = world()
			w.Lend(w.row.size)
			w.Live(Rules.STEADY + 1.5)
			w.Tell("Leap.Landed", { to = "plush" })
			expect(w.save.guest.did).toEqual({ leap = true })
			local p = w.h:Rejoin(w.p, 30)
			expect(next(w.h.kernel.State:GlobalRoot("Chords").guests)).toBeNil()
			w.at[w.p] = nil
			w.p = p
			w.Go(p, w.row.x + 8, w.row.z + 8, 0)
			w.Live(2)
			local walk = w.h.kernel.State:GlobalRoot("Chords").guests["u" .. p.UserId]
			expect(walk.did).toBe(1)
			w.Tell("Clouds.Made", { coat = "golden" })
			expect(walk.did).toBe(2)
		end)
	end)
end
