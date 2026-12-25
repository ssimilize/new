-- What the cannon and the balloons do with somebody who does not fit: a hill, played through on a phone.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config = t.Shared("Toon", "Config")

	describe("Toon Meadows and a hill", function()
		it(
			"plugs the cannon, which flies itself; takes all four balloons, hangs over the grass and comes down",
			function()
				local h = t.TestKernel.new({ systems = { "bag", "big", "land", "friends", "mount", "toon" } })
				local p = h:Join()
				local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
				for _, land in
					{ "friend", "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
				do
					Big:Grant(p, land)
				end
				local c = t.ClientHarness.new(
					h,
					p,
					{ clients = { "big", "land", "friends", "mount", "toon" }, ground = false }
				)
				c:Advance(1)
				local Toon, Me = c.kernel:Get("Toon"), c.kernel:Get("Mount")
				local shot, float = Toon._shot, Toon._float
				local function put(x, z)
					Mount:Put(p, x, Land:Height(x, z), z, "test")
					c:Advance(0.6)
				end
				local function at()
					return Me:Place().Position
				end
				expect((Big:SetSize(p, Mount:Lead(p), 3))).toBe(true)

				local C = Config.CANNON
				put(C.x + 50, C.z - 30)
				expect(shot:Offer(at()).what).toBe("cannon")
				c.world:Run(function()
					shot:Load()
				end)
				c:Advance(1.2)
				expect(shot.mine.phase).toBe("waits")
				local low = Me:Place().Position.Y
				c:Advance(1)
				local flew, rose = 0, 0
				local foot = t.Roblox.Vector3.new(C.x, 0, C.z)
				local Ground = c.kernel:Get("Land")
				local lay = Ground.Lay
				function Ground:Lay(row, move)
					if row == shot.row and move then
						flew = math.max(flew, (move * foot).Y)
					end
					return lay(self, row, move)
				end
				for _ = 1, 60 do
					c:Advance(0.1)
					rose = math.max(rose, at().Y - low)
					if shot.away then
						expect(shot:Offer(at())).toBeNil() -- there is no cannon to sit on
					end
				end
				expect(rose > 6).toBe(true)
				expect(flew > 100).toBe(true)
				expect(shot.mine).toBeNil()
				expect(shot.away).toBeNil()
				expect(Me:Busy()).toBeNil()
				local far = math.sqrt((at().X - C.x) ^ 2 + (at().Z - C.z) ^ 2)
				expect(math.abs(far - C.shots[4].far) < 40).toBe(true)
				expect(Me:Size()).toBe(3)

				local P = Config.POST
				put(P.x, P.z)
				for n = 1, 4 do
					expect(float:Offer(at()) ~= nil).toBe(true)
					c.world:Run(function()
						float:Go()
					end)
					c:Advance(0.6)
					if n < 4 then
						expect(float.held).toBe(n)
						expect(float.trip).toBeNil()
						expect(#float.flying[p.UserId]).toBe(n)
					end
				end
				expect(float.held).toBeNil()
				expect(float.trip.held).toBe(4)
				c:Advance(3)
				expect(at().Y > Land:Height(at().X, at().Z) + 12).toBe(true)
				c:Advance(3)
				expect(#float.flying[p.UserId] < 4).toBe(true)
				expect(c:Store("global.Toon.floats.u" .. p.UserId).held < 4).toBe(true)
				c:Advance(11)
				expect(float.trip).toBeNil()
				expect(Me:Busy()).toBeNil()
				expect(c:Store("global.Toon.floats.u" .. p.UserId)).toBeNil()
				local seen = Mount:Where(p)
				expect(math.abs(seen.x - at().X) + math.abs(seen.z - at().Z) < 12).toBe(true)

				-- One by the rope: it waits until she is small, and then up she goes.
				put(P.x, P.z)
				c.world:Run(function()
					float:Go()
				end)
				c:Advance(1)
				expect(float.held).toBe(1)
				expect((Big:SetSize(p, Mount:Lead(p), 0))).toBe(true)
				c:Advance(3)
				expect(float.trip ~= nil).toBe(true)
				c:Advance(4)
				expect(at().Y > Land:Height(at().X, at().Z) + 40).toBe(true)
				c.world:Run(function()
					float:Press()
				end)
				c:Advance(1)
				expect(float.trip).toBeNil()

				-- And nobody holds one for ever.
				expect((Big:SetSize(p, Mount:Lead(p), 3))).toBe(true)
				put(P.x, P.z)
				c:Advance(Config.POST.regrows)
				c.world:Run(function()
					float:Go()
				end)
				c:Advance(1)
				expect(float.held).toBe(1)
				c:Advance(P.keeps + 3)
				expect(float.held).toBeNil()
				expect(next(float.flying)).toBeNil()
				expect(c:Problems()).toEqual({})
			end
		)
	end)
end
