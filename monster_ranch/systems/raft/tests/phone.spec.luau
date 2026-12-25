-- The real client on a small phone: sits down on him, fishes, tickles him, plays an islet, goes away, and nothing of him is left.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Body, Config, Isles =
		t.Shared("Raft", "Body"), t.Shared("Raft", "Config"), t.Shared("Raft", "Isles")
	local CF = t.Roblox.CFrame.new
	local FRAME = 1 / 20

	local function game()
		t.Content("Opening").ById.raft.built = true -- the real row may still say no
		local h = t.TestKernel.new({
			systems = { "big", "bag", "land", "friends", "jelly", "mount", "raft" },
		})
		local p = h:Join()
		local c = t.ClientHarness.new(h, p, {
			clients = { "bag", "big", "land", "friends", "mount", "hud", "folk", "jelly", "raft" },
			viewport = t.Roblox.Vector2.new(568, 320),
		})
		c:Advance(1, FRAME)
		local g =
			{ h = h, p = p, c = c, Raft = h:System("Raft"), Mount = h:System("Mount"), Bag = h:System("Bag") }
		g.mine, g.raft = c.kernel:Get("Mount"), c.kernel:Get("Raft")
		function g.on(x, z)
			local at = g.Raft:Where(c.kernel:Now()) * CF(x, (Body.top(x, z) or 0) + 1, z)
			g.Mount:Put(p, at.X, at.Y, at.Z, "spec", 0)
			c:Advance(1.5, FRAME)
		end
		return g
	end

	describe("raft on a phone", function()
		it("sit down, fish, tickle, and away", function()
			local g = game()
			g.on(26, 4)
			expect(g.mine:Deck()).toBe("raft")
			local near = g.raft:Near()
			expect(near ~= nil).toBe(true)
			g.c:Advance(3, FRAME)
			expect(near.mood).toBe("smiles") -- somebody has sat down

			-- the tail is in by itself; when it pulls she hops
			local before = g.Bag:Count(g.p, "star", "all")
			local path = "global.Raft.lines.u" .. g.p.UserId
			expect(g.c:Store(path) ~= nil).toBe(true)
			local got = false
			for _ = 1, 400 do
				local line = g.c:Store(path)
				local now = g.c.kernel:Now()
				if line and now > line.bites + 0.3 and now < line.bites + Config.PULLS then
					g.mine:Fling(40)
				end
				g.c:Advance(FRAME, FRAME)
				if #(g.c:Store("global.Raft.shelf") or {}) > 0 then
					got = true
					break
				end
			end
			expect(got).toBe(true)
			g.c:Advance(2, FRAME)
			expect(g.Bag:Count(g.p, "star", "all") - before).toBe(Config.STARS.catch)

			-- hop about on his belly
			g.on(6, 4)
			local laughs = false
			for _ = 1, 12 do
				g.mine:Fling(26)
				for _ = 1, 12 do
					g.c:Advance(FRAME, FRAME)
					laughs = laughs or near.mood == "laughs"
				end
				if laughs then
					break
				end
			end
			expect(laughs).toBe(true)

			g.Mount:Put(g.p, Config.X + 1400, 60, Config.Z, "spec", 0)
			g.c:Advance(Config.KEEPS + 5, 0.25)
			expect(g.raft:Near()).toBe(nil)
			expect(g.c:Problems()).toEqual({})
		end)

		it("today's islets, each by standing, hopping or walking there", function()
			local g = game()
			for n = 1, 5 do
				local at = Isles.place(n)
				local row = Isles.today(g.c:Store("global.Raft.isles.day"))[n]
				local function stand(x, z)
					local spot = at * CF(x, 4.5, z)
					g.Mount:Put(g.p, spot.X, spot.Y, spot.Z, "spec", 0)
					g.c:Advance(0.8, FRAME)
				end
				local done = false
				for k = 1, 14 do
					if row.does == "step" then
						local a = math.rad(((k - 1) % 8 + 1 - 4.5) * 15)
						stand(math.sin(a) * 8.4, -7 + math.cos(a) * 8.4)
					elseif row.does == "through" then
						stand(0, if k % 2 == 0 then 2 else -2)
					else
						if k == 1 then
							stand(0, 3)
						end
						if row.does == "hop" then
							g.mine:Fling(26)
						end
						g.c:Advance(1.4, FRAME)
					end
					if g.c:Store("global.Raft.isles.list")[n].at then
						done = true
						break
					end
				end
				if not done then
					error(row.id .. " cannot be done")
				end
			end
			expect(g.c:Problems()).toEqual({})
		end)
	end)
end
