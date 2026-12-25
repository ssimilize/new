-- Who does not want to see whom: in both directions, kept in the save, and what Roblox has blocked counts too.
return function(t)
	local it, expect = t.it, t.expect

	it("hides two from each other, whoever wanted it, and shows them again", function()
		local h = t.TestKernel.new({ systems = { "hud" } })
		local Hud = h:System("Hud")
		local a, b, d = h:Join(), h:Join(), h:Join()
		expect(Hud:Hidden(a, b)).toBe(false)
		h:Call(a, "Hud.Hide", { user = b.UserId })
		expect(Hud:Hidden(a, b) and Hud:Hidden(b, a)).toBe(true)
		expect(Hud:Hidden(a, d) or Hud:Hidden(b, d) or Hud:Hidden(a, a)).toBe(false)
		h:Advance(2)
		h:Reject(a, "Hud.Hide", { user = a.UserId }) -- not herself, nor somebody who is not here
		h:Advance(2)
		h:Reject(a, "Hud.Hide", { user = 987654 })
		-- the other one's client knows it too, and not who began
		local c = t.ClientHarness.new(h, b, { clients = { "hud" } })
		c:Advance(0.5)
		expect(c.kernel:Get("Hud"):Hidden(c.localPlayer, { UserId = a.UserId })).toBe(true)
		expect(c.kernel:Get("Hud"):Hidden(c.localPlayer, { UserId = d.UserId })).toBe(false)
		expect(c.kernel.Store:Get("profile.Hud.hides")).toEqual({})
		a = h:Rejoin(a, 100)
		expect(Hud:Hidden(b, a)).toBe(true)
		h:Call(a, "Hud.Show", { user = b.UserId })
		expect(Hud:Hidden(b, a)).toBe(false)
		c:Advance(0.5)
		expect(c.kernel:Get("Hud"):Hidden(c.localPlayer, { UserId = a.UserId })).toBe(false)
	end)

	it("counts whom she has blocked in Roblox, as long as she is here", function()
		local h = t.TestKernel.new({ systems = { "hud" } })
		local Hud = h:System("Hud")
		local a, b = h:Join(), h:Join()
		h:Call(b, "Hud.Blocked", { users = { a.UserId } })
		expect(Hud:Hidden(a, b)).toBe(true)
		h:Advance(2)
		h:Reject(b, "Hud.Show", { user = a.UserId }) -- that is Roblox's business
		expect(Hud:Hidden(a, b)).toBe(true)
		h:Advance(2)
		h:Call(b, "Hud.Blocked", { users = {} })
		expect(Hud:Hidden(a, b)).toBe(false)
	end)
end
