-- The goldfish's bubble on the real client: in at the mouse door, up in the bubble onto the head; and a press lets it burst.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Lift, Place = t.Shared("Jelly", "Lift"), t.Shared("Jelly", "Place")
	local RobloxMock = require("../../../scripts/runtime/RobloxMock")
	local FRAME = 1 / 30

	local all: any = nil
	local function game(): (any, any, any, any, any)
		if not all then -- one game for both cases: to set the land up takes most of the time
			local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "jelly" } })
			local p = h:Join()
			local c =
				t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount", "hud", "jelly" } })
			c:Advance(0.5)
			all = { h, p, c }
		end
		local h, p, c = all[1], all[2], all[3]
		h:Advance(2)
		local fish = c.kernel:Get("Jelly")._fish
		h:System("Mount"):Put(p, Place.AXOLOTL.x, 18, Place.AXOLOTL.z - 80, "test")
		c:Advance(0.5, FRAME)
		local frame = fish.jar:Frame()
		local function put(x: number, y: number, z: number)
			local to = frame * t.Roblox.Vector3.new(x, y, z)
			h:System("Mount"):Put(p, to.X, to.Y, to.Z, "test")
			c:Advance(0.5, FRAME)
		end
		put(math.sin(math.rad(50)) * 57, 2, math.cos(math.rad(50)) * 57)
		expect(fish:In()).toBe(true)
		put(Lift.SPOT.x, 1, Lift.SPOT.z)
		local guard = 0
		while not fish:Rides() and guard < 30 * 6 do
			guard += 1
			c:Advance(FRAME, FRAME)
		end
		expect(fish:Rides()).toBe(true)
		return h, p, c, fish, frame
	end

	describe("Lift on the screen", function()
		it("carries a kitten through the jelly onto the head, and the look is paid", function()
			local h, p, c, fish, frame = game()
			local Bag, Mount = h:System("Bag"), c.kernel:Get("Mount")
			local stars = Bag:Count(p, "star", "all")
			local guard = 0
			while fish:Rides() and guard < 30 * 15 do
				guard += 1
				c:Advance(FRAME, FRAME)
			end
			local mine = frame:PointToObjectSpace(Mount:Place().Position)
			expect(guard > 30 * 8).toBe(true) -- all the way, not dropped on the way
			expect(mine.Y > Lift.HIGH).toBe(true)
			c:Advance(2, FRAME)
			mine = frame:PointToObjectSpace(Mount:Place().Position)
			expect(mine.Y > Lift.HIGH and math.abs(mine.X) < 40 and math.abs(mine.Z) < 40).toBe(true)
			expect(fish:In()).toBe(false)
			expect(Bag:Count(p, "star", "all")).toBe(stars + Lift.STARS)
			expect(#c:Problems()).toBe(0)
		end)
		it("bursts at a press, and she falls", function()
			local _, _, c, fish, frame = game()
			local Mount = c.kernel:Get("Mount")
			c:Advance(2, FRAME)
			local high = frame:PointToObjectSpace(Mount:Place().Position).Y
			expect(high > 8).toBe(true)
			RobloxMock.fire(c.world.game:GetService("UserInputService"), "JumpRequest")
			expect(fish:Rides()).toBe(false)
			c:Advance(0.6, FRAME)
			expect(frame:PointToObjectSpace(Mount:Place().Position).Y < high).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)
	end)
end
