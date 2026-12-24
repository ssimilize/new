-- Those who answer, on the real client: the spoon falls and he is glad, the bears throw her on, the octopus gets his balls.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Place, Glad = t.Shared("Jelly", "Place"), t.Shared("Jelly", "Glad")
	local FRAME = 1 / 30
	local FOREIGN = "is made twice" -- names other systems have both given

	local function mine(c: any): string
		local list = {}
		for _, one in c:Problems() do
			if not string.find(tostring(one), FOREIGN, 1, true) then
				table.insert(list, tostring(one))
			end
		end
		return table.concat(list, " | ")
	end

	local function enter()
		local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "jelly" } })
		local p = h:Join()
		local c =
			t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount", "hud", "jelly" } })
		c:Advance(0.5, FRAME)
		return h, p, c, c.kernel:Get("Jelly"), c.kernel:Get("Mount")
	end

	describe("Those who answer", function()
		it(
			"the ring of bears throws whoever stands in the middle onto a paw, and on from there in time",
			function()
				local h, p, c, Jelly = enter()
				h:System("Mount"):Put(p, Place.X, Place.face(Place.X, Place.Z + 40) + 1, Place.Z + 40, "test")
				c:Advance(0.3, FRAME)
				local glad = Jelly._glad
				local rows = glad:_rows()
				expect(#rows.bears).toBe(8)
				expect(rows.spoon ~= nil and rows.pudding ~= nil and rows.octo ~= nil).toBe(true)
				local Land = c.kernel:Get("Land")
				h:System("Mount"):Put(p, rows.x, Land:Height(rows.x, rows.z), rows.z, "test")
				local on = {}
				local Stage = c.kernel.Core.Stage
				for _ = 1, 900 do
					local flight = Jelly:Flight()
					if flight and flight.till - Stage.LandBeat() < 0.12 then
						c.world:Run(function()
							Jelly._bouncer:Tap()
						end)
					end
					c:Advance(FRAME, FRAME)
					for n in glad.dips do
						on[n] = true
					end
					if glad.cheer > 0 then
						break
					end
				end
				local many = 0
				for _ in on do
					many += 1
				end
				expect(many).toBe(8)
				expect(glad.cheer > 0).toBe(true)
				expect(mine(c)).toBe("")
			end
		)

		it(
			"a house at the spoon makes the pudding glad, and it all stands up again; a landing gives the octopus his balls",
			function()
				local h, p, c, Jelly, Mount = enter()
				h:System("Mount"):Put(p, Place.X, Place.face(Place.X, Place.Z + 40) + 1, Place.Z + 40, "test")
				c:Advance(0.3, FRAME)
				local glad = Jelly._glad
				local rows = glad:_rows()
				local seen = Mount.Seen
				local at = t.Roblox.Vector3.new(rows.spoon.x + 12, 0, rows.spoon.z)
				local tall = 8
				Mount.Seen = function()
					return { at = at, tall = tall, speed = 0, velocity = t.Roblox.Vector3.zero }
				end
				c:Advance(1, FRAME)
				expect(glad.pushed).toBe(nil) -- a horse does not move it
				tall = 26
				c:Advance(3, FRAME)
				Mount.Seen = seen
				expect(glad.pushed ~= nil and glad.glad ~= nil).toBe(true)
				c.world:Run(function()
					glad:Bounced({
						recipe = "jelly/octo",
						tapped = true,
						x = rows.octo.x,
						y = 20,
						z = rows.octo.z,
					})
				end)
				c:Advance(0.2, FRAME)
				expect(#glad.balls).toBe(3)
				glad.pushed.t = Glad.FALL + Glad.LIES + Glad.RISE - 0.1
				c:Advance(0.5, FRAME)
				expect(glad.pushed == nil and glad.glad == nil).toBe(true)
				expect(mine(c)).toBe("")
			end
		)

		it(
			"four old Gulperlings sleep in the shells while the water is away, wake for whoever comes, and are gone with the tide",
			function()
				local h, p, c, Jelly = enter()
				h:System("Mount"):Put(p, Place.X, Place.face(Place.X, Place.Z + 40) + 1, Place.Z + 40, "test")
				c:Advance(0.3, FRAME)
				local sleepers = Jelly._sleepers
				expect(#sleepers:_shells()).toBe(4)
				expect(#sleepers.beds).toBe(0)
				local V = t.Roblox.Vector3.new
				c.world:Run(function()
					sleepers:Step(V(Place.X, 40, Place.Z), 1, FRAME)
				end)
				expect(#sleepers.beds).toBe(4)
				local bed = sleepers.beds[2]
				expect(bed.awake).toBe(nil)
				c.world:Run(function()
					sleepers:Step(bed.at.Position, 1, FRAME)
				end)
				expect(bed.awake ~= nil).toBe(true)
				expect(sleepers.beds[1].awake).toBe(nil)
				c.world:Run(function()
					sleepers:Step(V(Place.X, 40, Place.Z), 0.1, FRAME)
				end)
				expect(#sleepers.beds).toBe(0)
				expect(mine(c)).toBe("")
			end
		)
	end)
end
