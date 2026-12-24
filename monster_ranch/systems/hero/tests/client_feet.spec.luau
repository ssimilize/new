-- On her own feet (HERO.md 7): Mount says when she gets off and where she is, how it looks is hers (core/client/Hero/Feet, Ride:Leap).
local RobloxMock = require("../../../scripts/runtime/RobloxMock")

return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local FRAME = 1 / 30
	local WORLD = { "big", "land", "friends", "mount", "hero" }

	-- effects = what she has put on for her entrance and her flight
	local function world(effects: any?): any
		local h = t.TestKernel.new({ systems = WORLD })
		local Big = h:System("Big")
		function Big:Pool()
			return 12
		end
		local p = h:Join()
		h:Advance(1)
		local c = t.ClientHarness.new(h, p, { ground = false })
		local look = table.clone(t.Shared("Hero", "Looks").storm)
		look.pieces, look.effects = {}, effects or {}
		c.kernel._systems.HeroStudio = {
			state = "ready",
			module = {
				Look = function()
					return look
				end,
			},
		}
		local w: any = { h = h, c = c, p = p, look = look, V3 = t.Roblox.Vector3 }
		w.Mount, w.Hero, w.Big = c.kernel:Get("Mount"), c.kernel:Get("Hero"), c.kernel:Get("Big")
		for _ = 1, 80 do
			c:Advance(0.1)
			w.walker = w.Hero:Of()
			if w.walker and w.walker.Hero:Ready() then
				break
			end
		end
		expect(w.walker ~= nil).toBe(true)
		w.hero = w.walker.Hero
		local human = c.character:FindFirstChildOfClass("Humanoid")
		function w.push(x: number, z: number)
			RobloxMock.rawSet(human, "MoveDirection", w.V3.new(x, 0, z))
		end
		function w.go(seconds: number, each: (() -> ())?)
			for _ = 1, math.ceil(seconds / FRAME - 0.001) do
				c:Advance(FRAME, FRAME)
				if each then
					each()
				end
			end
		end
		function w.run(fn: () -> ())
			c.world:Run(fn)
		end
		-- Which rows she is posed with, in their order, each once.
		function w.poses(seconds: number): { string }
			local list = {}
			w.go(seconds, function()
				local name = w.hero.Doing
				if type(name) == "string" and list[#list] ~= name then
					table.insert(list, name)
				end
			end)
			return list
		end
		function w.foot(off: boolean): boolean
			local done
			w.run(function()
				done = w.Mount:Foot(off)
			end)
			return done
		end
		return w
	end

	local function has(list: { string }, what: string): boolean
		for _, name in list do
			if string.find(name, what, 1, true) then
				return true
			end
		end
		return false
	end

	describe("Hero: on her own feet", function()
		it("gets off a kitten and is whole, walks, and dives into the fur again", function()
			local w = world()
			w.go(1)
			expect(w.walker:Riding()).toBe(true)
			local small = w.hero:Tall()
			expect(w.foot(true)).toBe(true)
			local list = w.poses(1.2)
			expect(has(list, "offkitten")).toBe(true)
			expect(w.walker:Riding()).toBe(false)
			expect(w.walker:Hopping()).toBe(false)
			expect(w.hero:Tall() > small * 3).toBe(true)
			-- She stands where Mount has put her, not in the air and not in the ground.
			local own = w.Mount:Place().Position
			expect((w.hero:Feet().Position - own).Magnitude).toBeLessThan(0.1)
			w.push(1, 0)
			local walks = w.poses(1)
			expect(has(walks, "run") or has(walks, "walk")).toBe(true)
			w.push(0, 0)
			w.go(1)
			expect(w.foot(false)).toBe(true)
			local back = w.poses(3)
			expect(w.Mount:Afoot()).toBe(false)
			expect(has(back, "ondive")).toBe(true)
			expect(w.walker:Riding()).toBe(true)
			expect(math.abs(w.hero:Tall() - small)).toBeLessThan(0.1)
		end)

		it("swings a leg over a horse, and lands beside it", function()
			local w = world()
			w.go(1)
			w.run(function()
				w.Big:Tap(1)
			end)
			w.go(2.5)
			expect(w.Mount:Size()).toBe(1)
			local seat = w.hero:Feet().Position
			expect(w.foot(true)).toBe(true)
			local high, last, worst = -math.huge, w.hero:Feet().Position, 0
			local list = {}
			w.go(1.3, function()
				local at = w.hero:Feet().Position
				high = math.max(high, at.Y)
				worst = math.max(worst, (at - last).Magnitude)
				last = at
				list[#list + 1] = tostring(w.hero.Doing)
			end)
			expect(has(list, "offswing")).toBe(true)
			expect(has(list, "offdrop")).toBe(true)
			expect(high < seat.Y + 5).toBe(true)
			-- No jump in the picture: at 75 studs a second nobody falls further than this in a frame.
			expect(worst).toBeLessThan(4.5)
			expect(last.Y < seat.Y - 3).toBe(true)
			expect(w.walker:Standing()).toBe(true)
		end)
	end)

	describe("Hero: her entrance", function()
		it("comes when she joins, once a day when she gets on, and not in between", function()
			local w = world({ entrance = "entrance/comet" })
			local asked
			local plays = {}
			local worn = w.walker._worn
			local arrive = worn.Arrive
			function worn.Arrive(self)
				local came = arrive(self)
				table.insert(plays, came)
				return came
			end
			w.go(3)
			expect(#plays >= 1).toBe(true)
			asked = #plays
			w.go(5)
			expect(worn.coming).toBe(nil)
			expect(w.foot(true)).toBe(true)
			w.go(2)
			expect(w.foot(false)).toBe(true)
			w.go(3)
			expect(w.Mount:Afoot()).toBe(false)
			expect(#plays).toBe(asked) -- today she has come already: the short hop
		end)
	end)
end
