-- Friends on Roblox find each other: where she is, to her in one tap, and "come!" that nobody can use to annoy her.
return function(t)
	local it, expect = t.it, t.expect
	local Config = t.Shared("Hud", "Pals")

	-- Two friends (501, 502) and a stranger (503), on the real ground, each somewhere in Toon.
	local function boot()
		local h = t.TestKernel.new({ systems = { "big", "bag", "land", "friends", "mount", "home", "hud" } })
		h.adapters.friends[501], h.adapters.friends[502] = { [502] = true }, { [501] = true }
		local a, b, d = h:Join(501, "Ann"), h:Join(502, "Bo"), h:Join(503, "Cy")
		h:Advance(4)
		local Mount, Land = h:System("Mount"), h:System("Land")
		local function put(p, x, z)
			Mount:Put(p, x, Land:Height(x, z), z, "test", 0)
			h:Advance(1.2)
		end
		put(a, -200, 60)
		put(b, 120, 200)
		put(d, 60, 260)
		return h, a, b, d, put
	end
	local function pals(h, p)
		local hud = h:Client(p).session.Hud
		return hud and hud.pals or {}
	end
	local function said(h, p, kind)
		local n = 0
		for _, one in h:Events(p, "Hud.Pal") do
			n += if one.payload.kind == kind then 1 else 0
		end
		return n
	end
	local function far(h, a, b)
		local one, two = h:System("Mount"):Where(a), h:System("Mount"):Where(b)
		return math.sqrt((one.x - two.x) ^ 2 + (one.z - two.z) ^ 2)
	end

	it("tells friends where they are, and strangers nothing", function()
		local h, a, b, d, put = boot()
		expect(pals(h, a).u502.x).toBe(120)
		expect(pals(h, b).u501.x).toBe(-200)
		expect(pals(h, a).u502.why).toBe(false)
		expect(next(pals(h, d))).toBeNil()
		expect(pals(h, a).u503).toBeNil()
		put(b, 170, 200)
		expect(pals(h, a).u502.x).toBe(170)
		-- both have heard that the other one plays, and nobody else
		expect({ said(h, a, "came"), said(h, b, "came"), said(h, d, "came") }).toEqual({ 1, 1, 0 })
		h:Call(b, "Hud.Hide", { user = 501 })
		h:Advance(1.2)
		expect(pals(h, a).u502).toBeNil()
		expect(h:Reject(a, "Hud.Go", { user = 502 })).toBe("Nobody is there.")
	end)

	it("puts her beside her friend, on open ground, and says so", function()
		local h, a, b, d = boot()
		h:Call(a, "Hud.Go", { user = 502 })
		expect(far(h, a, b) < 30).toBe(true)
		expect(far(h, a, b) > 3).toBe(true)
		h:Advance(0.2)
		expect(said(h, b, "here")).toBe(1)
		h:Advance(2)
		expect(h:Reject(d, "Hud.Go", { user = 502 })).toBe("Nobody is there.") -- a stranger
		h:Advance(2)
		h:Reject(a, "Hud.Go", { user = 501 })
	end)

	it("comes in at the gate of a ranch, but not when it is shut for her", function()
		local h, a, b, d, put = boot()
		local Home = h:System("Home")
		local site = Home:Site(d) -- the friend is a guest of a stranger
		put(b, site.x, site.z)
		h:Call(a, "Hud.Go", { user = 502 })
		expect(Home:Owner(h:System("Mount"):Where(a).x, h:System("Mount"):Where(a).z)).toBe(d)
		put(a, -200, 60)
		h:Call(d, "Home.Gate", { who = "none" })
		h:Advance(1.2)
		if Home:Owner(h:System("Mount"):Where(b).x, h:System("Mount"):Where(b).z) == d then
			expect(pals(h, a).u502.why).toBe("gate")
			expect(h:Reject(a, "Hud.Go", { user = 502 })).toBe("The gate is shut just now.")
		end
	end)

	it("never goes into a film, a dream or a fight, and nobody leaves one this way", function()
		local h, a, b, _, put = boot()
		local Mount = h:System("Mount")
		for _, why in { "film", "dream" } do
			Mount:Take(b, why)
			h:Advance(1.2)
			expect(pals(h, a).u502.why).toBe(why)
			expect(h:Reject(a, "Hud.Go", { user = 502 })).toBe("Not just now.")
			Mount:Give(b, why)
		end
		Mount:Take(b, "ring")
		h:Advance(1.2)
		expect(pals(h, a).u502.why).toBe("fight")
		h:Call(a, "Hud.Go", { user = 502 }) -- she may watch, and walk in by herself
		expect(far(h, a, b) >= Config.FIGHT).toBe(true)
		Mount:Give(b, "ring")
		put(a, -200, 60)
		Mount:Take(a, "ring")
		h:Advance(1)
		expect(h:Reject(a, "Hud.Go", { user = 502 })).toBe("Not just now.")
	end)

	it("calls friends who are far away, hears yes, and stops when nobody answers", function()
		local h, a, b, d, put = boot()
		expect(h:Call(a, "Hud.Call", {}).users).toEqual({ 502 })
		h:Advance(2)
		expect(said(h, b, "come")).toBe(1)
		expect(said(h, d, "come")).toBe(0)
		expect(h:Call(a, "Hud.Call", {}).users).toEqual({}) -- not again so soon
		expect(h:Call(b, "Hud.Yes", { user = 501 }).told).toBe(true)
		h:Advance(0.2)
		expect(said(h, a, "yes")).toBe(1)
		h:Advance(3)
		expect(h:Call(b, "Hud.Yes", { user = 501 }).told).toBe(false) -- once
		for _ = 1, 12 do
			h:Advance(Config.CLOCK + 1)
			h:Call(a, "Hud.Call", {})
		end
		expect(said(h, b, "come") <= 1 + Config.CALL.unheard).toBe(true)
		h:Advance(Config.CALL.quiet)
		put(a, 120, 160) -- she sees her wave herself
		expect(h:Call(a, "Hud.Call", {}).users).toEqual({})
	end)

	it("carries a yes at once, also when she has just called somebody herself", function()
		local h, a, b = boot()
		h:Call(b, "Hud.Call", {})
		h:Call(a, "Hud.Call", {})
		expect(h:Call(b, "Hud.Yes", { user = 501 }).told).toBe(true)
		h:Advance(0.2)
		expect(said(h, a, "yes")).toBe(1)
	end)

	it("a system calls her friends for her, with the limits of the button", function()
		local h, a, b, d, put = boot()
		local Hud = h:System("Hud")
		expect(Hud:Come(a, "cord")).toBe(1)
		h:Advance(0.2)
		expect(h:LastEvent(b, "Hud.Pal").payload).toEqual({ user = 501, kind = "come", why = "cord" })
		expect(said(h, d, "come")).toBe(0) -- a stranger
		expect(Hud:Come(d, "cord")).toBe(0)
		expect(Hud:Come(a, "cord")).toBe(0) -- not again so soon, and the button knows of it
		expect(h:Call(a, "Hud.Call", {}).users).toEqual({})
		local n = 0
		for _ = 1, 8 do
			h:Advance(Config.CLOCK + 1)
			n += Hud:Come(a, "cord")
		end
		expect(n).toBe(Config.CALL.unheard - 1) -- nobody answers: then there is quiet
		h:Advance(Config.CALL.quiet)
		put(a, 120, 160) -- beside her already
		expect(Hud:Come(a, "cord")).toBe(0)
	end)
end
