-- What her hands do (Packages/Wear/Deeds, Calls, Holds; core/client/Hero/Deed): every deed begins, ends and lets go; a hand is where
-- the thing is; every power, every size and every game of the hold has one.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local FRAME = 1 / 60

	-- The twelve places of system work, by name.
	local function workplaces(test: any): { string }
		local h = test.TestKernel.new({ systems = {} })
		local c = test.ClientHarness.new(h, h:Join(), { noBoot = true })
		local list = {}
		for place in c:require(c.world.game:GetService("ReplicatedStorage").Systems.Work.Places).of do
			table.insert(list, place)
		end
		return list
	end

	local function bench()
		local h = t.TestKernel.new({ systems = {} })
		local c = t.ClientHarness.new(h, h:Join(), { noBoot = true })
		local Wear = c:require(c.world.game:GetService("ReplicatedStorage").Packages.Wear)
		local Deed = c:require(c.core.Hero.Deed)
		local CF, V3 = c.globals.CFrame, c.globals.Vector3
		local Figure, Poses = Wear.Figure, Wear.Poses
		local b: any = { Wear = Wear, V3 = V3, CF = CF, place = CF.new(4, 2, 9), k = 1 }
		function b.new()
			local rope = {}
			function rope:Set(points, strength)
				rope.points, rope.strength = points, strength
			end
			b.rope = rope
			b.deed = Deed.new(rope)
			b.mover = Poses.new("stand")
			b.out = Figure.rest()
			return b.deed
		end
		-- Returns how far she can be from sane: the largest angle, and whether anything is not a number.
		function b.go(seconds: number, each: (() -> ())?)
			for _ = 1, math.ceil(seconds / FRAME - 0.001) do
				b.mover:Step(FRAME)
				local angles = table.clone(b.mover.angles)
				b.deed:Step(FRAME, b.place, b.k, nil)
				b.deed:More(angles)
				Figure.solve(b.mover:Root(b.place), angles, b.out)
				b.deed:Solve(b.out, b.place.Position, FRAME)
				for _, frame in b.out do
					local p = frame.Position
					assert(p == p and (p - b.place.Position).Magnitude < 9, "she comes apart")
				end
				if each then
					each()
				end
			end
		end
		function b.palm(side: number): any
			local palm = Wear.Reach.palm(b.out, side)
			return b.place.Position + (palm - b.place.Position) * b.k
		end
		return b
	end

	describe("Hero: what her hands do", function()
		it("begins every deed, ends it and lets go", function()
			local b = bench()
			local Deeds = b.Wear.Poses.Deeds
			local wrong = {}
			for name, one in Deeds.LIST do
				local deed = b.new()
				local ended = 0
				local at = b.place * b.V3.new(3, 2, -8)
				expect(deed:Do(name, {
					at = at,
					count = 3,
					done = function()
						ended += 1
					end,
				})).toBe(true)
				local ok, why = pcall(function()
					b.go(1)
					if not one.long then
						deed:Stop()
					end
					b.go(7)
					if one.next then -- a sneeze goes on as a hold
						deed:Stop()
						b.go(1)
					end
				end)
				if not ok then
					table.insert(wrong, name .. ": " .. tostring(why))
				elseif deed.Now or deed.one or ended ~= 1 then
					table.insert(wrong, name .. " never ends, or ends twice: " .. ended)
				elseif deed.Cradle then
					table.insert(wrong, name .. " keeps a place for a kitten")
				end
			end
			expect(wrong).toEqual({})
		end)

		it("has a call for each size and power, six wins, two losses and the eight games", function()
			local b = bench()
			local Poses = b.Wear.Poses
			local Calls, Deeds, Holds = Poses.Calls, Poses.Deeds, Poses.Holds
			for size = 1, 4 do
				expect(Poses.ACTS[Calls.SIZE[size]] ~= nil).toBe(true)
			end
			for _, power in t.Content("Powers").List do
				expect(Poses.ACTS[Calls.POWER[power.id] or "none"] ~= nil).toBe(true)
			end
			expect(#Calls.WON).toBe(6)
			expect(#Calls.LOST).toBe(2)
			for _, game in
				{ "", "rub", "scratch", "rock", "lift", "still", "tickle", "hum", "look", "sneeze", "cheek" }
			do
				expect(Deeds.LIST[Holds.NAME[game] or "none"] ~= nil).toBe(true)
			end
			local places = workplaces(t)
			expect(#places).toBe(12)
			for _, place in places do
				expect(Poses.ACTS[Poses.Jobs.ACT[place] or "none"] ~= nil).toBe(true)
			end
			-- A call answers a finger: after a tenth of a second her arms are already somewhere else.
			for _, name in Calls.SIZE do
				local mover = Poses.new("stand")
				local before = mover.angles.rightshoulder
				mover:Set(name)
				for _ = 1, 6 do
					mover:Step(FRAME)
				end
				local moved = (mover.angles.rightshoulder - before).Magnitude + math.abs(mover.angles.waist.X)
				expect(moved > 18).toBe(true)
			end
		end)

		it("holds the rope of light with the hands that pull, wherever the thing is", function()
			local b = bench()
			for _, way in { { 3, 1, -8 }, { -7, 4, -2 }, { 1, 0, 9 }, { 0, 14, -10 } } do
				local deed = b.new()
				local at = b.place * b.V3.new(way[1], way[2], way[3])
				deed:Do("reachboth", { at = at, want = 0.5 })
				b.go(0.8)
				local points = b.rope.points
				expect(points ~= nil and b.rope.strength > 0.3).toBe(true)
				expect((points[1] - at).Magnitude).toBeLessThan(0.01)
				-- The rope goes through both palms, and they are one behind the other on the way to it.
				expect((points[2] - b.palm(-1)).Magnitude).toBeLessThan(0.25)
				expect((points[3] - b.palm(1)).Magnitude).toBeLessThan(0.25)
				expect((b.palm(-1) - at).Magnitude < (b.palm(1) - at).Magnitude + 0.6).toBe(true)
			end
		end)

		it("carries a kitten: the hands are on it, and it never jumps from one game to the next", function()
			local b = bench()
			local critter = {
				height = 2,
				Bounds = function()
					return b.CF.new(), b.V3.new(1.4, 2, 1.8)
				end,
			}
			local deed = b.new()
			local last, most = nil, 0
			for _, game in
				{ "", "rub", "scratch", "rock", "lift", "still", "tickle", "hum", "look", "cheek", "sneeze" }
			do
				deed:Do(b.Wear.Poses.Holds.NAME[game], { critter = critter })
				b.go(1.2, function()
					local now = deed.Cradle.Position
					if last then
						most = math.max(most, (now - last).Magnitude)
					end
					last = now
				end)
				for _, side in { -1, 1 } do
					local q = deed.Cradle:PointToObjectSpace(b.palm(side))
					expect(math.max(math.abs(q.X), math.abs(q.Z)) < 1.05 and q.Y > -0.35 and q.Y < 2.3).toBe(
						true
					)
				end
			end
			expect(most).toBeLessThan(0.4)
		end)
	end)
end
