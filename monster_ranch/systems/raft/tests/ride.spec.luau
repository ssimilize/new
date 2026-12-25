-- The ground that moves, with the real client: whoever stands on his belly stands still there, in all four sizes, for a minute.
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Body = t.Shared("Raft", "Body")

	local function game()
		t.Content("Opening").ById.raft.built = true -- the real row may still say no
		local h =
			t.TestKernel.new({ systems = { "big", "bag", "land", "friends", "jelly", "mount", "raft" } })
		local p = h:Join()
		local c = t.ClientHarness.new(h, p)
		c:Advance(0.5)
		local Mount, Raft = h:System("Mount"), h:System("Raft")
		local mine = c.kernel:Get("Mount")
		local function aboard()
			return Raft:Where(c.kernel:Now()):PointToObjectSpace(mine:Place().Position)
		end
		return { h = h, p = p, c = c, Mount = Mount, Raft = Raft, mine = mine, aboard = aboard }
	end
	local function put(g, x, z, up)
		local at = g.Raft:Where(g.c.kernel:Now())
			* t.Roblox.CFrame.new(x, (Body.top(x, z) or 0) + (up or 3), z)
		g.Mount:Put(g.p, at.X, at.Y, at.Z, "spec", 0)
	end

	describe("raft ride", function()
		for size = 0, 3 do
			it("size " .. size .. ": a minute on his belly and not a hair's breadth off", function()
				local g = game()
				local Big = g.h:System("Big")
				for _, why in { "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film" } do
					Big:Grant(g.p, why)
				end
				if size > 0 then
					Big:SetSize(g.p, g.Mount:Lead(g.p), size)
				end
				put(g, 14, 6)
				g.c:Advance(3)
				expect(g.mine:Deck()).toBe("raft")
				local first = g.aboard()
				local worst, way, last, was = 0, 0, first, g.mine:Place().Position
				for _ = 1, 60 * 30 do
					g.c:Advance(1 / 30)
					local here, there = g.aboard(), g.mine:Place().Position
					local jump = (here - last).Magnitude
					worst = math.max(worst, jump)
					way += (there - was).Magnitude
					last, was = here, there
				end
				expect(g.mine:Deck()).toBe("raft")
				if worst > 0.05 then
					error("jumped " .. worst)
				end
				if (last - first).Magnitude >= 0.6 then
					error("drifted " .. tostring(last - first))
				end
				expect(way > 60).toBe(true) -- he has swum meanwhile
				expect(math.abs(last.Y - Body.top(last.X, last.Z)) < 6).toBe(true)
				-- the server knows as well, and has never put her back
				local here = g.Mount:Where(g.p)
				local far = (t.Roblox.Vector3.new(here.x, here.y, here.z) - g.mine:Place().Position).Magnitude
				expect(far < 3).toBe(true)
				expect(#g.Raft:Aboard()).toBe(1)
				expect(g.c:Problems()).toEqual({})
			end)
		end

		it("one gets on out of the water anywhere, walks over him, and gets off again", function()
			local g = game()
			local human = g.c.character:FindFirstChildOfClass("Humanoid")
			for n = 0, 5 do
				local a = n / 6 * 2 * math.pi
				local rx, rz = Body.rim(math.cos(a) * 30, math.sin(a) * 58)
				local out = t.Roblox.Vector3.new(rx, 0, rz).Unit
				local at = g.Raft:Where(g.c.kernel:Now())
					* t.Roblox.CFrame.new(rx + out.X * 14, -1, rz + out.Z * 14)
				g.Mount:Put(g.p, at.X, at.Y, at.Z, "spec", 0)
				g.c:Advance(0.5)
				expect(g.mine:Deck()).toBe(nil)
				local low, up, on = 0, 0, false
				for _ = 1, 90 do
					local to = g.Raft:Where(g.c.kernel:Now()):VectorToWorldSpace(-out)
					RobloxMock.rawSet(human, "MoveDirection", to)
					local was, y = g.aboard(), g.mine:Place().Position.Y
					g.c:Advance(1 / 30)
					local is = g.aboard()
					local far = math.sqrt((is.X - was.X) ^ 2 + (is.Z - was.Z) ^ 2)
					-- as steep as he is (Body: 3 up for 1 along, over a corner of the grid a little more), and never a step
					up = math.max(up, g.mine:Place().Position.Y - y - far * 3.4)
					low = math.min(low, g.mine:Place().Position.Y)
					on = on or g.mine:Deck() == "raft"
					if on and Body.out(g.aboard().X, g.aboard().Z) < -6 then
						break
					end
				end
				expect(on).toBe(true)
				expect(low > -2.5).toBe(true)
				if up > 0.3 then
					error("side " .. n .. " throws her up by " .. up)
				end
				RobloxMock.rawSet(human, "MoveDirection", t.Roblox.Vector3.zero)
				g.c:Advance(1)
				expect(g.mine:Deck()).toBe("raft")
				for _ = 1, 150 do
					RobloxMock.rawSet(
						human,
						"MoveDirection",
						g.Raft:Where(g.c.kernel:Now()):VectorToWorldSpace(out)
					)
					g.c:Advance(1 / 30)
					low = math.min(low, g.mine:Place().Position.Y)
				end
				expect(g.mine:Deck()).toBe(nil)
				if low < -3.5 then
					error("side " .. n .. " drops her to " .. low)
				end
				RobloxMock.rawSet(human, "MoveDirection", t.Roblox.Vector3.zero)
			end
			expect(g.c:Problems()).toEqual({})
		end)
	end)
end
