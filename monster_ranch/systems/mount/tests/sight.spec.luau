-- The eye behind the body: in the real Toon Meadows nothing ever stands between it and the rider that one cannot see through.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Sight, Solids = t.Shared("Mount", "Sight"), t.Shared("Mount", "Solids")
	local Motion, Config = t.Shared("Mount", "Motion"), t.Shared("Mount", "Config")
	local Ground, Things = t.Shared("Land", "Ground"), t.Shared("Land", "Things")
	local Rules = t.Content("Big")
	local V3, rad = t.Roblox.Vector3.new, math.rad

	local function yes()
		return true
	end
	local function flat()
		return 0
	end

	-- The whole land as the client has it (client/init, put).
	local solids: any
	local function toon(): any
		if solids then
			return solids
		end
		solids = Solids.new()
		for index, row in Things.of("toon") do
			local shape = Solids.Shape(row.recipe)
			if shape then
				local place = Things.place(row, 1)
				local scale = row.scale or 1
				local _, yaw = place:ToOrientation()
				solids:Set(
					row.key or "toon" .. index,
					row.recipe,
					place.X,
					place.Y + shape.foot * scale,
					place.Z,
					yaw,
					scale,
					row
				)
			end
		end
		return solids
	end

	local function height(x: number, z: number): number
		return math.max(Ground.Height(x, z), 0)
	end

	-- Where the eye comes to rest behind a body that stands there: what client/Eye does, without the springs.
	local function rest(
		look: any,
		at: Vector3,
		size: number,
		yaw: number,
		head: Vector3?,
		seats: any?
	): (Vector3, Vector3, any, any)
		look.tall = Rules.SIZES[size + 1].studs
		local rig = Sight.rig(size, if head then 1 else 0, look.tall, head, seats)
		local ahead = V3(-math.sin(yaw), 0, -math.cos(yaw)) * rig.ahead
		local focus = at + V3(0, rig.up, 0) + ahead
		local lift = Sight.rise(look, rig, focus, yaw, 0, 0)
		local from = Sight.from(rig, focus, yaw, rad(lift), look.height)
		local share, see = Sight.clear(look, focus, from)
		return focus, focus:Lerp(from, share), see, rig
	end

	-- Asked in another way than Sight does it: point by point, is it inside of something?
	local function inside(thing: any, p: Vector3): boolean
		local dx, dz = (p.X - thing.x) / thing.scale, (p.Z - thing.z) / thing.scale
		local lx, lz = thing.c * dx - thing.s * dz, thing.s * dx + thing.c * dz
		local y = (p.Y - thing.y) / thing.scale
		for _, row in thing.shape.rows do
			if y > row[1] and y < row[2] then
				local u, v = (lx - row[3]) / row[5], (lz - row[4]) / row[6]
				if if row[7] == 1 then u * u + v * v < 1 else math.abs(u) < 1 and math.abs(v) < 1 then
					return true
				end
			end
		end
		return false
	end

	describe("Sight", function()
		it("with a slope at her back the eye comes nearer and does not look down at the ground", function()
			for size = 0, 3 do
				local tall = Rules.SIZES[size + 1].studs
				local rig = Sight.rig(size, 0, tall, nil, nil)
				local focus = V3(0, rig.up, 0)
				local function flat(): number
					return 0
				end
				expect(Sight.nearer(rig, focus, 0, 0, flat)).toBe(1)
				-- fifty degrees up, from a little behind her
				local function slope(_, z: number): number
					return math.max(0, z - tall * 0.5) * 1.2
				end
				local near = Sight.nearer(rig, focus, 0, 0, slope)
				local function down(k: number): number
					local way = Sight.from(rig, focus, 0, 0, slope, k) - focus
					return math.deg(math.atan2(way.Y, way.Z))
				end
				if down(1) > 40 then
					expect(near < 1 and near > 0.35).toBe(true)
					expect(down(near) < down(1) - 6).toBe(true)
				end
				-- a step more or less changes little: nothing jumps
				local last = near
				for i = 1, 40 do
					focus = V3(0, rig.up, -i * tall * 0.02)
					local now = Sight.nearer(rig, focus, 0, 0, slope)
					expect(math.abs(now - last) < 0.2).toBe(true)
					last = now
				end
				-- a wall right behind her: nearer helps nothing, so it stays where it was
				local wall = Sight.nearer(rig, V3(0, rig.up, 0), 0, 0, function(_, z: number): number
					return if z > 0.5 then tall * 9 else 0
				end)
				expect(wall).toBe(1)
			end
		end)

		it(
			"twenty places in Toon Meadows, four sizes, four ways to look: nothing between eye and rider",
			function()
				local land = toon()
				-- close to what is large: there it goes wrong
				local tall, places = {}, {}
				for _, thing in land.things do
					if thing.tall > 14 and not thing.soft then
						table.insert(tall, thing)
					end
				end
				table.sort(tall, function(a, b)
					return a.id < b.id
				end)
				for i = 1, 14 do
					local thing = tall[1 + (i * 37) % #tall]
					table.insert(
						places,
						{ thing.x + math.cos(i) * (thing.wide + 3), thing.z + math.sin(i) * (thing.wide + 3) }
					)
				end
				-- at the flank of the dog, under his chin, by the tail, at the lake, where one begins
				for _, at in
					{ { -175, 60 }, { 0, -160 }, { 160, 120 }, { -90, 250 }, { 60, 40 }, Config.START }
				do
					table.insert(places, at)
				end
				expect(#places).toBe(20)
				local wrong, pulled, looked = {}, 0, 0
				for i, at in places do
					for size = 0, 3 do
						local me = Motion.new(at[1], height(at[1], at[2]), at[2], 0, size)
						local x, z = land:Push(
							me.x,
							me.z,
							Config.FEEL[size + 1].wide * me.tall,
							me.y + 1,
							me.y + me.tall,
							me.tall
						)
						local feet = V3(x, height(x, z), z)
						for turn = 0, 3 do
							local look = { solids = land, height = height, bodies = {}, through = yes }
							local focus, eye, see, rig = rest(look, feet, size, turn * math.pi / 2)
							local name =
								string.format("place %d (%.0f, %.0f) size %d turn %d", i, x, z, size, turn)
							local way = eye - focus
							looked += 1
							pulled += if way.Magnitude < rig.far * 0.4 then 1 else 0
							for step = 0, 60 do
								local p = focus + way * (step / 60)
								if p.Y < height(p.X, p.Z) - 0.05 then
									table.insert(wrong, name .. ": the ground")
									break
								end
								local hit = nil
								land:Near(p.X, p.Z, 0, function(thing)
									if not thing.soft and not see[thing] and inside(thing, p) then
										hit = thing
									end
								end)
								if hit then
									table.insert(wrong, name .. ": " .. hit.recipe)
									break
								end
							end
						end
					end
				end
				expect(wrong).toEqual({})
				-- and it does not sit on her neck all the time
				if pulled > looked * 0.1 then
					error(pulled .. " of " .. looked .. " times the eye is too close")
				end
			end
		)

		it(
			"before a house that cannot be seen through the eye comes forward; a thin pole is seen through",
			function()
				local land = Solids.new()
				local house = land:Set("house", "toon/cottage", 0, 0, 30, 0, 1.6, {})
				local pole = land:Set("pole", "toon/cottage", 0, 0, 50, 0, 0.3, {})
				local look = { solids = land, height = flat, tall = 8, bodies = {}, through = yes }
				local focus = V3(0, 6, 0)
				look.through = function(thing)
					return thing ~= house
				end
				local share, see = Sight.clear(look, focus, V3(0, 8, 60))
				expect(share > 0.2 and share < 18 / 60).toBe(true)
				expect(see[house]).toBe(nil)
				expect(see[pole]).toBe(nil) -- behind the eye now: nothing to see through
				land:Drop("house")
				share, see = Sight.clear(look, focus, V3(0, 5, 60))
				expect(share).toBe(1)
				expect(see[pole]).toBe(true)
			end
		)

		it(
			"somebody beside her becomes a hill: the eye is out before the fur is there, and never inside anybody",
			function()
				local look = { solids = Solids.new(), height = flat, tall = 2, bodies = {}, through = yes }
				for size = 0, 3 do
					local tall = Rules.SIZES[size + 1].studs
					for turn = 0, 7 do
						for _, gap in { 6, 20, 48 } do
							local hill = {
								x = gap + tall * 0.3,
								z = 5,
								r = 44,
								low = if tall < 32 then 27 else 0,
								high = 96,
								large = tall < 60,
							}
							look.bodies = { hill }
							local _, eye = rest(look, V3(0, 0, 0), size, turn * math.pi / 4)
							local far = math.sqrt((eye.X - hill.x) ^ 2 + (eye.Z - hill.z) ^ 2)
							if far < hill.r - 0.1 and eye.Y > hill.low + 0.1 and eye.Y < hill.high - 0.1 then
								error(
									string.format(
										"size %d turn %d gap %d: inside, %s",
										size,
										turn,
										gap,
										tostring(eye)
									)
								)
							end
						end
					end
				end
			end
		)

		it(
			"a house and a hill that run: the hero whole and a sixth high, the horizon over him, and the way back out",
			function()
				local Seats = t.Shared("Mount", "Seats")
				local lines = { plain = Config.NEAR }
				for id, row in Seats do
					lines[id] = row
				end
				for id, row in lines do
					for size = 2, 3 do
						if not row[size] then
							continue
						end
						local tall = Rules.SIZES[size + 1].studs
						local high = if size == 3 then 5.4 else 4.3 -- he stands on a hill and sits on a house
						local head = V3(0, tall * 0.95, -tall * 0.35)
						local look =
							{ solids = Solids.new(), height = flat, tall = tall, bodies = {}, through = yes }
						local _, eye, _, rig = rest(look, V3(0, 0, 0), size, 0, head, row)
						local half = math.tan(rad(rig.fov / 2))
						-- how far down from the top of the picture something is that high over his feet
						local function down(over: number): number
							local angle = math.deg(math.atan2(eye.Y - head.Y - over, eye.Z - head.Z))
							return 0.5 + math.tan(rad(angle - rig.pitch)) / half / 2
						end
						local feet, crown = down(0), down(high)
						local horizon = 0.5 + math.tan(rad(-rig.pitch)) / half / 2
						if
							feet - crown < 0.07
							or feet - crown > 0.24
							or feet > 0.97
							or crown < 0.4
							or horizon < 0.08
							or horizon > crown
						then
							error(
								string.format(
									"%s %d: head at %.2f, feet at %.2f, horizon at %.2f of the picture",
									id,
									size,
									crown,
									feet,
									horizon
								)
							)
						end
						local wide = Sight.rig(size, 0, tall, head, row)
						expect(wide.far).toBe(Config.EYE[size + 1].far)
						expect(wide.ahead).toBe(0)
						-- on the way there is no jump
						local before = wide.far
						for near = 0.05, 1, 0.05 do
							local now = Sight.rig(size, near, tall, head, row).far
							expect(now <= before * 1.001 and now > before * 0.88).toBe(true)
							before = now
						end
					end
				end
			end
		)

		it(
			"follows a thumb held to the side a little and then stays, and a real curve all the way",
			function()
				for _, side in { 0.6, 1.2, math.pi / 2, 2.2 } do
					local chase, yaw, turned, most = {}, 0, 0, 0
					for _ = 1, 60 * 40 do -- forty seconds; her course is always as far to the side of the picture
						local now = Sight.follow(chase, yaw, yaw + side, 1, 1 / 60)
						local step = (now - yaw + math.pi) % (2 * math.pi) - math.pi
						turned += step
						most = math.max(most, math.abs(step) * 60)
						yaw = now
					end
					expect(turned > 0.5).toBe(true)
					expect(turned < Config.CHASE * 1.05).toBe(true)
					expect(most <= Config.BEHIND + 0.01).toBe(true)
				end
				for _, course in { 0.8, -1.5, 2.6 } do -- she runs that way in the world
					local chase, yaw = {}, 0
					for _ = 1, 60 * 6 do
						yaw = Sight.follow(chase, yaw, course, 1, 1 / 60)
					end
					expect(math.abs(yaw - course) < 0.2).toBe(true)
				end
			end
		)

		it("on the dog the eye is never between his skin and his black line", function()
			local Ink, Dog = t.Shared("Mount", "Ink"), t.Shared("Land", "Dog")
			local Guard = t.Core("client", "Stage.Guard")
			local function height(x: number, z: number): number
				return Ground.Height(x, z)
			end
			local worst = math.huge
			for size = 0, 1 do
				local tall, far = Rules.SIZES[size + 1].studs, Config.EYE[size + 1].far
				for i = 1, 24 do
					local x, z, a = Dog.line(0.04 + i / 27)
					local state = {}
					for step = -40, 40 do -- across him, from the grass on one side to the grass on the other
						local px, pz = x + math.cos(a) * step, z + math.sin(a) * step
						local subject = V3(px, height(px, pz) + tall * 0.6, pz)
						local back = V3(math.cos(a + i), 0.12, math.sin(a + i)).Unit * far
						local shot =
							{ subject = subject, size = tall, film = false, things = false, bodies = false }
						local eye
						for _ = 1, 3 do
							eye = Guard.step(
								state,
								{ height = height, ink = Ink },
								shot,
								t.Roblox.CFrame.new(subject + back),
								65,
								1 / 60
							).Position
						end
						for dx = -1.5, 1.5, 0.5 do
							for dz = -1.5, 1.5, 0.5 do
								local top = Dog.top(eye.X + dx, eye.Z + dz)
								if top then
									worst = math.min(worst, V3(dx, eye.Y - top, dz).Magnitude)
								end
							end
						end
					end
				end
			end
			expect(worst > 1.2).toBe(true) -- his line is 1.5 thick at his sides, 0.8 on his back
		end)
	end)
end
