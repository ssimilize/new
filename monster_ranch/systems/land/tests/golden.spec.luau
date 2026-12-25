-- The things with a golden rim: each has an act, comes back to its place, throws in its size, and server and phone agree.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Golden, Twelve = t.Shared("Land", "Golden"), t.Shared("Land", "Twelve")
	local LANDS = { "toon", "plush", "jelly" }

	describe("Golden things, the acts", function()
		it("gives every kind of the three lands an act, and no act twice in one land", function()
			for _, land in LANDS do
				local seen = {}
				for _, recipe in Twelve[land] do
					local act = Golden.of(recipe)
					expect(act ~= nil).toBe(true)
					expect(seen[act]).toBeNil()
					seen[act] = recipe
				end
			end
		end)

		it("has some of each kind standing in its land", function()
			for _, land in LANDS do
				local many = {}
				for _, row in Golden.list(land) do
					many[row.recipe] = (many[row.recipe] or 0) + 1
				end
				for _, recipe in Twelve[land] do
					if not many[recipe] then
						error(recipe .. " stands nowhere")
					end
				end
			end
		end)

		it("begins and ends where the thing stands, and never leaps on the way", function()
			local tall = 10
			for _, act in Golden.OF do
				for size = 0, 3 do
					local long = Golden.long(act, size)
					local steps = math.ceil(long * 60)
					local bx, by, bz, bl, bt = 0, 0, 0, 0, 0
					for i = 1, steps do
						local x, y, z, lean, turn = Golden.pose(act, i / steps, size, tall, 0.6, 0.8, 1)
						local far = math.sqrt((x - bx) ^ 2 + (y - by) ^ 2 + (z - bz) ^ 2)
						-- so many heights of a thing of this size in one frame is a leap
						if far > (if act == "kick" or act == "lift" then 9 else 2.2) then
							error(string.format("%s, size %d: %.1f studs in frame %d", act, size, far, i))
						end
						local round = math.abs((turn - bt + math.pi) % (2 * math.pi) - math.pi)
						expect(math.abs(lean - bl) < 0.6 and round < 0.7).toBe(true)
						bx, by, bz, bl, bt = x, y, z, lean, turn
					end
					expect(bx == 0 and by == 0 and bz == 0).toBe(true)
				end
			end
		end)

		it("throws farther the larger the thing is, and never faster than a body may fly", function()
			for _, act in Golden.OF do
				local last = 0
				for size = 0, 3 do
					local most = 0
					for _, beat in Golden.beats(act, size) do
						for n = 1, 6 do
							local up, out = Golden.throw(beat, act, size, 0, n)
							expect(up <= 170 and out <= 400).toBe(true)
							most = math.max(most, up + out)
						end
					end
					expect(most > last).toBe(true)
					last = most
				end
			end
			-- five in a row on the pincushion: each higher than the one before, the sixth like the fifth
			local beat, before = Golden.beats("pling", 1)[1], 0
			for n = 1, 5 do
				local up = Golden.throw(beat, "pling", 1, 1, n)
				expect(up > before).toBe(true)
				before = up
			end
			expect((Golden.throw(beat, "pling", 1, 1, 6))).toBe(before)
			-- a hill is only tickled by what is a kitten
			expect(Golden.throw(beat, "pling", 0, 3, 1) < 12).toBe(true)
		end)

		it("sends her the way its act wants", function()
			local x, z = Golden.way("spit", 0, 1, 0, 1, 0) -- she stands south of it and is spat to the north
			expect(z).toBe(-1)
			expect(math.abs(x)).toBe(0)
			x, z = Golden.way("spin", 1, 0, 1, 0, 0) -- off the rim, not away from the middle
			expect(math.abs(z) > 0.9 and x > 0).toBe(true)
			x, z = Golden.way("whoosh", 0, 1, 0, 1, 0) -- in at the front, out at the back
			expect(z).toBe(-1)
			x, z = Golden.way("burst", 1, 0, 0, 0, 0) -- right in its middle: to where she touched it
			expect(x).toBe(1)
		end)
	end)

	describe("Golden things, played", function()
		it("answers whoever stands before it, throws her, and tells who is near", function()
			local h = t.TestKernel.new({ systems = { "big", "land", "friends", "mount" } })
			local p, other, far = h:Join(), h:Join(), h:Join()
			local Big, Mount, Land = h:System("Big"), h:System("Mount"), h:System("Land")
			for _, who in { p, other, far } do
				for _, land in { "friend", "toon", "plush", "jelly" } do
					Big:Grant(who, land)
				end
			end
			local c =
				t.ClientHarness.new(h, p, { clients = { "big", "land", "friends", "mount" }, ground = false })
			c:Advance(1)
			local Me, Here = c.kernel:Get("Mount"), c.kernel:Get("Land")

			local spool
			for _, row in Golden.list("plush") do
				if row.recipe == "plush/spool" and (not spool or row.wide < spool.wide) then
					spool = row
				end
			end
			local z = spool.z + spool.wide / 2 + 3
			local function put(who, x, at)
				Mount:Put(who, x, Land:Height(x, at), at, "test")
			end
			put(p, spool.x, z)
			put(other, spool.x + 60, z)
			put(far, 0, 0)
			c:Advance(1.5)

			local from = Me:Place().Position
			local yes
			c.world:Run(function()
				yes = Here:Touch(spool.key)
			end)
			expect(yes).toBe(true)
			c:Advance(0.2)
			local said = h:LastEvent(other, "Land.Touched")
			expect(said ~= nil).toBe(true)
			expect(said.payload.key).toBe(spool.key)
			expect(said.payload.n).toBe(1)
			expect(h:LastEvent(far, "Land.Touched")).toBeNil()
			expect(Here._golden._acts[spool.key] ~= nil).toBe(true)
			-- while it spins nobody can touch it
			expect(h:Call(other, "Land.Touch", { key = spool.key }).ok).toBe(false)
			c:Advance(4)
			expect(next(Here._golden._acts)).toBeNil()
			local at = Me:Place().Position
			expect((at - from).Magnitude > 8).toBe(true)
			-- and the server believed it
			local seen = Mount:Where(p)
			expect(math.abs(seen.x - at.X) + math.abs(seen.z - at.Z) < 10).toBe(true)
			-- from far away nothing answers
			expect(h:Call(far, "Land.Touch", { key = spool.key }).ok).toBe(false)
			-- and a thing without a golden rim never does
			expect(h:Call(p, "Land.Touch", { key = "t_plush_99999" }).ok).toBe(false)
		end)
	end)
end
