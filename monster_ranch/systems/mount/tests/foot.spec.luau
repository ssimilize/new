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
			g.go(1, 0, 3)
			local way = mine:Place().Position.X - from.X
			expect(way > 40 and way < 58).toBe(true)
			c:Advance(2, 1 / 30)
			local apart = flat(mine:Body().place.Position - mine:Place().Position)
			expect(apart > 2 and apart < 16).toBe(true)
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
end
