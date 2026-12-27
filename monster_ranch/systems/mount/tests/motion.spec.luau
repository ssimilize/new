-- The body as numbers: how it runs, jumps, changes and never gets stuck. No server, no client: milliseconds.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Motion, Solids = t.Shared("Mount", "Motion"), t.Shared("Mount", "Solids")
	local Shapes, Config = t.Shared("Mount", "Shapes"), t.Shared("Mount", "Config")
	local Rules, Rng = t.Content("Big"), t.Package("Rng")

	local DT = 1 / 60
	local GO, STAY = { x = 0, z = -1, hold = false }, { x = 0, z = 0, hold = false }

	-- A flat meadow with things on it: { recipe, x, z, scale?, yaw? }
	local function meadow(things: { any }): (any, any)
		local solids = Solids.new()
		for i, row in things do
			solids:Set("t" .. i, row[1], row[2], 0, row[3], row[5] or 0, row[4] or 1, {})
		end
		return {
			ground = function()
				return 0
			end,
			floor = function(...)
				return solids:Floor(...)
			end,
			push = function(...)
				return solids:Push(...)
			end,
			roof = function(...)
				return solids:Roof(...)
			end,
		},
			solids
	end

	local function run(me, world, input, seconds: number, each: ((any, any) -> any)?): number
		for i = 1, math.floor(seconds / DT + 0.5) do
			local did = Motion.step(me, input, DT, world)
			if each and each(me, did) then
				return i * DT
			end
		end
		return seconds
	end
	local function jump(me, world, hold: boolean?)
		Motion.step(me, { x = 0, z = 0, press = true, hold = hold ~= false }, DT, world)
	end

	describe("Motion", function()
		it("up a ledge the eye sees her go softly, and a slope, a jump and a journey as they are", function()
			for size = 1, 3 do
				local me = Motion.new(0, 0, 0, 0, size)
				local high = Config.FEEL[size + 1].step * 0.9
				local world = meadow({})
				world.ground = function(_, z)
					return if z < -30 then high else 0
				end
				local most, was = 0, 0
				for _ = 1, 240 do
					Motion.step(me, GO, DT, world)
					local y = Motion.seen(me, DT)
					most, was = math.max(most, math.abs(y - was)), y
				end
				expect(me.y).toBe(high)
				expect(math.abs(was - high) < 0.01 * high).toBe(true)
				expect(most < high * 0.3).toBe(true) -- all of it in one picture before
			end
			local me = Motion.new(0, 0, 0, 0, 1)
			local world = meadow({})
			world.ground = function(_, z)
				return -z * 0.3
			end
			for i = 1, 120 do
				Motion.step(me, GO, DT, world)
				expect(math.abs(Motion.seen(me, DT) - me.y) < (if i > 60 then 0.05 else 1.2)).toBe(true)
			end
			Motion.step(me, { x = 0, z = -1, press = true, hold = true }, DT, world)
			for _ = 1, 10 do
				Motion.step(me, GO, DT, world)
				expect(math.abs(Motion.seen(me, DT) - me.y) < 0.05).toBe(true)
			end
			me.y += 200
			expect(math.abs(Motion.seen(me, DT) - me.y) < 0.001).toBe(true)
		end)

		it("whatever length a frame has, also none at all, she stays a body and is as fast", function()
			local world = meadow({ { "toon/cottage", 0, -60 }, { "toon/decor_bouncer", 6, -20 } })
			local lengths = { 0, 1e-9, 1 / 240, 1 / 60, 1 / 25, 0.1, 0.4 }
			for size = 0, 3 do
				local me = Motion.new(0, 0, 0, 0, size)
				for i = 1, 400 do
					local input = { x = 0.3, z = -1, press = i % 37 == 0, hold = i % 3 == 0 }
					Motion.step(me, input, lengths[i % #lengths + 1], world)
					if i % 90 == 0 then
						Motion.resize(me, (size + i // 90) % 4)
					end
					for key, value in me do
						if type(value) == "number" and (value ~= value or math.abs(value) > 1e7) then
							error(string.format("size %d, frame %d: %s is %s", size, i, key, tostring(value)))
						end
					end
				end
				local far = {}
				for _, dt in { 1 / 60, 1 / 40 } do -- 1/40: the slices of a frame at 10 a second
					local one, flat = Motion.new(0, 0, 0, 0, size), meadow({})
					for _ = 1, math.floor(3 / dt + 0.5) do
						Motion.step(one, GO, dt, flat)
					end
					table.insert(far, -one.z)
				end
				expect(math.abs(far[1] / far[2] - 1) < 0.05).toBe(true)
			end
		end)

		it(
			"on a cord she gets no further than it reaches, on the ground and in the air, and swings along",
			function()
				local world = meadow({})
				local cord = { x = 0, z = 0, far = 24 }
				for size = 0, 1 do
					local me = Motion.new(0, 0, 0, 0, size)
					local input = { x = 0.6, z = -0.8, hold = true }
					local most, round = 0, 0
					for i = 1, 240 do
						input.press = i % 50 == 10
						Motion.step(me, input, DT, world)
						Motion.leash(me, cord)
						most = math.max(most, math.sqrt(me.x * me.x + me.z * me.z))
						if i > 120 then -- then she only runs sideways: along the cord, not on the spot
							input.x, input.z = -me.z / cord.far, me.x / cord.far
							round += Motion.speed(me) * DT
						end
					end
					expect(most < cord.far + 0.01).toBe(true)
					expect(round > 20).toBe(true)
				end
			end
		)

		it("answers in the first frame, and each size is another animal", function()
			local world = meadow({})
			for size = 0, 3 do
				local me = Motion.new(0, 0, 0, 0, size)
				Motion.step(me, GO, DT, world)
				expect(me.z < 0).toBe(true)
				run(me, world, GO, 2)
				expect(math.abs(Motion.speed(me) - Rules.SIZES[size + 1].speed) < 0.5).toBe(true)
				jump(me, world)
				expect(me.vy > 0).toBe(true)
				run(me, world, { x = 0, z = 0, hold = true }, 4, function(now)
					return not now.air
				end)
				-- half the own height at least; a kitten more than twice its own
				expect(me.peak > Rules.SIZES[size + 1].studs * (if size == 0 then 2 else 0.6)).toBe(true)
				expect(me.y).toBe(0)
			end
		end)

		it(
			"rubbing to and fro stays in its place, in every size, also with a thumb that is not exact",
			function()
				for size = 0, 3 do
					for _, every in { 0.25, 0.5 } do
						for _, slant in { 0, 0.1 } do
							local me, world, aside = Motion.new(0, 0, 0, 0, size), meadow({}), 0
							for i = 1, 300 do
								local way = if (i * DT) // every % 2 == 0 then -1 else 1
								Motion.step(me, { x = slant * way, z = way, hold = false }, DT, world)
								aside = math.max(aside, math.abs(me.x))
							end
							if aside > 4 + 40 * slant then
								error(
									string.format(
										"size %d every %.2f s: %.0f studs aside",
										size,
										every,
										aside
									)
								)
							end
						end
					end
				end
				-- and whoever turns round is off the other way soon
				for number, most in { 0.3, 0.75, 0.9, 1.1 } do
					local size = number - 1
					local me, world = Motion.new(0, 0, 0, 0, size), meadow({})
					run(me, world, GO, 2)
					local took = run(me, world, { x = 0, z = 1, hold = false }, 3, function(now)
						return now.vz > Rules.SIZES[size + 1].speed * 0.5
					end)
					if took > most then
						error(string.format("size %d takes %.2f s to turn round", size, took))
					end
				end
			end
		)

		it(
			"a game may make her heavy: a share of the speed of her size, and all of it again afterwards",
			function()
				for size = 0, 3 do
					local world = meadow({})
					local me = Motion.new(0, 0, 0, 0, size)
					me.pace = 0.4
					run(me, world, GO, 3)
					expect(math.abs(Motion.speed(me) / Rules.SIZES[size + 1].speed - 0.4) < 0.02).toBe(true)
					me.pace = 1
					run(me, world, GO, 3)
					expect(math.abs(Motion.speed(me) / Rules.SIZES[size + 1].speed - 1) < 0.02).toBe(true)
				end
			end
		)

		it("keeps its speed when it changes: a horse that becomes a kitten is a rocket", function()
			local world = meadow({})
			local me = Motion.new(0, 0, 0, 0, 1)
			run(me, world, GO, 2)
			Motion.resize(me, 0)
			run(me, world, GO, 0.3)
			expect(Motion.speed(me) > 40).toBe(true)
			run(me, world, GO, 4)
			expect(math.abs(Motion.speed(me) - 20) < 1).toBe(true)
		end)

		it("grows in the air and comes down with a slam, shrinks in the air and is high up", function()
			local world = meadow({})
			local me = Motion.new(0, 60, 0, 0, 0)
			me.air = true
			run(me, world, STAY, 0.1)
			Motion.resize(me, 2)
			local force, slam
			local long = run(me, world, STAY, 2, function(_, did)
				for _, what in did do
					if what[1] == "land" then
						force, slam = what[2], what[4]
						return true
					end
				end
				return false
			end)
			expect(slam).toBe(true)
			expect(force > 0.8).toBe(true)
			expect(long < 0.5).toBe(true)

			me = Motion.new(0, 0, 0, 0, 3)
			jump(me, world)
			run(me, world, { x = 0, z = 0, hold = true }, 3, function(now)
				return now.vy <= 0
			end)
			Motion.resize(me, 0)
			run(me, world, STAY, 0.5)
			expect(me.y > 110).toBe(true)
		end)

		it("who gets light on a thing that bends is thrown, further the more she has lost", function()
			local world = meadow({ { "toon/decor_bouncer", 0, 0, 4 } })
			local function high(from: number, to: number): number
				local me = Motion.new(0, 30, 0, 0, from)
				me.air = true
				-- a hill or a house does not stand on it, so a horse is the heaviest one here
				run(me, world, STAY, 6, function(now)
					return not now.air
				end)
				expect(me.on ~= nil).toBe(true)
				expect(Motion.resize(me, to)).toBe(true)
				run(me, world, STAY, 3, function(now)
					return now.vy <= 0
				end)
				return me.peak
			end
			expect(high(1, 0) > 20).toBe(true)
			-- on plain ground nothing throws her
			local me = Motion.new(100, 0, 0, 0, 1)
			run(me, world, STAY, 0.1)
			expect(Motion.resize(me, 0)).toBe(false)
			expect(me.air).toBe(false)
		end)

		it("a heavy friend comes down beside her, and she hops; a light one does nothing", function()
			local me = Motion.new(0, 0, 0, 0, 0)
			expect(Motion.shaken(me, 0, 1, 1)).toBe(false)
			expect(Motion.shaken(me, 3, 200, 1)).toBe(false)
			expect(Motion.shaken(me, 3, 40, 1)).toBe(true)
			expect(me.air and me.vy > 30).toBe(true)
			expect(Motion.shaken(me, 3, 40, 1)).toBe(false) -- in the air one feels nothing of it
		end)

		it("a room under the land is dry: its floor carries her at -240", function()
			local world = meadow({})
			world.inside = true
			world.ground = function()
				return -1e4
			end
			world.floor = function(_, _, top)
				return if top >= -240 then -240 else nil, nil
			end
			local me = Motion.new(0, -236, 0, 0, 0)
			me.air = true
			run(me, world, STAY, 1)
			expect(me.y).toBe(-240)
			expect(me.swim).toBe(0)
			expect(me.air).toBe(false)
		end)

		it(
			"water stands as high as the land says: when it goes away she walks on the ground of the bay",
			function()
				local world = meadow({})
				local tide = 0
				world.ground = function()
					return -6
				end
				world.water = function()
					return tide
				end
				for size = 0, 3 do
					local me = Motion.new(0, 0, 0, 0, size)
					tide = 0
					run(me, world, GO, 1)
					expect(me.swim > 0.1).toBe(true)
					expect(me.y >= -6 and me.y < 0).toBe(true)
					tide = -6
					run(me, world, GO, 2)
					expect(me.swim).toBe(0)
					expect(math.abs(me.y + 6) < 0.01).toBe(true)
				end
			end
		)

		it(
			"jumps up through a leaf and lands on it; under a table her head stops her, and she is not pushed aside",
			function()
				local world, solids = meadow({ { "toon/leaf", 0, -10, 1 } })
				local leaf = solids:Get("t1")
				solids:Set("t1", "toon/leaf", 0, 6, -10, 0, 1, {})
				local top = solids:Floor(0, -10, 100, 2)
				local me = Motion.new(0, 0, -10, 0, 1)
				local x, z = me.x, me.z
				Motion.fling(me, 90)
				run(me, world, STAY, 5)
				expect(leaf ~= nil and top > 6).toBe(true)
				expect({ math.floor(me.x + 0.5), math.floor(me.z + 0.5) }).toEqual({ x, z })
				expect(math.abs(me.y - top) < 0.01).toBe(true)
				-- a roof of a thing that is no leaf
				local under = meadow({})
				under.roof = function()
					return 10
				end
				under.push = function(px: number, pz: number, _, _, high: number)
					if high > 10 then
						return px + 9, pz, { id = "table", recipe = "table" }, 9
					end
					return px, pz, nil, 0
				end
				me = Motion.new(0, 0, 0, 0, 0)
				run(me, under, { x = 0, z = 0, press = true, hold = true }, 2)
				expect(math.abs(me.x) < 0.01).toBe(true)
			end
		)

		it("along a wall the thumb wins: she never goes on sliding the wrong way", function()
			-- an endless wall at z -10; she comes along it to the right and wants a little to the left, mostly into it
			local world = meadow({})
			world.push = function(x: number, z: number, r: number): (number, number, any, number)
				local far = -10 + r - z
				if far > 0 then
					return x, -10 + r, { id = "wall", recipe = "wall" }, far
				end
				return x, z, nil, 0
			end
			for size = 0, 3 do
				for _, degrees in { 60, 85 } do
					local r = Config.FEEL[size + 1].wide * Rules.SIZES[size + 1].studs
					local me = Motion.new(0, 0, -10 + r, 0, size)
					me.vx = Rules.SIZES[size + 1].speed
					local off = math.rad(degrees)
					run(me, world, { x = -math.cos(off), z = -math.sin(off), hold = false }, 3)
					expect(me.vx < 0).toBe(true)
					expect(math.abs(me.z - (-10 + r)) < 0.01).toBe(true)
				end
			end
			-- and away from it she goes at once
			local me = Motion.new(0, 0, -9, 0, 0)
			run(me, world, GO, 1)
			run(me, world, { x = 0, z = 1, hold = false }, 1)
			expect(me.z > 0).toBe(true)
		end)

		it(
			"runs she straight at something no larger than herself, she goes round it: nobody stands at a tree under her chin",
			function()
				local worst, still = 0, 0
				for _, row in
					{ { "toon/decor_tree", 2, 2 }, { "toon/cottage", 1, 2 }, { "toon/decor_tree", 1, 1 } }
				do
					local world, solids = meadow({ { row[1], 0, 0, row[2] } })
					local reach = solids:Get("t1").wide + 14
					for turn = 0, 345, 15 do
						local fx, fz = math.sin(math.rad(turn)), math.cos(math.rad(turn))
						local me = Motion.new(-fx * reach, 0, -fz * reach, math.atan2(-fx, -fz), row[3])
						worst = math.max(
							worst,
							run(me, world, { x = fx, z = fz, hold = false }, 5, function()
								return me.x * fx + me.z * fz > reach
							end)
						)
					end
				end
				expect(worst < 3.5).toBe(true)
				-- What is really large stays a wall: a kitten that leans on a cottage stands there.
				local world = meadow({ { "toon/cottage", 0, -30 } })
				local me = Motion.new(0, 0, 0, 0, 0)
				run(me, world, GO, 3)
				still = me.x
				run(me, world, GO, 1)
				expect(me.side).toBe(0)
				expect(math.abs(me.x - still) < 2).toBe(true)
			end
		)

		it("bounces on a mushroom, higher with the jump held", function()
			local world = meadow({ { "toon/decor_bouncer", 0, 0 } })
			local function high(hold: boolean): number
				local me = Motion.new(0, 9, 0, 0, 0)
				me.air = true
				local bounced = false
				run(me, world, { x = 0, z = 0, hold = hold }, 2, function(_, did)
					for _, what in did do
						bounced = bounced or what[1] == "bounce"
					end
					return bounced
				end)
				expect(bounced).toBe(true)
				run(me, world, { x = 0, z = 0, hold = hold }, 2, function(now)
					return now.vy <= 0
				end)
				return me.y
			end
			local low, far = high(false), high(true)
			expect(low > 6).toBe(true)
			expect(far > low + 2).toBe(true)
		end)
	end)

	-- Each of the nine, as the page of the stuffs says it.
	describe("Laws", function()
		local Stuffs = t.Content("Stuffs")
		local function of(stuff: string, x: number, y: number, z: number, size: number): any
			local me = Motion.new(x, y, z, 0, size)
			me.law = Stuffs.ById[stuff].move
			return me
		end
		-- A high plain that ends at z 0; far below it goes on.
		local function edge(): any
			local world = meadow({})
			world.ground = function(_, z)
				return if z > 0 then 60 else 0
			end
			return world
		end
		local function names(did: { any }, into: { [string]: boolean })
			for _, what in did do
				into[what[1]] = true
			end
			return false
		end

		it("ink runs on over an edge for two seconds, then looks down", function()
			local world, seen = edge(), {}
			local me = of("ink", 0, 60, 30, 1)
			run(me, world, GO, 1.6, function(_, did)
				return names(did, seen)
			end)
			expect(seen.runs).toBe(true)
			expect(me.y).toBe(60)
			expect(me.z < -20).toBe(true)
			run(me, world, GO, 3, function(_, did)
				return names(did, seen)
			end)
			expect(seen.looks).toBe(true)
			expect(me.y).toBe(0)
			-- who stops on the air has noticed
			me = of("ink", 0, 60, 30, 1)
			run(me, world, GO, 1)
			run(me, world, STAY, 1)
			expect(me.y < 30).toBe(true)
			-- moon does not do that
			me = of("moon", 0, 60, 30, 1)
			run(me, world, GO, 1)
			expect(me.y < 59).toBe(true)
		end)

		it("jelly comes back up, more with the jump held, and lies still in the end", function()
			local world = meadow({})
			local function second(hold: boolean): number
				local me = of("jelly", 0, 50, 0, 1)
				me.air = true
				local input = { x = 0, z = 0, hold = hold }
				run(me, world, input, 3, function(now)
					return now.vy > 0
				end)
				run(me, world, input, 3, function(now)
					return now.vy <= 0
				end)
				return me.y
			end
			local low, high = second(false), second(true)
			expect(low > 5).toBe(true)
			expect(high > low * 1.7).toBe(true)
			local me = of("jelly", 0, 50, 0, 1)
			me.air = true
			run(me, world, STAY, 8)
			expect(me.air).toBe(false)
		end)

		it("clay goes flat through a gap where nobody else gets through", function()
			local row = { { "toon/cottage", -13, -30 }, { "toon/cottage", 13, -30 } }
			local world, solids = meadow(row)
			local other = of("ink", 0, 0, 0, 1)
			-- as wide a gap as is left between two houses that nearly touch
			local x, z = 0, -30
			local _, _, blocked = solids:Push(x, z, Config.FEEL[2].wide * 8, 3, 7, 8)
			if blocked then
				run(other, world, GO, 2)
				expect(other.z > -30).toBe(true)
			end
			local me = of("clay", 0, 0, 0, 1)
			local flat = false
			run(me, world, GO, 2, function(now)
				flat = flat or now.flat > 0.5
				return false
			end)
			expect(me.z < -45).toBe(true)
			expect(flat or not blocked).toBe(true)
			expect(me.flat < 0.01).toBe(true)
		end)

		it("plush gets over whatever has eaves or an edge wider than its top, from every side", function()
			for _, recipe in
				{
					"toon/cottage",
					"toon/cottage_home",
					"toon/engine",
					"toon/gate_far",
					"toon/bridge",
					"toon/decor_gong",
				}
			do
				for size = 0, 1 do
					for side = 0, 3 do
						local dx, dz = math.sin(side * math.pi / 2), math.cos(side * math.pi / 2)
						local world, solids = meadow({ { recipe, 0, 0 } })
						local far = solids:Get("t1").wide * 1.4 + 6
						local me = of("plush", -dx * far, -dz * far, 0, size)
						local took = run(me, world, { x = dx, z = dz, hold = false }, 12, function(now)
							return now.x * dx + now.z * dz > far
						end)
						if took >= 12 and me.peak < solids:Get("t1").tall * 0.8 then
							error(
								string.format("%s, size %d, side %d: hangs at %.1f", recipe, size, side, me.y)
							)
						end
					end
				end
			end
		end)

		it("plush walks up a wall and over its top", function()
			local world, solids = meadow({ { "toon/cottage", 0, -40 } })
			local me, seen = of("plush", 0, 0, 0, 0), {}
			run(me, world, GO, 4, function(_, did)
				return names(did, seen)
			end)
			expect(seen.climbs).toBe(true)
			local top = solids:Floor(0, -40, 100, 2)
			expect(me.peak > top * 0.5 or me.y > top * 0.5 or me.z < -50).toBe(true)
			local ink = of("ink", 0, 0, 0, 0)
			run(ink, world, GO, 4)
			expect(ink.peak < 5).toBe(true)
		end)

		it("plush gets over the top in every size: nobody hangs under the edge for ever", function()
			-- a long wall of the dreams, 5 thick and 30 high (the hill has one of 120)
			for size = 0, 3 do
				local top = if size == 3 then 120 else 30
				local world = {
					ground = function(_, z)
						return if z < -20 and z > -25 then top else 0
					end,
					floor = function()
						return nil
					end,
					push = function(x, z, r, low)
						if top > low and z - r < -20 and z + r > -25 then
							return x, -20 + r, true, 1
						end
						return x, z, nil, 0
					end,
					roof = function()
						return math.huge
					end,
				}
				local me = of("plush", 0, 0, 10, size)
				local over = false
				run(me, world, GO, 14, function(now)
					over = over or now.z < -20 and now.y >= top
					return over
				end)
				expect({ size, over }).toEqual({ size, true })
			end
		end)

		it(
			"size is the elevator of whoever glides: big floats, small dives and gets fast, nobody slams",
			function()
				local world = meadow({})
				local me = of("foil", 0, 900, 0, 0)
				me.air = true
				local GLIDE = { x = 0, z = -1, hold = true }
				run(me, world, GLIDE, 2.5)
				expect(me.glides).toBe(true)
				expect({ me.vy < -40, Motion.speed(me) > 55 }).toEqual({ true, true })
				Motion.resize(me, 3)
				expect(me.slam).toBe(false)
				run(me, world, GLIDE, 1)
				expect({ me.glides, me.vy > -16 }).toEqual({ true, true })
				local high = me.y
				run(me, world, GLIDE, 4)
				expect(math.abs(high - me.y - 56) < 4).toBe(true)
				Motion.resize(me, 1)
				run(me, world, GLIDE, 1)
				expect(math.abs(me.vy + 30) < 2).toBe(true)
				-- who lets go of the sail and grows comes down like everybody else
				run(me, world, GO, 0.1)
				Motion.resize(me, 2)
				expect(me.slam).toBe(true)
			end
		)

		it("foil helps over a brook too: a horse jumps clearly further with it", function()
			local world = meadow({})
			local function far(stuff: string): number
				local me = of(stuff, 0, 0, 0, 1)
				run(me, world, GO, 2)
				local from = me.z
				Motion.step(me, { x = 0, z = -1, press = true, hold = true }, DT, world)
				run(me, world, { x = 0, z = -1, hold = true }, 6, function(now)
					return not now.air
				end)
				return from - me.z
			end
			expect(far("foil") > far("clay") + 9).toBe(true)
		end)

		it("foil sinks slowly while the jump is held, and goes far", function()
			local world = edge()
			local function far(stuff: string): number
				local me = of(stuff, 0, 60, 4, 1)
				jump(me, world)
				run(me, world, { x = 0, z = -1, hold = true }, 12, function(now)
					return not now.air and now.y == 0
				end)
				return -me.z
			end
			expect(far("foil") > far("plush") + 25).toBe(true)
		end)

		it("paint is fast on its own trail only, moon jumps three times as high", function()
			local world = meadow({})
			world.trail = function(_, z)
				return z > -100
			end
			local me = of("paint", 0, 0, 0, 0)
			run(me, world, GO, 1)
			expect(Motion.speed(me) > 40).toBe(true)
			run(me, world, GO, 6)
			expect(Motion.speed(me) < 21).toBe(true)
			local function high(stuff: string): number
				local one = of(stuff, 0, 0, 0, 1)
				jump(one, world)
				run(one, world, { x = 0, z = 0, hold = true }, 4, function(now)
					return now.vy <= 0
				end)
				return one.y
			end
			local share = high("moon") / high("plush")
			expect(share > 2.7 and share < 3.3).toBe(true)
		end)
	end)

	describe("Solids", function()
		it("a house is a wall for a horse, a floor for who falls on it, and nothing for a hill", function()
			local world, solids = meadow({ { "toon/cottage", 0, -40, 1.1 } })
			local me = Motion.new(0, 0, 0, 0, 1)
			run(me, world, GO, 1.5)
			expect(me.z > -40).toBe(true) -- it stands before the door, or slid past it
			local top = solids:Floor(0, -40, 100, 8)
			expect(top > 20).toBe(true)
			me = Motion.new(0, 60, -40, 0, 1)
			me.air = true
			run(me, world, STAY, 1.5)
			expect(me.y > 15).toBe(true)
			me = Motion.new(0, 0, 0, 0, 3)
			run(me, world, GO, 3)
			expect(me.z < -90).toBe(true)
			expect(math.abs(me.x) < 0.01).toBe(true)
		end)

		it(
			"nobody runs through a large wild one: she slides round its feet, and never hangs on them",
			function()
				for of = 2, 3 do -- a house and a hill, asleep right in her way
					local studs = Rules.SIZES[of + 1].studs
					local one = { x = 0, z = -80, r = 0.38 * studs, top = 0.8 * studs }
					for size = 0, 3 do
						local world = meadow({})
						world.push = function(x, z, r, low, _, tall)
							local nx, nz = Solids.Aside({ one }, x, z, r, tall, low)
							return nx, nz, nil, 0
						end
						local me, near, far, was = Motion.new(0, 0, 0, 0, size), math.huge, 0, 0
						run(me, world, GO, 20, function(her)
							near = math.min(near, math.sqrt((her.x - one.x) ^ 2 + (her.z - one.z) ^ 2))
							far = math.max(far, math.abs(her.x - was)) -- and nobody is thrown
							was = her.x
							return her.z < -80 - 1.6 * studs
						end)
						local said = string.format(
							"%d past %d: z %.0f, near %.1f, %.2f a frame",
							size,
							of,
							me.z,
							near,
							far
						)
						if size < of then
							if not (me.z < -80 - studs and near > one.r * 0.8 and far < 3) then
								error(said)
							end
						elseif math.abs(me.x) > 0.01 then -- as large as it, she goes where she likes
							error(said)
						end
					end
				end
				-- what flies over its back is not turned aside, and who finds itself in the very middle comes out
				local one = { x = 0, z = 0, r = 10, top = 20 }
				expect({ Solids.Aside({ one }, 1, 0, 2, 8, 30) }).toEqual({ 1, 0 })
				local x, z = 0, 0
				for _ = 1, 60 do
					x, z = Solids.Aside({ one }, x, z, 2, 8, 0)
				end
				expect(math.sqrt(x * x + z * z) > 11.5).toBe(true)
			end
		)

		-- A weather is a law (design/wild/NUMBERS.md 21.2).
		it("in an aurora every size jumps twice as high and twice as far", function()
			local function jump(size: number, coat: string): (number, number)
				local world = meadow({})
				function world.weather()
					return coat
				end
				local me, top = Motion.new(0, 0, 0, 0, size), 0
				run(me, world, GO, 2)
				local from = me.z
				run(me, world, { x = 0, z = -1, hold = true, press = true }, DT)
				run(me, world, { x = 0, z = -1, hold = true }, 8, function(one)
					top = math.max(top, one.y)
					return not one.air
				end)
				return top, from - me.z
			end
			for size = 0, 3 do
				local high, far = jump(size, "clear")
				local up, out = jump(size, "aurora")
				expect(up / high > 1.8 and up / high < 2.2).toBe(true)
				expect(out / far > 1.7 and out / far < 2.3).toBe(true)
			end
		end)

		it("in frost water carries everybody but a hill, and on it one slides", function()
			for size = 0, 3 do
				local world, coat = meadow({}), "frost"
				world.ground = function()
					return -30
				end
				world.water = function()
					return 0
				end
				world.weather = function()
					return coat
				end
				local me = Motion.new(0, 0, 0, 0, size)
				run(me, world, GO, 3)
				if size == 3 then
					expect(me.y < -10 and not me.ice).toBe(true) -- she breaks through and wades
					continue
				end
				expect(me.y).toBe(0)
				expect(me.ice and me.swim == 0).toBe(true)
				local fast = -me.vz
				run(me, world, STAY, 1)
				expect(-me.vz > fast * 0.4).toBe(true) -- she lets go, and it goes on
				run(me, world, STAY, 12)
				expect(math.abs(me.vz) < 1).toBe(true)
				coat = "clear" -- it thaws: she is in the water, softly
				run(me, world, STAY, 1)
				expect(me.y < 0 and me.swim > 0).toBe(true)
			end
		end)

		it("a bale is a wall for a kitten and nothing for a house", function()
			local world = meadow({ { "toon/bale", 0, -14, 0.7 } })
			local kitten = Motion.new(0, 0, 0, 0, 0)
			run(kitten, world, GO, 1.5)
			expect(kitten.z > -14).toBe(true)
			local house = Motion.new(0, 0, 30, 0, 2)
			run(house, world, GO, 2)
			expect(house.z < -20).toBe(true)
			expect(house.y).toBe(0)
		end)

		it("never leaves anybody in a wall: a thousand changes among houses, trees and bales", function()
			local rng = Rng.new(11)
			local names, things = {}, {}
			for _, name in
				{
					"toon/cottage",
					"toon/decor_tree",
					"toon/bale",
					"toon/decor_bouncer",
					"toon/sunflower",
					"toon/mill",
				}
			do
				if Shapes[name] then
					table.insert(names, name)
				end
			end
			expect(#names >= 4).toBe(true)
			for i = 1, 60 do
				things[i] = {
					names[rng:Int(1, #names)],
					rng:Float(-160, 160),
					rng:Float(-160, 160),
					rng:Float(0.5, 1.6),
					rng:Float(0, 6),
				}
			end
			local world, solids = meadow(things)
			local me = Motion.new(0, 0, 0, 0, 0)
			local said, stuck = 0, 0
			for _ = 1, 1000 do
				local size = rng:Int(0, 3)
				if size ~= me.size then
					local x, z = Motion.room(me, size, world)
					if size < me.size then
						Motion.resize(me, size)
					elseif x and z then
						if not me.air then
							me.x, me.z = x, z
						end
						Motion.resize(me, size)
					else
						said += 1
					end
				end
				local a = rng:Float(0, 6.283)
				local way =
					{ x = math.sin(a), z = math.cos(a), hold = rng:Chance(0.5), press = rng:Chance(0.3) }
				run(me, world, way, rng:Float(0.1, 0.5))
				if me.x ~= me.x or me.y < -0.01 then
					error("lost")
				end
				if math.abs(me.x) > 170 or math.abs(me.z) > 170 then
					me.x, me.z, me.vx, me.vz = 0, 0, 0, 0
					me.y, me.air = 0, false
					run(me, world, STAY, 0.5)
				end
				-- Standing in something? Then she can still walk away from there.
				local r = Config.FEEL[me.size + 1].wide * me.tall
				local _, _, _, deep = solids:Push(
					me.x,
					me.z,
					r,
					me.y + Config.FEEL[me.size + 1].step,
					me.y + me.tall * 0.9,
					me.tall
				)
				if deep > r * 0.5 then
					local x, z, best = me.x, me.z, 0
					for i = 0, 7 do
						local try = table.clone(me)
						run(
							try,
							world,
							{ x = math.sin(i * 0.785), z = math.cos(i * 0.785), hold = false },
							0.5
						)
						best = math.max(best, math.abs(try.x - x) + math.abs(try.z - z))
					end
					if best < r * 0.5 then
						stuck += 1
					end
				end
			end
			expect(stuck).toBe(0)
			expect(said < 300).toBe(true)
		end)

		it("a finger meets the thing in front, not the one behind", function()
			local _, solids = meadow({ { "toon/bale", 0, -20 }, { "toon/cottage", 0, -60 } })
			local thing, far = solids:Hit(0, 6, 20, 0, 0, -1, 500)
			expect(thing.id).toBe("t1")
			expect(far > 25 and far < 45).toBe(true)
			expect(solids:Hit(0, 6, 20, 0, 0, 1, 500)).toBe(nil)
			solids:Drop("t1")
			expect(solids:Hit(0, 6, 20, 0, 0, -1, 500).id).toBe("t2")
		end)
	end)
end
