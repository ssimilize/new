-- The picture of a fight: nobody's face leaves it for long, and nothing that grows there stands between the two.
return function(t)
	local it, expect = t.it, t.expect
	local Meadow = require("./Meadow")(t)
	local Places = t.Shared("Ring", "Places")
	local V, CF = t.Roblox.Vector3, t.Roblox.CFrame
	local FRAME = 1 / 30
	local EYES = 0.8 -- so high, of a head's height, are the eyes of the higher ones (0.45 to 0.9)

	local function client()
		local m = Meadow.new({ systems = { "big", "ring" } })
		local p = m:Join({ { line = "staticat" } }, 12)
		local c = t.ClientHarness.new(m.h, p, {
			viewport = t.Roblox.Vector2.new(568, 320),
			clients = { "big", "hud", "ring" },
		})
		return c, c.world.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Ring
	end

	local function nothing() end
	local quiet = {
		Fx = { Burst = nothing, Wave = nothing },
		Sound = { Play = nothing, Voice = nothing },
		Camera = { Kick = nothing, Shake = nothing },
		Freeze = nothing,
		Buzz = nothing,
	}

	-- The size buttons on the smallest phone: left, top, side in pixels of 568 x 320 (the ladder of hud).
	local BUTTONS = { { 373, 248, 44 }, { 380, 195, 48 }, { 415, 144, 56 }, { 480, 121, 62 } }

	it("all families as they are: both eyes of both in the picture, and beside the buttons", function()
		local fs, luau = require("@lune/fs"), require("@lune/luau")
		local bodies = {}
		for _, line in fs.readDir("content/pets") do
			local path = "content/pets/" .. line .. "/Rigs.luau"
			if fs.isFile(path) then
				bodies[line] = luau.load(fs.readFile(path), { debugName = "Rigs" })()
			end
		end
		local count, bad = 0, {}
		for line, rigs in bodies do
			count += 1
			for mine = 0, 3 do
				for its = 0, 3 do
					for _, who in { "me", "it" } do
						local size = if who == "me" then mine else its
						local at, turn = Places.home(who, mine, its)
						local data = rigs[tostring(size + 1)] or rigs["3"]
						local head, tall = Places.head(data), Places.studs(size)
						local lens, near = Places.lens(mine, its), Places.deep(math.min(mine, its))
						local facing = CF.new(at) * CF.Angles(0, math.rad(turn) + math.pi, 0)
						for _, eye in data.marks.eyes do
							local point = facing
								* V.new(
									eye[1] * head.fit * tall,
									head.eyes * tall,
									(eye[3] * head.fit + head.back) * tall
								)
							local seen = Places.after(
								lens,
								Places.much(lens, { point + V.new(0, 0.05 * tall, 0) }, near),
								near
							)
							local x, y = Places.see(seen, point, Places.PHONE)
							local hidden = math.abs(x) > 0.97 or math.abs(y) > 0.97
							for _, b in BUTTONS do
								local px, py = (x + 1) * 284 - b[1], (1 - y) * 160 - b[2]
								hidden = hidden or px > 0 and px < b[3] and py > 0 and py < b[3]
							end
							if hidden then
								table.insert(bad, string.format("%s %s %d:%d", line, who, mine, its))
							end
						end
					end
				end
			end
		end
		expect(count >= 36).toBe(true)
		expect(bad).toEqual({})
	end)

	it("they look towards each other, and nobody shows us the back of the head", function()
		for mine = 0, 3 do
			for its = 0, 3 do
				local a, turnA = Places.home("me", mine, its)
				local b, turnB = Places.home("it", mine, its)
				a += V.new(0, Places.studs(mine) * 0.75, 0)
				b += V.new(0, Places.studs(its) * 0.75, 0)
				for _, row in { { a, b, turnA, 1 }, { b, a, turnB, -1 } } do
					local at, to, turn, side = row[1], row[2], row[3], row[4]
					local way = Places.gaze(at, to, turn) - at
					local front = V.new(-at.X, 0, -at.Z).Unit
					local flat = V.new(way.X, 0, way.Z).Unit
					local off = math.deg(math.acos(math.clamp(front:Dot(flat), -1, 1)))
					expect(off <= math.max(50, math.abs(turn)) + 0.1).toBe(true)
					expect(front:Cross(flat).Y * side > 0).toBe(true) -- mine to the right, the other one to the left
					expect(math.abs(math.deg(math.asin(way.Unit.Y))) <= 28.1).toBe(true)
				end
			end
		end
		-- Nose to nose the body is turned farther, and the face with it.
		local at, to = V.new(-2, 2, -20), V.new(2, 2, -20)
		local way = Places.gaze(at, to, 85) - at
		expect(way.Unit.X > 0.95).toBe(true)
	end)

	it(
		"a body of glass stands to the right of whoever has left it and behind both, inside the picture",
		function()
			local wide = math.tan(math.rad(Places.FOV / 2)) * Places.PHONE
			for size = 0, 3 do
				for other = 0, 3 do
					for _, who in { "me", "it" } do
						local at = Places.glass(who, size, other)
						local x = at.X / (wide * -at.Z)
						expect(x > -0.5 and x < 0.62).toBe(true)
						local own = Places.home(
							who,
							if who == "me" then size else other,
							if who == "me" then other else size
						)
						expect(x > own.X / (wide * -own.Z) + 0.15).toBe(true)
						expect(at.Z < own.Z).toBe(true)
					end
				end
			end
		end
	)
	it("the size on the screen says the size: the next one is a good quarter higher", function()
		for other = 0, 3 do
			for _, who in { "me", "it" } do
				local last = 0
				for size = 0, 3 do
					local box = if who == "me"
						then Places.box("me", size, other, Places.PHONE)
						else Places.box("it", other, size, Places.PHONE)
					expect(box.share > last * 1.25).toBe(true)
					last = box.share
				end
				expect(last > 0.66).toBe(true)
			end
		end
	end)

	it(
		"in every clash both faces are in the picture nearly all the time, and whoever was hit is not behind the other",
		function()
			local c, scripts = client()
			local Clashes, Lens = c:require(scripts.Clashes), c:require(scripts.Lens)
			local bad = {}
			c.world:Run(function()
				for mine = 0, 3 do
					for its = 0, 3 do
						for n = 0, 3 do
							local wins, times = n % 2 == 0, n // 2
							local a, turnA = Places.home("me", mine, its)
							local b, turnB = Places.home("it", mine, its)
							local w, l = if wins then mine else its, if wins then its else mine
							local row = Clashes.of(w, l, times)
							local hw, hl = if wins then a else b, if wins then b else a
							local function body(tall: number, at)
								return {
									at = at,
									tall = tall,
									body = {
										Local = function()
											return CF.new(0, tall * 0.7, 0)
										end,
									},
									Head = function(self)
										return self.at + V.new(0, tall * 0.8, 0)
									end,
									Mouth = function(self)
										return self.at + V.new(0, tall * 0.7, 0)
									end,
									Mark = function()
										return V.new(0, tall * 0.7, -tall * 0.18)
									end,

									Act = nothing,
								}
							end
							local case = {
								hw = hw,
								hl = hl,
								m = hl:Lerp(hw, row.meet or 0.5),
								tw = if wins then turnA else turnB,
								tl = if wins then turnB else turnA,
								dw = Places.studs(w),
								dl = Places.studs(l),
								side = if wins then 1 else -1,
								stage = quiet,
								gone = {},
							} :: any
							case.w, case.l = body(case.dw, hw), body(case.dl, hl)
							local lens = Lens.new({
								Prefs = {
									Motion = function()
										return true
									end,
								},
								Stage = {
									Camera = {
										Take = function()
											return { Release = nothing }
										end,
									},
								},
							})
							lens:Go(mine, its, true)
							local out, all = { 0, 0 }, 0
							local hidden, large, looks = 0, 0, 0 -- for the half second after the hit
							for step = -6, row.long / FRAME do
								local one, two = row.pose(case, step * FRAME)
								case.w.at, case.l.at = one.at, two.at
								local heads = {
									one.at + V.new(
										0,
										case.dw * (one.tall or 1) * (one.press or 1) * (EYES + 0.05),
										0
									),
									two.at + V.new(
										0,
										case.dl * (two.tall or 1) * (two.press or 1) * (EYES + 0.05),
										0
									),
								}
								all += 1
								for index, pose in { one, two } do
									local tall = (if index == 1 then case.dw else case.dl) * (pose.tall or 1)
									local x, y = Places.see(
										lens.at,
										pose.at + V.new(0, tall * EYES * (pose.press or 1), 0),
										Places.PHONE
									)
									if math.abs(x) > 1 or math.abs(y) > 1 then
										out[index] += 1
									end
								end
								if step > 0 and step * FRAME <= 0.5 then
									local tall, high =
										case.dl * (two.tall or 1) * (two.press or 1), Places.PHONE
									local x, y = Places.see(lens.at, two.at + V.new(0, tall * 0.68, 0), high)
									local _, top =
										Places.see(lens.at, two.at + V.new(0, tall * 0.88, 0), high)
									local wide = case.dw * (one.tall or 1)
									local at, foot = Places.see(lens.at, one.at, high)
									local _, crown = Places.see(
										lens.at,
										one.at + V.new(0, wide * (one.press or 1), 0),
										high
									)
									local r, half = (top - y) / high, (crown - foot) / high * 0.42 -- across, in shares of half the picture
									looks += 1
									large += (top - y) * (if (two.press or 1) < 0.5
										then 1 / (two.press or 1)
										else 1)
									if one.at.Z > two.at.Z + 0.02 * case.dl then
										local across = math.min(x + r, at + half) - math.max(x - r, at - half)
										local down = math.min(top, crown) - math.max(y - (top - y), foot)
										hidden += math.max(0, across) * math.max(0, down) / (4 * r * (top - y))
									end
								end
								lens:Step(FRAME, if row.flies then nil else heads)
							end
							-- And whoever has been anywhere is at home again when it ends: there is no jump in the picture.
							local one, two = row.pose(case, row.long)
							local far =
								math.max((one.at - hw).Magnitude / case.dw, (two.at - hl).Magnitude / case.dl)
							if far > 0.06 or (one.press or 1) < 0.9 or (two.press or 1) < 0.9 then
								table.insert(bad, string.format("%s ends %.2f from home", row.name, far))
							end
							if not row.flies and (hidden / looks > 0.25 or large / looks < 0.075) then
								local text = "%s: mine %d its %d, %d%% of the head is hidden, it is %.2f high"
								table.insert(
									bad,
									string.format(
										text,
										row.name,
										mine,
										its,
										hidden / looks * 100,
										large / looks
									)
								)
							end
							-- Only the catapult throws somebody out of the picture: that is its joke.
							if not row.flies and math.max(out[1], out[2]) / all > 0.1 then
								table.insert(
									bad,
									string.format(
										"%s: mine %d its %d, winner %d%%, loser %d%%",
										row.name,
										mine,
										its,
										out[1] / all * 100,
										out[2] / all * 100
									)
								)
							end
						end
					end
				end
			end)
			expect(c.world.errors).toEqual({}) -- the runner swallows a fault: this case was blind for three hours
			expect(bad).toEqual({})
		end
	)

	it("what stands in the ring steps aside, stays away for the whole fight and comes home", function()
		local c, scripts = client()
		local Stand = c:require(scripts.Stand)
		c.world:Run(function()
			local rows = {}
			for index, at in
				{
					{ 2, -20, 9 },
					{ -14, -38, 20 },
					{ 1, 60, 9 },
					{ 0, -30, 80 },
					{ 70, -30, 9 },
					{ -20, -90, 40 },
					{ 20, -90, 9 },
				}
			do
				rows[index] = { key = "k" .. index, x = at[1], z = at[2], tall = at[3], r = 3 }
			end
			local laid, lawns = {}, {}
			local land = {
				Height = function()
					return 0
				end,
				Things = function()
					return rows
				end,
				Lay = function(_, row, move)
					laid[row.key] = move
				end,
				Roof = function(_, id, room)
					lawns[id] = room
				end,
			}
			local stand = Stand.new({
				Stage = quiet,
				Get = function(_, name)
					return if name == "Land" then land else nil
				end,
			}, { x = 0, z = 0, yaw = 0 })
			local far = Places.deep(2)
			stand:Clear(far)
			stand:Clear(Places.deep(0)) -- nothing comes back for a pair of small ones
			for _ = 1, 40 do
				stand:Step(FRAME)
			end
			for index = 1, 2 do
				local row = rows[index]
				local at = laid[row.key] * V.new(row.x, 0, row.z)
				expect(math.abs(at.X) - row.r > -at.Z * Places.WEDGE * Places.PHONE).toBe(true)
				expect(math.abs(at.Y) < 0.01).toBe(true)
			end
			expect((laid.k4 * V.new(0, 80, -30)).Y < 0).toBe(true) -- too tall to hop: it sinks
			expect(laid.k3).toBe(nil) -- behind the lens, and far to the side: nobody asks them
			expect(laid.k5).toBe(nil)
			expect(laid.k6 ~= nil).toBe(true) -- far behind them, but as high as she is: a sunflower that grins between the two
			expect(laid.k7).toBe(nil)
			expect(stand:Step(FRAME)).toBe(false)
			-- One that is loaded only now stands where it always stood: it is told again.
			local was = laid.k1
			laid.k1 = nil
			for _ = 1, 15 do
				stand:Step(FRAME)
			end
			expect(laid.k1 == was).toBe(true)
			-- One lawn without a tuft, from her feet to beyond the kitten; and it is no roof: the rain goes on.
			local _, lawn = next(lawns)
			expect(math.abs(lawn.z) < lawn.r and math.abs(lawn.z + 6) < lawn.r).toBe(true)
			expect(lawn.high < 0).toBe(true)
			stand:Back()
			expect(next(lawns)).toBe(nil)
			local frames = 0
			while stand:Step(FRAME) do
				frames += 1
				assert(frames < 90, "it never comes home")
			end
			expect(next(laid)).toBe(nil)
			expect(next(stand.room.aside)).toBe(nil)
		end)
	end)

	it("the grass bows in a round about the two, wider when they grow, and rises at the end", function()
		local c, scripts = client()
		local Stand = c:require(scripts.Stand)
		c.world:Run(function()
			local said = {}
			local land = {
				Height = function()
					return 0
				end,
				Things = function()
					return {}
				end,
				Lay = function() end,
				Round = function(_, id, round)
					table.insert(said, { id = id, round = round })
				end,
				Roof = function()
					error("then nothing has to go")
				end,
			}
			local stand = Stand.new({
				Stage = quiet,
				Get = function(_, name)
					return if name == "Land" then land else nil
				end,
			}, { x = 0, z = 0, yaw = 0 })
			stand:Clear(Places.deep(0))
			stand:Clear(Places.deep(3))
			stand:Clear(Places.deep(1)) -- nothing gets up before the end
			expect(#said).toBe(2)
			expect(said[1].id).toBe(said[2].id)
			expect(said[2].round.r > said[1].round.r * 2).toBe(true)
			for _, one in said do -- from the lens to beyond both of them
				expect(math.abs(one.round.z) < one.round.r).toBe(true)
			end
			stand:Back()
			stand:Destroy()
			expect(#said).toBe(3)
			expect(said[3].round).toBeNil()
		end)
	end)

	it("flowers close before the lens keep to the lower edge, wherever it goes, and leave with it", function()
		local c, scripts = client()
		c.world:Run(function()
			local Field = c:require(scripts.Field)
			for _, land in { "toon", "jelly", "plush" } do
				local there = {}
				local kit = {
					Expect = nothing,
					Drop = function(_, thing)
						there[thing] = nil
					end,
					Put = function(_, _, at, o)
						local thing = { at = at, scale = o.scale }
						thing.PivotTo = function(self, to)
							self.at = to
						end
						there[thing] = true
						return thing
					end,
				}
				local eye
				local field = Field.new({ World = { Kit = kit } }, {
					base = CF.identity,
					World = function(_, p)
						return p
					end,
					Eye = function(_, y, z, pitch)
						return CF.new(0, y, z) * CF.Angles(math.rad(pitch), 0, 0)
					end,
					Aspect = function()
						return 2.16
					end,
				}, land, nil)
				for mine = 0, 3 do
					for its = 0, 3 do
						local lens = Places.lens(mine, its)
						eye = CF.new(0, lens.y, lens.z) * CF.Angles(math.rad(lens.pitch), 0, 0)
						for _ = 1, 45 do
							field:Rim(lens, FRAME)
							field:Step(FRAME)
						end
						local count = 0
						for thing in there do
							local p = eye:PointToObjectSpace(thing.at.Position)
							local half = -p.Z * Places.WEDGE
							local top = (p.Y + thing.scale * (if land == "toon" then 3.6 else 3)) / half
							expect(p.Y < -half).toBe(true) -- its foot is never seen
							expect(top > -1 and top < -0.6).toBe(true)
							count += 1
						end
						expect(count).toBe(6)
					end
				end
				field:Back()
				field:Rim(Places.lens(0, 0), FRAME)
				expect(next(there)).toBeNil()
			end
		end)
	end)
end
