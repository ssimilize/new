-- The real client on a small phone: he comes, she stops him with her size, gets in, does what the pictures ask, and it pops.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Stage, Drive = require("./Stage"), require("./Drive")
	local FRAME = 1 / 15

	local function phone(lights: number)
		local h = t.TestKernel.new({ systems = Stage.SERVER })
		local p = h:Join()
		Stage.ready(h, p)
		local c = t.ClientHarness.new(
			h,
			p,
			{ clients = Stage.CLIENT, ground = false, viewport = t.Roblox.Vector2.new(568, 320) }
		)
		-- Its shapes come plain here: to bake them all takes longer than the ride, and the pictures (preview/) show the real ones.
		function c.kernel.Core.World.Kit.Expect()
			return true
		end
		c:Advance(1, FRAME)
		local d = Drive.new(h, c, p, function(seconds)
			c:Advance(seconds, FRAME)
		end, lights)
		return d, c, h, p
	end

	local function view(c: any): any
		return c.kernel:Get("Train")
	end

	describe("The train on a phone", function()
		it(
			"comes out of the painted tunnel, draws in houses, is held, entered, crossed and pops; then everything is put away",
			function()
				local d, c, h = phone(3)
				d:Come("toon", { "sleep", "jars", "loot" })
				d:Beside(-60, 30)
				c:Advance(4, FRAME)
				expect(view(c):Part("Rolling") ~= nil).toBe(true)
				-- He draws in the first house: one sees it fly.
				local flew = false
				d:Until(function()
					d:Beside(-20, 45)
					flew = flew or next(view(c):Part("Rolling").flying) ~= nil
					return flew
				end, 40)
				expect(flew).toBe(true)
				d:Size(2)
				local stood = d:Until(function()
					if d:See().lights == 0 then
						d:Beside(-d.Config.NOSE - 8, 0)
					end
					return d:See().stood
				end, 60)
				expect(stood).toBe(true)
				d:Size(1)
				expect(d:Until(function()
					d:Beside(d.Config.TAIL, 0)
					return d.Train:Inside(d.p)
				end, 20)).toBe(true)
				c:Advance(1.5, FRAME)
				expect(view(c):Part("Inside") ~= nil).toBe(true)
				expect(view(c):Part("Rolling")).toBeNil()
				-- She stands on the floor of the wagon, not under it.
				local at = c.kernel:Get("Mount"):Place().Position
				expect(math.abs(at.Y - d.Config.UNDER) < 3).toBe(true)
				for room = 2, 4 do
					expect(d:Follow(function()
						return d:See().inside.room >= room
					end, 120)).toBe(true)
				end
				c:Advance(0.5, FRAME)
				expect(view(c):Part("Inside").wagons[4] ~= nil).toBe(true)
				d:Follow(nil, 90)
				expect(d:See().phase).toBe("popped")
				c:Advance(3, FRAME)
				expect(view(c):Part("Inside")).toBeNil()
				expect(view(c):Part("Rolling") ~= nil).toBe(true)
				expect(d.Big:Size(d.Mount:Lead(d.p))).toBe(3)
				c:Advance(16, FRAME)
				expect(view(c):Part("Left") ~= nil).toBe(true)
				expect(next(view(c):Part("Rolling").hidden)).toBeNil()
				c:Advance(d.Config.GONE, 0.1)
				expect(view(c):Part("Rolling")).toBeNil()
				expect(h.kernel.State:GlobalRoot("Train").now).toBe(false)
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
