-- What people may do to each other (design/wild/PEOPLE.md): hiding goes out as a topic at once, one face is shown again, and
-- "who may ask: nobody" means that nobody calls her and nobody appears beside her.
return function(t)
	local it, expect = t.it, t.expect

	it("says at once on the bus who hides and who shows, one face at a time", function()
		local h = t.TestKernel.new({ systems = { "hud" } })
		local Hud = h:System("Hud")
		local a, b, d = h:Join(), h:Join(), h:Join()
		local heard: { any } = {}
		h.kernel.Bus:Subscribe("Hud.Hid", function(what)
			table.insert(heard, what)
		end)
		h:Call(a, "Hud.Hide", { user = b.UserId })
		expect(heard).toEqual({ { by = a.UserId, who = b.UserId, on = true } })
		h:Advance(2)
		h:Call(a, "Hud.Hide", { user = d.UserId })
		h:Advance(2)
		h:Call(a, "Hud.Show", { user = b.UserId })
		expect(heard[3]).toEqual({ by = a.UserId, who = b.UserId, on = false })
		expect(Hud:Hidden(a, b)).toBe(false)
		expect(Hud:Hidden(a, d)).toBe(true) -- the other one stays
		h:Advance(2)
		h:Reject(a, "Hud.Show", { user = b.UserId }) -- not hidden
		expect(#heard).toBe(3)

		-- Whom Roblox blocks goes out too, and only when it changes.
		h:Call(b, "Hud.Blocked", { users = { d.UserId } })
		expect(heard[4]).toEqual({ by = b.UserId, who = d.UserId, on = true })
		h:Advance(2)
		h:Call(b, "Hud.Blocked", { users = { d.UserId } })
		expect(#heard).toBe(4)
		h:Advance(2)
		h:Call(b, "Hud.Blocked", { users = {} })
		expect(heard[5]).toEqual({ by = b.UserId, who = d.UserId, on = false })
	end)

	it("says full after three hundred and forgets nobody", function()
		local h = t.TestKernel.new({ systems = { "hud" } })
		local Hud = h:System("Hud")
		local a, b = h:Join(), h:Join()
		local hides = {}
		for n = 1, 300 do
			hides["u" .. (900000 + n)] = n
		end
		-- the save of somebody who has hidden many
		h:Section(a, "Hud").hides = hides
		expect(h:Reject(a, "Hud.Hide", { user = b.UserId })).toBe("The list is full.")
		expect(Hud:Hidden(a, b)).toBe(false)
		h:Advance(2)
		h:Call(a, "Hud.Show", { user = 900001 }) -- somebody who is not here
		h:Advance(2)
		h:Call(a, "Hud.Hide", { user = b.UserId })
		expect(Hud:Hidden(a, b)).toBe(true)
	end)

	it("lets nobody call or come to her who is asked by nobody", function()
		local h = t.TestKernel.new({
			systems = {
				"big",
				"bag",
				"land",
				"friends",
				"mount",
				"home",
				"story",
				"wild",
				"ring",
				"folk",
				"hud",
			},
		})
		h.adapters.friends[501], h.adapters.friends[502] = { [502] = true }, { [501] = true }
		local a, b = h:Join(501, "Ann"), h:Join(502, "Bo")
		h:Advance(4)
		local Mount, Land = h:System("Mount"), h:System("Land")
		Mount:Put(a, -200, Land:Height(-200, 60), 60, "test", 0)
		Mount:Put(b, 120, Land:Height(120, 200), 200, "test", 0)
		for _, p in { a, b } do
			Mount:Give(p, "film") -- the opening of a new player: nobody can go to somebody in a film
			expect(Mount:Busy(p) or nil).toBeNil()
		end
		h:Advance(1.2)
		h:Call(b, "Folk.Asks", { who = "none" })
		expect(h:Call(a, "Hud.Call", {}).users).toEqual({})
		expect(#h:Events(b, "Hud.Pal")).toBe(1) -- only that Ann had begun to play
		expect(h:System("Hud"):Come(a, "cord")).toBe(0)
		h:Advance(2)
		expect(h:Reject(a, "Hud.Go", { user = 502 })).toBe("Not just now.")
		h:Advance(2)
		h:Call(b, "Folk.Asks", { who = "friends" })
		expect(h:Call(a, "Hud.Call", {}).users).toEqual({ 502 })
		h:Advance(2)
		h:Call(a, "Hud.Go", { user = 502 })
	end)

	it("has one clock of ten seconds for all the cards she sends", function()
		local h = t.TestKernel.new({ systems = { "big", "bag", "land", "friends", "mount", "home", "hud" } })
		for _, user in { 501, 502, 503 } do
			h.adapters.friends[user] = { [501] = true, [502] = true, [503] = true }
		end
		local a, b, d = h:Join(501, "Ann"), h:Join(502, "Bo"), h:Join(503, "Cy")
		h:Advance(4)
		local Mount, Land = h:System("Mount"), h:System("Land")
		for p, at in { [a] = { -200, 60 }, [b] = { 120, 200 }, [d] = { 60, -260 } } do
			Mount:Put(p, at[1], Land:Height(at[1], at[2]), at[2], "test", 0)
		end
		h:Advance(1.2)
		expect(#h:Call(b, "Hud.Call", {}).users).toBe(2) -- one call, both hear it
		h:Advance(11)
		expect(#h:Call(a, "Hud.Call", {}).users).toBe(2)
		h:Advance(2)
		expect(h:Call(a, "Hud.Yes", { user = 502 }).told).toBe(false) -- her call was just now
		h:Advance(9)
		expect(h:Call(b, "Hud.Yes", { user = 501 }).told).toBe(true)
	end)
end
