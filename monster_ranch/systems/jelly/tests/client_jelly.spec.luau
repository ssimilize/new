-- My own body on Medusa's face, on the real client: her heart, a tap in time, a tap out of time.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Beat, Place = t.Shared("Jelly", "Beat"), t.Shared("Jelly", "Place")
	local RobloxMock = require("../../../scripts/runtime/RobloxMock")
	local FRAME = 1 / 30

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
				expect(faults(c)).toBe("")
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
			while guard < 30 * 25 and far < 60 do
				guard += 1
				local flight = Jelly:Flight()
				if flight and flight.till - Stage.LandBeat() < 0.12 then
					press(c, flight)
				end
				c:Advance(FRAME, FRAME)
				far = Place.STEPS[5].z - Mount:Place().Position.Z
			end
			expect(table.concat(heard, " ")).toBe("1 1 2 3 4 5") -- she falls on the first one, and is thrown on from there
			expect(far >= 60).toBe(true)
			expect(faults(c)).toBe("")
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
			expect(faults(c)).toBe("")
		end)
	end)
end
