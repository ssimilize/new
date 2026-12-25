-- Off the monster and on again, played through client and server: she walks, it comes along, nothing is lost.
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local it, expect = t.it, t.expect
	local Config, Rules = t.Shared("Mount", "Config"), t.Content("Big")
	local V3 = t.Roblox.Vector3

	local function game(pool: number, size: number): any
		local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
		local Big = h:System("Big")
		function Big:Pool()
			return pool
		end
		local p = h:Join()
		local c = t.ClientHarness.new(h, p)
		c:Advance(1)
		local g = {
			h = h,
			p = p,
			c = c,
			Mount = h:System("Mount"),
			mine = c.kernel:Get("Mount"),
			human = c.character:FindFirstChildOfClass("Humanoid"),
		}
		function g.tap(wanted: number)
			c.world:Run(function()
				c.kernel:Get("Big"):Tap(wanted)
			end)
			c:Advance(0.1)
			c:Advance(1, 1 / 30)
		end
		function g.foot(on: boolean): boolean
			local ok
			c.world:Run(function()
				ok = g.mine:Foot(on)
			end)
			return ok
		end
		function g.go(x: number, z: number, seconds: number)
			RobloxMock.rawSet(g.human, "MoveDirection", V3.new(x, 0, z))
			c:Advance(seconds, 1 / 30)
			RobloxMock.rawSet(g.human, "MoveDirection", V3.zero)
		end
		if size > 0 then
			g.tap(size)
		end
		return g
	end
	local function why(g: any): string
		return g.h:Client(g.p).session.Mount.put.why
	end
	local function flat(v: any): number
		return math.sqrt(v.X * v.X + v.Z * v.Z)
	end

	it(
		"off a horse: she runs at eighteen, the horse keeps its size and comes along, and she is on it again",
		function()
			local g = game(12, 1)
			local mine, c, Mount, p = g.mine, g.c, g.Mount, g.p
			expect(g.foot(true)).toBe(true)
			expect(mine:Afoot()).toBe(true) -- in the same frame
			c:Advance(0.1)
			c:Advance(1.2, 1 / 30)
			expect(Mount:Afoot(p)).toBe(true)
			expect(mine:Size()).toBe(1)
			expect(mine:Body() ~= nil).toBe(true)
			expect(mine:Seen(p.UserId).tall).toBe(Config.FOOT.studs)
			local from = mine:Place().Position
			g.go(1, 0, 1.5)
			c:Advance(0.3, 1 / 30) -- a stop: who runs on and on is picked up (below)
			g.go(1, 0, 1.5)
			local way = mine:Place().Position.X - from.X
			if way < 40 or way > 58 then
				error("she ran " .. way .. " studs in three seconds, on foot: " .. tostring(mine:Afoot()))
			end
			c:Advance(2, 1 / 30)
			local apart = flat(mine:Body().place.Position - mine:Place().Position)
			if apart < 2 or apart > 16 or not mine:Afoot() then
				error(
					string.format(
						"it stands %.1f studs from her, on foot: %s, she %s, it %s",
						apart,
						tostring(mine:Afoot()),
						tostring(mine:Place().Position),
						tostring(mine:Body().place.Position)
					)
				)
			end
			-- the server knows where she is, and counts her as a small one
			local at = Mount:Where(p)
			expect(math.abs(at.x - mine:Place().Position.X) < 1.5).toBe(true)
			expect(Mount:Near(p, at.x + 10, at.z, 7)).toBe(false)
			expect(Mount:Near(p, at.x + 10, at.z, 7.5)).toBe(true)
			-- up again
			expect(g.foot(false)).toBe(true)
			c:Advance(0.1)
			c:Advance(1, 1 / 30)
			expect(mine:Afoot()).toBe(false)
			expect(Mount:Afoot(p)).toBe(false)
			expect(flat(mine:Body().place.Position - mine:Place().Position) < 0.5).toBe(true)
			expect(mine:Size()).toBe(1)
			expect(why(g)).toBe("start") -- and the server had nothing to put right
			expect(c:Problems()).toEqual({})
		end
	)

	it("off a hill she sails away over the land, calls it, and it picks her up", function()
		local g = game(12, 3)
		local mine, c = g.mine, g.c
		local from = mine:Place().Position
		g.foot(true)
		expect(mine:Place().Position.Y > from.Y + 50).toBe(true) -- from its head
		g.go(0, 1, 7)
		c:Advance(1.5, 1 / 30)
		local to = mine:Place().Position
		expect(flat(to - from) > 110).toBe(true)
		expect(why(g)).toBe("start")
		expect(g.foot(false)).toBe(true)
		c:Advance(0.1)
		c:Advance(7, 1 / 30)
		expect(mine:Afoot()).toBe(false)
		expect(g.Mount:Afoot(g.p)).toBe(false)
		expect(mine:Size()).toBe(3)
		expect(c:Problems()).toEqual({})
	end)

	it("a tap on the ladder puts her on again, in the size she wished", function()
		local g = game(12, 2)
		g.foot(true)
		g.c:Advance(0.1)
		g.c:Advance(2.5, 1 / 30)
		g.tap(1)
		g.c:Advance(1.5, 1 / 30)
		expect(g.mine:Afoot()).toBe(false)
		expect(g.mine:Size()).toBe(1)
		expect(math.abs(g.mine:Body().height / Rules.SIZES[2].studs - 1) < 0.05).toBe(true)
		expect(g.c:Problems()).toEqual({})
	end)

	it("not while somebody has her; and what the server refuses goes back", function()
		local g = game(12, 1)
		g.Mount:Take(g.p, "spec")
		g.c:Advance(0.5)
		expect(g.foot(true)).toBe(false)
		g.Mount:Give(g.p, "spec")
		g.c:Advance(0.5)
		-- the server says no in the moment she asks
		g.Mount.Foot, g.kept = function()
			return false
		end, g.Mount.Foot
		g.foot(true) -- off, and on again before the next frame: here the server answers at once
		g.c:Advance(0.5)
		g.c:Advance(0.5, 1 / 30)
		expect(g.mine:Afoot()).toBe(false)
		expect(flat(g.mine:Body().place.Position - g.mine:Place().Position) < 0.5).toBe(true)
		g.Mount.Foot = g.kept
		expect(g.c:Problems()).toEqual({})
	end)

	it("whoever runs on and on is picked up at a gallop; hopping off right after it is a no", function()
		local g = game(12, 1)
		g.h:System("Mount"):Put(g.p, -440, 20, 260, "lab", 0) -- far from houses and ranches
		g.c:Advance(0.1)
		g.c:Advance(1, 1 / 30)
		g.foot(true)
		g.c:Advance(0.1)
		g.go(1, 0, 1.5)
		g.c:Advance(3.5, 1 / 30)
		expect(g.mine:Afoot()).toBe(true) -- a few steps are a walk
		RobloxMock.rawSet(g.human, "MoveDirection", V3.new(0, 0, 1))
		g.c:Advance(1.5, 1 / 30)
		expect(g.mine:Afoot()).toBe(true)
		local slowest = math.huge
		for _ = 1, 25 do
			g.c:Advance(0.1, 1 / 30)
			slowest = math.min(slowest, g.mine:Seen(g.p.UserId).speed)
		end
		expect(g.mine:Afoot()).toBe(false)
		expect(slowest > 12).toBe(true) -- she never stops for it
		-- no
		expect(g.foot(true)).toBe(true)
		g.c:Advance(0.1)
		g.c:Advance(9, 1 / 30)
		expect(g.mine:Afoot()).toBe(true)
		RobloxMock.rawSet(g.human, "MoveDirection", V3.zero)
		expect(g.c:Problems()).toEqual({})
	end)

	it("a dream, a friend's back: there she is on it", function()
		local g = game(12, 1)
		g.foot(true)
		g.c:Advance(0.1)
		g.c:Advance(1.5, 1 / 30)
		expect(g.Mount:Take(g.p, "dream")).toBe(true)
		g.c:Advance(0.1)
		g.c:Advance(1, 1 / 30)
		expect(g.Mount:Afoot(g.p)).toBe(false)
		expect(g.mine:Afoot()).toBe(false)
		expect(g.c:Problems()).toEqual({})
	end)

	it("down from a friend's back she stands beside his monster, never in it, however it ends", function()
		-- strict reader, 25 December 2026: "Put" came at once, that nobody carries her with the next flush; meanwhile the seat took her back
		local g = game(12, 0)
		local h, Mount, Big = g.h, g.Mount, g.h:System("Big")
		local friend = h:Join()
		local lead = Mount:Lead(friend)
		for _, large in { 2, 3 } do
			for how, ends in
				{
					function()
						RobloxMock.rawSet(g.human, "Jump", true) -- the answer to her jump brings her place, and nothing of the riders
					end,
					function()
						Big:SetSize(friend, lead, 1)
					end,
					function()
						Mount:Foot(friend, true)
					end,
				} :: { any }
			do
				Mount:Foot(friend, false)
				Mount:Put(friend, -440, 20, 260, "lab", 0)
				Mount:Put(g.p, -432, 20, 262, "lab", 0)
				assert(Big:SetSize(friend, lead, large))
				h:Advance(1)
				g.c:Advance(0.1)
				local answer = h:Invoke(g.p, "Mount.Climb", { user = friend.UserId })
				if answer.data and answer.data.asked then
					h:Invoke(friend, "Mount.Lift", { user = g.p.UserId })
				end
				g.c:Advance(0.1)
				g.c:Advance(0.5, 1 / 30)
				expect(Mount:Behind(g.p)).toBe(friend)
				local frame, places = 0, {}
				g.c._between = function() -- in the middle between two flushes, which come at the end of a call: "Put" is there in the next frame
					frame += 1
					if frame == 2 then
						ends()
					elseif frame > 3 then
						table.insert(places, g.mine:Place().Position)
					end
				end
				g.c:Advance(0.1, 1 / 60)
				local put = Mount:Where(g.p) -- beside him, says the server
				RobloxMock.rawSet(g.human, "Jump", false)
				expect(Mount:Behind(g.p)).toBe(nil)
				g.c:Advance(0.2, 1 / 60)
				g.c._between = nil
				local his, off = Mount:Where(friend), 0
				for _, at in places do -- not in one single frame anywhere else
					off = math.max(off, math.sqrt((at.X - put.x) ^ 2 + (at.Z - put.z) ^ 2))
				end
				local far = math.sqrt((put.x - his.x) ^ 2 + (put.z - his.z) ^ 2)
				if off > 1 or far < Rules.SIZES[Big:Size(lead) + 1].studs * 0.35 + 2 then
					error(
						string.format(
							"size %d, way %d: put %.1f studs from his middle, she is %.1f from there",
							large,
							how,
							far,
							off
						)
					)
				end
			end
		end
		expect(g.c:Problems()).toEqual({})
	end)

	it("on her hill again it is there in every frame, and the eye does not take it for a stranger", function()
		local g = game(20, 3)
		local inside = g.c.kernel.Core.Critters.World.inside
		for _, wait in { 0.8, 1.1, 1.45, 2 } do
			g.foot(true)
			g.c:Advance(0.1)
			g.c:Advance(wait, 1 / 60)
			g.foot(false)
			local rides = 0
			for _ = 1, 150 do
				g.c:Advance(1 / 30)
				rides += if g.mine:Afoot() then 0 else 1
				local fades = inside.faded[g.mine:Body()]
				-- on foot she looks through it; that may last a quarter of a second longer
				if rides > 9 and fades and fades.amount > 0.05 then
					error(string.format("%.1f s on foot: gone in frame %d on its back", wait, rides))
				end
			end
			expect(rides > 40).toBe(true)
		end
		expect(g.c:Problems()).toEqual({})
	end)
end
