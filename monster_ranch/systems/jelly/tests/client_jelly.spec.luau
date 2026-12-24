-- My own body on Medusa's face, on the real client: her heart, a tap in time, a tap out of time.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Beat, Place = t.Shared("Jelly", "Beat"), t.Shared("Jelly", "Place")
	local RobloxMock = require("../../../scripts/runtime/RobloxMock")
	local FRAME = 1 / 60

	local function game(): (any, any, any)
		local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "jelly" } })
		local p = h:Join()
		local c =
			t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount", "hud", "jelly" } })
		c:Advance(0.5)
		h:System("Mount")
			:Put(p, Place.X + 30, Place.face(Place.X + 30, Place.Z + 30) + 1, Place.Z + 30, "test")
		c:Advance(1)
		return h, p, c
	end
	local function tap(c)
		RobloxMock.fire(c.world.game:GetService("UserInputService"), "JumpRequest")
	end

	describe("Jelly on the screen", function()
		it(
			"her heart lifts whoever stands on her, one comes down on a beat, and a tap makes it more",
			function()
				local _, _, c = game()
				local Jelly, Mount, Stage = c.kernel:Get("Jelly"), c.kernel:Get("Mount"), c.kernel.Core.Stage
				local heard = {}
				c.kernel:_cue("Jelly.Bounced"):Connect(function(what)
					what.beat = Stage.LandBeat()
					table.insert(heard, what)
				end)
				local waited = 0
				while not Jelly:Flight() and waited < 6 do
					c:Advance(FRAME, FRAME)
					waited += FRAME
				end
				expect(Jelly:Flight() ~= nil).toBe(true)
				-- three landings with a tap just before, then hands off
				for n = 1, 3 do
					local flight = Jelly:Flight()
					while Stage.LandBeat() < flight.till - 0.12 do
						c:Advance(FRAME, FRAME)
					end
					tap(c)
					local guard = 0
					while #heard < n and guard < 60 do
						c:Advance(FRAME, FRAME)
						guard += 1
					end
					expect(#heard).toBe(n)
					expect(heard[n].tapped).toBe(true)
					expect(math.abs(Beat.off(heard[n].beat)) < 0.12).toBe(true)
				end
				expect(Jelly:Count()).toBe(3)
				expect(heard[3].high > heard[2].high and heard[2].high > heard[1].high).toBe(true)
				local high = 0
				local floor = Mount:Place().Position.Y
				local guard = 0
				while #heard < 4 and guard < 600 do
					guard += 1
					c:Advance(FRAME, FRAME)
					high = math.max(high, Mount:Place().Position.Y - floor)
				end
				expect(math.abs(high - heard[3].high) < heard[3].high * 0.15).toBe(true)
				expect(heard[4].tapped).toBe(false)
				expect(heard[4].high < heard[3].high).toBe(true)
				expect(Jelly:Count()).toBe(0)
				expect(#c:Problems()).toBe(0)
			end
		)

		it("five taps on five gumdrops, and the last one throws over the gate", function()
			local h, p, c = game()
			local Jelly, Mount, Stage = c.kernel:Get("Jelly"), c.kernel:Get("Mount"), c.kernel.Core.Stage
			local first = Place.STEPS[1]
			h:System("Mount"):Put(p, first.x, 60, first.z, "test")
			local heard = {}
			c.kernel:_cue("Jelly.Bounced"):Connect(function(what)
				table.insert(heard, Place.step(what.x, what.z) or 0)
			end)
			local far, guard = 0, 0
			while guard < 60 * 25 and far < 60 do
				guard += 1
				local flight = Jelly:Flight()
				if flight and flight.till - Stage.LandBeat() < 0.12 then
					tap(c)
				end
				c:Advance(FRAME, FRAME)
				far = Place.STEPS[5].z - Mount:Place().Position.Z
			end
			expect(table.concat(heard, " ")).toBe("1 1 2 3 4 5") -- she falls on the first one, and is thrown on from there
			expect(far >= 60).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)

		it("in the Long Breath the lagoon is dry, and one walks on its floor", function()
			local Tide, Clock = t.Shared("Land", "Tide"), t.Shared("Jelly", "Clock")
			local h, p, c = game()
			local Jelly, Mount, Land = c.kernel:Get("Jelly"), c.kernel:Get("Mount"), c.kernel:Get("Land")
			local Wonders = t.Content("Wonders")
			local at = 1_800_000_000
			Wonders.Force("jelly", at)
			expect(Tide.level("lagoon", at - 5)).toBe(0)
			expect(Tide.level("lagoon", at + 120)).toBe(-16)
			expect(Tide.level("lagoon", at + Clock.LONG + 1)).toBe(0)
			Wonders.Force(nil)
			local x, z = Place.X + 20, Place.Z - 170
			Land:RegisterTide("lagoon", function() -- on the client: it has its own copy of the tide
				return 1
			end)
			h:System("Mount"):Put(p, x, Land:Floor(x, z) + 2, z, "test")
			c:Advance(3, FRAME)
			local mine = Mount:Place().Position
			local floor = Land:Floor(mine.X, mine.Z)
			expect(floor < -8).toBe(true)
			expect(math.abs(mine.Y - floor) < 1).toBe(true)
			expect(Jelly:Flight()).toBe(nil)
			expect(#c:Problems()).toBe(0)
		end)

		it("a kitten goes in at the mouse door, up onto the keys, and he hums what she played", function()
			local h, p, c = game()
			local Jelly, Mount = c.kernel:Get("Jelly"), c.kernel:Get("Mount")
			local tune = { { 2, 0 }, { 2, 2 }, { 5, 4 }, { 6, 6 } }
			expect(h:Reject(p, "Jelly.Tune", { notes = tune })).toBe("He cannot hear you from here.")
			h:System("Big"):SetSize(p, h:System("Mount"):Lead(p), 0)
			h:Advance(2)
			local frog = Jelly._frog
			h:System("Mount"):Put(p, Place.FROG.x + 57, 18, Place.FROG.z - 5, "test")
			c:Advance(0.5, FRAME)
			expect(Mount:Size()).toBe(0)
			expect(frog:In()).toBe(true)
			-- Onto the gumdrop, from above, as with a hop.
			local frame = frog:_frame()
			local over = frame * t.Roblox.Vector3.new(0, 9, 30)
			h:System("Mount"):Put(p, over.X, over.Y, over.Z, "test")
			local guard = 0
			while guard < 240 and #frog.run.notes == 0 do
				guard += 1
				c:Advance(FRAME, FRAME)
			end
			expect(#frog.run.notes).toBe(1)
			expect(frog:In()).toBe(true)
			expect(frame:PointToObjectSpace(Mount:Place().Position).Y > 22).toBe(true)
			h:Call(p, "Jelly.Tune", { notes = tune })
			c:Advance(0.2, FRAME)
			expect(c.kernel.Store:Get("global.Jelly.tune")).toEqual(tune)
			h:Advance(3)
			expect(h:Reject(p, "Jelly.Tune", { notes = { { 1, 0 }, { 1, 0 }, { 1, 0 }, { 1, 0 } } })).toBe(
				"He did not catch that."
			)
			expect(#c:Problems()).toBe(0)
		end)

		it("a kitten under the sock taps one beat before the toe peeks out, and it laughs", function()
			local h, p, c = game()
			local Jelly, Stage = c.kernel:Get("Jelly"), c.kernel.Core.Stage
			local Toe, Bag = t.Shared("Jelly", "Toe"), h:System("Bag")
			expect(h:Reject(p, "Jelly.Toe", {})).toBe("Not now.")
			h:System("Big"):SetSize(p, h:System("Mount"):Lead(p), 0)
			h:Advance(2)
			local sock, stars = Jelly._sock, Bag:Count(p, "star", "all")
			h:System("Mount"):Put(p, Place.HIPPO.x, 18, Place.HIPPO.z + 57, "test")
			c:Advance(0.5, FRAME)
			local frame = sock.jar:Frame()
			-- in at the door, which is at 50 degrees from his front
			local door = frame
				* t.Roblox.Vector3.new(math.sin(math.rad(50)) * 57, 2, math.cos(math.rad(50)) * 57)
			h:System("Mount"):Put(p, door.X, door.Y, door.Z, "test")
			c:Advance(0.5, FRAME)
			expect(sock:In()).toBe(true)
			local over = frame * t.Roblox.Vector3.new(30, 9, 0)
			h:System("Mount"):Put(p, over.X, over.Y, over.Z, "test")
			local guard = 0
			while sock.laughs < 0 and guard < 60 * 40 do
				guard += 1
				local flight = Jelly:Flight()
				if
					flight
					and flight.till - Stage.LandBeat() < 0.12
					and Toe.out(sock.n, flight.till + 1) > 0.9
				then
					tap(c)
				end
				c:Advance(FRAME, FRAME)
			end
			expect(sock.laughs > 0).toBe(true)
			expect(sock:In()).toBe(true)
			c:Advance(1, FRAME)
			expect(Bag:Count(p, "star", "all")).toBe(stars + Toe.STARS)
			expect(#c:Problems()).toBe(0)
		end)

		it("from high up into her mouth, up all the pearls in time, and out with what lies there", function()
			local h, p, c = game()
			local Jelly, Mount, Stage = c.kernel:Get("Jelly"), c.kernel:Get("Mount"), c.kernel.Core.Stage
			local Bell, Clock = t.Shared("Jelly", "Bell"), t.Shared("Jelly", "Clock")
			local Bag, mouth, hall = h:System("Bag"), Place.MOUTH, Jelly._hall
			expect(h:Reject(p, "Jelly.Bubble", {})).toBe("Not now.")
			local stars = Bag:Count(p, "star", "all")
			-- Down from 60 over her lips, so that she touches them while they are open.
			local guard = 0
			while Stage.LandBeat() % Clock.GUM < Clock.GUM - 0.6 and guard < 2000 do
				guard += 1
				c:Advance(FRAME, FRAME)
			end
			h:System("Mount"):Put(p, mouth.x, Place.face(mouth.x, mouth.z) + 60, mouth.z, "test")
			guard = 0
			while not hall:In() and guard < 240 do
				guard += 1
				c:Advance(FRAME, FRAME)
			end
			expect(hall:In()).toBe(true)
			c:Advance(2, FRAME)
			expect(math.abs(Mount:Place().Position.Y - Bell.Y) < 1).toBe(true)
			local first = Bell.PEARLS[1]
			h:System("Mount"):Put(p, Place.X + first.x, Bell.Y + first.y + 8, Place.Z + first.z, "test")
			guard = 0
			while hall:In() and guard < 60 * 60 do
				guard += 1
				local flight = Jelly:Flight()
				if flight and flight.till - Stage.LandBeat() < 0.12 or guard == 5 then
					tap(c)
				end
				c:Advance(FRAME, FRAME)
			end
			expect(hall:In()).toBe(false)
			expect(Bag:Count(p, "star", "all")).toBe(stars + Bell.STARS)
			c:Advance(3, FRAME)
			local at = Mount:Place().Position
			expect(at.Y > 5 and at.Z < Place.Z - 300).toBe(true)
			expect(#c:Problems()).toBe(0)
		end)
	end)
end
