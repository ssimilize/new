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
	end)
end
