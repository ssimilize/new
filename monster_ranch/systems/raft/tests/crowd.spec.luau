-- The server with one, two and twenty on him: who steers, what bites, who is paid, who leaves in the middle, and what a cheat gets.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Body, Config, Isles =
		t.Shared("Raft", "Body"), t.Shared("Raft", "Config"), t.Shared("Raft", "Isles")

	-- content/Opening may still say no: here he is there
	local function game(many, closed)
		t.Content("Opening").ById.raft.built = not closed
		local h =
			t.TestKernel.new({ systems = { "big", "bag", "land", "friends", "jelly", "mount", "raft" } })
		local g = {
			h = h,
			ps = {},
			Mount = h:System("Mount"),
			Raft = h:System("Raft"),
			Big = h:System("Big"),
			Bag = h:System("Bag"),
		}
		for n = 1, many do
			g.ps[n] = h:Join()
			for _, why in { "friend", "toon", "jelly" } do
				g.Big:Grant(g.ps[n], why)
			end
		end
		h:Advance(1)
		function g.root()
			return h.kernel.State:GlobalRoot("Raft")
		end
		function g.now()
			return h.adapters.Clock.Unix()
		end
		function g.on(p, x, z, up)
			local at = g.Raft:Where(g.now()) * t.Roblox.CFrame.new(x, (Body.top(x, z) or 0) + (up or 0.5), z)
			g.Mount:Put(p, at.X, at.Y, at.Z, "spec", 0)
		end
		function g.size(p, size)
			g.Big:SetSize(p, g.Mount:Lead(p), size)
		end
		function g.stars(p)
			return g.Bag:Count(p, "star", "all")
		end
		-- keeps everybody where they sit while he swims on: a client does that by its frame
		function g.ride(seconds, seats, each)
			for _ = 1, math.ceil(seconds / 0.5) do
				for p, seat in seats do
					g.on(p, seat[1], seat[2])
				end
				h:Advance(0.5)
				if each then
					each()
				end
			end
		end
		return g
	end

	local function rim(a)
		local x, z = Body.rim(math.cos(a) * 30, math.sin(a) * 50)
		if math.abs(x) < 8 and z > 0 then -- between his legs
			return x, z - 6
		end
		return x * 0.9, z * 0.95
	end

	-- waits for a bite and pulls: what it was
	local function fish(g, p, seat)
		g.on(p, seat[1], seat[2])
		g.h:Call(p, "Raft.Line", { on = true })
		for _ = 1, 40 do
			g.on(p, seat[1], seat[2])
			g.h:Advance(0.25)
			local line = g.root().lines["u" .. p.UserId]
			if line and g.now() > line.bites and g.now() < line.bites + Config.PULLS then
				local answer = g.h:Call(p, "Raft.Pull")
				return answer.got
			end
		end
		return nil
	end

	describe("raft crowd", function()
		it("one alone turns him to the side where she sits, and he straightens when she has gone", function()
			local g = game(1)
			local p = g.ps[1]
			g.size(p, 2)
			g.ride(3, { [p] = { 22, 4 } })
			local legs = g.root().legs
			expect(#g.Raft:Aboard()).toBe(1)
			expect(legs[#legs].side > 0.2).toBe(true)
			g.Mount:Put(p, Config.X + 400, 60, Config.Z, "spec", 0)
			g.h:Advance(4)
			legs = g.root().legs
			expect(math.abs(legs[#legs].side) < 0.1).toBe(true)
			expect(#g.Raft:Aboard()).toBe(0)
		end)

		it("two on two sides hold each other up", function()
			local g = game(2)
			g.ride(3, { [g.ps[1]] = { 20, 4 }, [g.ps[2]] = { -20, 4 } })
			local legs = g.root().legs
			expect(#g.Raft:Aboard()).toBe(2)
			expect(math.abs(legs[#legs].side) < 0.1).toBe(true)
		end)

		it("twenty all find room, one leaves in the middle, and nothing of her stays", function()
			local g = game(20)
			local seats = {}
			for n, p in g.ps do
				local x, z = rim(n / 20 * 2 * math.pi)
				seats[p] = { x, z }
			end
			g.ride(2, seats)
			expect(#g.Raft:Aboard()).toBe(20)
			for _, p in g.ps do
				g.h:Call(p, "Raft.Line", { on = true })
			end
			local lines = 0
			for _ in g.root().lines do
				lines += 1
			end
			expect(lines).toBe(20)
			local gone = g.ps[7]
			g.h:Leave(gone)
			seats[gone] = nil
			g.ride(2, seats)
			expect(g.root().lines["u" .. gone.UserId]).toBe(nil)
			expect(#g.Raft:Aboard()).toBe(19)
		end)

		it("the size is the bait, and a house's is a whale that pulls", function()
			local g = game(1)
			local p = g.ps[1]
			local x, z = rim(0.2)
			local small = fish(g, p, { x, z })
			expect(small == "button" or small == "letter" or small == "fish").toBe(true)
			g.size(p, 1)
			g.h:Advance(1)
			local middle = fish(g, p, { x, z })
			expect(middle == "boot" or middle == "teapot").toBe(true)
			g.size(p, 2)
			g.h:Advance(1)
			expect(fish(g, p, { x, z })).toBe("whale")
			g.ride(2, { [p] = { x, z } })
			local legs = g.root().legs
			expect(legs[#legs].sail).toBe(Config.HAUL)
			expect(#g.root().shelf).toBe(2)
			g.h:Advance(Config.HAULS + 2)
			legs = g.root().legs
			expect(legs[#legs].sail).toBe(Config.SAIL[1])
		end)

		it("four hops and he laughs; everybody on him is paid", function()
			local g = game(2)
			local seats = { [g.ps[1]] = { 6, 4 }, [g.ps[2]] = { -6, 4 } }
			g.ride(1, seats)
			local was = g.stars(g.ps[2])
			for _ = 1, 4 do
				g.h:Call(g.ps[1], "Raft.Hop")
				g.ride(0.5, seats)
			end
			local event = g.h:LastEvent(g.ps[2], "Raft.Fact")
			expect(event ~= nil and event.payload.what).toBe("laugh")
			expect(g.stars(g.ps[2]) - was).toBe(Config.STARS.laugh)
		end)

		it(
			"each of today's five islets is done in some steps and pays in full once a day, then a tenth",
			function()
				local g = game(1)
				local p = g.ps[1]
				for n = 1, 5 do
					local at, row = Isles.place(n), Isles.today(g.root().isles.day)[n]
					local was = g.stars(p)
					g.Mount:Put(p, at.X, at.Y + 1, at.Z, "spec", 0)
					g.h:Advance(1)
					for k = 1, row.need do
						local answer =
							g.h:Call(p, "Raft.Isle", { n = n, key = if row.does == "step" then k else 0 })
						expect(answer.ok).toBe(true)
						g.h:Advance(1)
					end
					expect(g.root().isles.list[n].at ~= false).toBe(true)
					expect(g.stars(p) - was).toBe(Config.STARS.isle)
				end
				local was = g.stars(p)
				g.h:Advance(Config.STAYS + 2)
				expect(g.root().isles.list[5].at).toBe(false)
				local at, row = Isles.place(5), Isles.today(g.root().isles.day)[5]
				g.Mount:Put(p, at.X, at.Y + 1, at.Z, "spec", 0)
				for k = 1, row.need do
					g.h:Call(p, "Raft.Isle", { n = 5, key = if row.does == "step" then k else 0 })
					g.h:Advance(1)
				end
				expect(g.stars(p) - was).toBe(4) -- a tenth
			end
		)

		it("whoever sits on a friend's back is paid when he laughs", function()
			local g = game(2)
			local a, b = g.ps[1], g.ps[2]
			g.size(a, 2) -- only a house carries somebody
			g.on(a, 6, 4)
			g.on(b, 6, 4)
			g.h:Advance(1)
			g.h:Call(b, "Mount.Climb", { user = a.UserId })
			expect(g.Mount:Behind(b) == a).toBe(true)
			local was = g.stars(b)
			for _ = 1, 4 do
				g.on(a, 6, 4)
				g.h:Call(a, "Raft.Hop")
				g.h:Advance(0.5)
			end
			expect(g.stars(b) - was).toBe(Config.STARS.laugh)
		end)

		it("as long as content/Opening says no he is not there, and nothing answers", function()
			local g = game(1, true)
			local p = g.ps[1]
			expect(g.Raft:Where()).toBe(nil)
			expect(#g.root().legs).toBe(0)
			expect(g.root().isles.day).toBe(false)
			local at = Isles.place(1)
			g.Mount:Put(p, at.X, at.Y + 1, at.Z, "spec", 0)
			g.h:Advance(3)
			local was = g.stars(p)
			expect(g.h:Call(p, "Raft.Isle", { n = 1, key = 0 }).ok).toBe(false)
			expect(g.h:Call(p, "Raft.Pull").got).toBe(false)
			g.h:Call(p, "Raft.Line", { on = true })
			g.h:Call(p, "Raft.Hop")
			expect(g.Raft:Aboard()[1]).toBe(nil)
			expect(g.stars(p)).toBe(was)
			-- the day he comes nobody has to start the server again
			t.Content("Opening").ById.raft.built = true
			g.h:Advance(2)
			expect(g.Raft:Where() ~= nil).toBe(true)
			expect(#g.root().isles.list).toBe(5)
		end)

		it("a cheat on the shore gets nothing", function()
			local g = game(1)
			local p = g.ps[1]
			g.Mount:Put(p, Config.X + 400, 60, Config.Z, "spec", 0)
			g.h:Advance(1)
			local was = g.stars(p)
			for n = 1, 5 do
				local answer = g.h:Call(p, "Raft.Isle", { n = n, key = 0 })
				expect(answer.ok).toBe(false)
				g.h:Call(p, "Raft.Hop")
				g.h:Call(p, "Raft.Line", { on = true })
				local pulled = g.h:Call(p, "Raft.Pull")
				expect(pulled.got).toBe(false)
				g.h:Advance(1)
			end
			expect(next(g.root().lines)).toBe(nil)
			expect(g.stars(p)).toBe(was)
			-- on him, but pulling all the time
			local x, z = rim(0.2)
			g.on(p, x, z)
			g.h:Call(p, "Raft.Line", { on = true })
			for _ = 1, 20 do
				g.on(p, x, z)
				local pulled = g.h:Call(p, "Raft.Pull")
				expect(pulled == nil or pulled.got == false).toBe(true)
				g.h:Advance(0.4)
			end
		end)
	end)
end
