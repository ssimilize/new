-- The rooms of the lagoon on the real client: the keys in the frog, the toe in the sock, Under the Bell.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Place = t.Shared("Jelly", "Place")
	local RobloxMock = require("../../../scripts/runtime/RobloxMock")
	local FRAME = 1 / 30
	-- Beats before the landing in which these specs press: more than two frames, for she may touch down one early. A child has 0.3.
	local WINDOW = 0.2

	-- One game for all cases: to set the land up takes most of the time.
	local all: any = nil
	local function game(): (any, any, any)
		if not all then
			local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "jelly" } })
			local p = h:Join()
			local c =
				t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount", "hud", "jelly" } })
			c:Advance(0.5)
			all = { h, p, c }
		end
		local h, p, c = all[1], all[2], all[3]
		h:System("Big"):SetSize(p, h:System("Mount"):Lead(p), 0)
		h:Advance(2)
		h:System("Mount")
			:Put(p, Place.X + 30, Place.face(Place.X + 30, Place.Z + 30) + 1, Place.Z + 30, "test")
		c:Advance(1)
		return h, p, c
	end
	local function faults(c: any): string
		local list = {}
		for _, one in c:Problems() do
			table.insert(list, tostring(one))
		end
		return table.concat(list, " | ")
	end
	local function tap(c)
		RobloxMock.fire(c.world.game:GetService("UserInputService"), "JumpRequest")
	end
	-- Once for each flight, as somebody plays who hears the beat: a press in every frame is hammering, and counts for nothing.
	local pressed: any = nil
	local function press(c: any, flight: any)
		if flight ~= pressed then
			pressed = flight
			tap(c)
		end
	end

	describe("The rooms on the screen", function()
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
			expect(faults(c)).toBe("")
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
			while sock.laughs < 0 and guard < 30 * 40 do
				guard += 1
				local flight = Jelly:Flight()
				if
					flight
					and flight.till - Stage.LandBeat() < WINDOW
					and Toe.out(sock.n, flight.till + 1) > 0.9
				then
					press(c, flight)
				end
				c:Advance(FRAME, FRAME)
			end
			expect(sock.laughs > 0).toBe(true)
			expect(sock:In()).toBe(true)
			c:Advance(1, FRAME)
			expect(Bag:Count(p, "star", "all")).toBe(stars + Toe.STARS)
			-- From in there straight under the bell: the jar lets go, and the pearls throw her.
			local Bell = t.Shared("Jelly", "Bell")
			local pearl = Bell.PEARLS[1]
			h:System("Mount"):Put(p, Place.X + pearl.x, Bell.Y + pearl.y + 8, Place.Z + pearl.z, "test")
			local log, thrown = {}, false
			for n = 1, 60 do
				c:Advance(FRAME, FRAME)
				thrown = thrown or Jelly:Flight() ~= nil
				if n % 4 == 0 then
					table.insert(
						log,
						string.format("%.1f", c.kernel:Get("Mount"):Place().Position.Y - Bell.Y)
					)
				end
			end
			if not thrown then
				error("no pearl throws her; her height over the floor: " .. table.concat(log, " "))
			end
			expect({ sock:In(), Jelly._hall:In() }).toEqual({ false, true })
			expect(faults(c)).toBe("")
		end)

		it("from high up into her mouth, up all the pearls in time, and out with what lies there", function()
			local h, p, c = game()
			local Jelly, Mount, Stage = c.kernel:Get("Jelly"), c.kernel:Get("Mount"), c.kernel.Core.Stage
			local Bell, Clock = t.Shared("Jelly", "Bell"), t.Shared("Jelly", "Clock")
			local Bag, mouth, hall = h:System("Bag"), Place.MOUTH, Jelly._hall
			expect(h:Reject(p, "Jelly.Bubble", {})).toBe("Not now.")
			local stars = Bag:Count(p, "star", "all")
			-- Down from 60 over her lips, so that she touches them in the middle of the two beats while they are open. She sinks like a leaf.
			local falls = 60 / t.Shared("Mount", "Config").FEEL[Mount:Size() + 1].fall * 2 -- beats
			local guard = 0
			while Stage.LandBeat() % Clock.GUM < Clock.GUM + Clock.OPEN / 2 - falls and guard < 2000 do
				guard += 1
				c:Advance(FRAME, FRAME)
			end
			h:System("Mount"):Put(p, mouth.x, Place.face(mouth.x, mouth.z) + 60, mouth.z, "test")
			guard = 0
			local log = {}
			while not hall:In() and guard < 240 do
				guard += 1
				c:Advance(FRAME, FRAME)
				if guard % 6 == 0 then
					local at, flight = Mount:Place().Position, Jelly:Flight()
					table.insert(
						log,
						string.format(
							"%.1f y%.0f%s%s",
							Stage.LandBeat() % Clock.GUM,
							at.Y,
							if flight then " f" .. math.floor(flight.high) else "",
							if hall.asked then " asked" else ""
						)
					)
				end
			end
			if not hall:In() then
				error("she is not swallowed: " .. table.concat(log, "; "))
			end
			c:Advance(2, FRAME)
			expect(math.abs(Mount:Place().Position.Y - Bell.Y) < 1).toBe(true)
			local first = Bell.PEARLS[1]
			h:System("Mount"):Put(p, Place.X + first.x, Bell.Y + first.y + 8, Place.Z + first.z, "test")
			guard = 0
			while hall:In() and guard < 30 * 60 do
				guard += 1
				local flight = Jelly:Flight()
				if flight and flight.till - Stage.LandBeat() < WINDOW then
					press(c, flight)
				elseif guard == 5 then
					tap(c)
				end
				c:Advance(FRAME, FRAME)
			end
			expect(hall:In()).toBe(false)
			expect(Bag:Count(p, "star", "all")).toBe(stars + Bell.STARS)
			c:Advance(3, FRAME)
			local at = Mount:Place().Position
			expect(at.Y > 5 and at.Z < Place.Z - 300).toBe(true)
			expect(faults(c)).toBe("")
		end)
	end)
end
