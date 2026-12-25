-- The way, the brakes and the wagons as pure rules.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Config, Way, Run = t.Shared("Train", "Config"), t.Shared("Train", "Way"), t.Shared("Train", "Run")
	local Visit, Plan, Room = t.Shared("Train", "Visit"), t.Shared("Train", "Plan"), t.Shared("Train", "Room")
	local LANDS = { "toon", "plush", "jelly" }

	describe("The way of the train", function()
		it("is a closed ring without a kink, no steeper than a train climbs", function()
			for _, land in LANDS do
				local way = Way.of(land)
				local a, b = way:At(0), way:At(way.long)
				expect((a.Position - b.Position).Magnitude < 0.01).toBe(true)
				for s = 0, way.long, 7 do
					local here, there = way:At(s), way:At(s + 7)
					local step = (there.Position - here.Position).Magnitude
					expect({ land, s, step > 5 and step < 9 }).toEqual({ land, s, true })
					expect({ land, s, math.abs(way:Turn(s)) < 1 / 24 }).toEqual({ land, s, true })
					expect({ land, s, math.abs(here.LookVector.Y) < 0.32 }).toEqual({ land, s, true })
				end
			end
		end)

		it("keeps clear of beds, waking Hills, tasks, squares and of what others have taken", function()
			local Hills = t.Shared("Land", "Spots")
			local Tasks = t.Shared("Tasks", "Rules")
			for _, land in LANDS do
				local way = Way.of(land)
				local function clear(what, x, z, r)
					local s, aside = way:Near(x, z)
					local at = way:At(s)
					local far = math.sqrt((at.X - x) ^ 2 + (at.Z - z) ^ 2)
					expect({ land, what, far - r > Config.WIDE or `{far // 1} aside {aside // 1}` }).toEqual({
						land,
						what,
						true,
					})
				end
				for _, place in Tasks.places() do
					if place.land == land then
						clear(place.id, place.x, place.z, if place.kind == "keyhole" then 28 else 10) -- a house; tools/touch.py measures every shape
					end
				end
				for _, kind in { "bed", "home", "hill" } do
					for _, spot in Hills.of(land, kind) do
						clear(
							kind,
							spot.x,
							spot.z,
							if kind == "home" then 56 elseif kind == "bed" then 74 else spot.r
						)
					end
				end
			end
		end)

		it("finds the place nearest to a point, and its side", function()
			local way = Way.of("toon")
			for s = 20, way.long - 20, 91 do
				local here = way:At(s)
				local at = here.Position + here.RightVector * 6
				local near, aside = way:Near(at.X, at.Z)
				expect({ s, math.abs(near - s) < 1.5, math.abs(aside - 6) < 0.5 }).toEqual({ s, true, true })
			end
		end)
	end)

	describe("His speed", function()
		it(
			"falls with the lights on the rails: three let him crawl, eight stop him dead, and nothing jumps",
			function()
				local run = { at = 0, s = 100, v = 30, to = 30, tau = 3 }
				expect({ Run.at(run, 10) }).toEqual({ 400, 30 })
				for _, row in
					{ { 0, 30, 30 }, { 1, 19, 24 }, { 3, 6, 10 }, { 6, 1, 2.5 }, { 8, 0, 0 }, { 11, 0, 0 } }
				do
					local to = Run.speed(row[1], Config.FAST)
					expect({ row[1], to >= row[2] and to <= row[3] }).toEqual({ row[1], true })
				end
				local s, v = Run.at(run, 10)
				local after = Run.bend(run, 10, 0, 1.6)
				local s1, v1 = Run.at(after, 10)
				expect({ s1, v1 }).toEqual({ s, v })
				local s2, v2 = Run.at(after, 30)
				expect(v2 < 0.01 and s2 - s < 60).toBe(true)
				expect(Run.bend(after, 30, 0, 1.6).v).toBe(0)
			end
		)
	end)

	describe("A visit", function()
		it(
			"comes after every fifth gong, passes the village slowly and draws in one house after the other",
			function()
				local at, n = Visit.due(1e9)
				local next_, m = Visit.due(at + 1)
				expect({ next_ - at, m - n }).toEqual({ Config.EVERY, 1 })
				for _, land in LANDS do
					local way, village = Way.of(land), Config.Villages[land]
					local x, z = way.x + village.x, way.z + village.z
					local taken = Visit.order(way, {
						{ key = "a", x = x - 20, z = z - 30 },
						{ key = "b", x = x + 20, z = z },
						{ key = "c", x = x, z = z + 30 },
					})
					local see = Visit.new(0, n, land, 7, taken)
					local got, last = 0, 0
					for now = 0, 60, 0.5 do
						local to, tau = Visit.wants(see, now, 0)
						if to ~= see.run.to then
							see.run = Run.bend(see.run, now, to, tau)
						end
						for key, s in taken do
							if Run.at(see.run, now) >= s then
								taken[key], got, last = nil, got + 1, now
							end
						end
					end
					expect({ land, got }).toEqual({ land, 3 })
					expect(last > 10 and last < 40).toBe(true)
				end
			end
		)

		it("goes back into his tunnel when he has had enough, not before", function()
			local see = Visit.new(0, 1, "toon", 7, {})
			for now = 0, Config.LONG - 1, 1 do
				expect(Visit.leaves(see, now)).toBe(false)
			end
			local gone
			for now = Config.LONG, Config.LONG + 200 do
				gone = gone or Visit.leaves(see, now) and now
			end
			expect(gone ~= nil).toBe(true)
		end)
	end)

	-- Somebody who does what the hint says, at the pace of a small monster; returns the seconds it took.
	local function play(seed, kinds, both)
		local inside = Plan.new(seed, "s", kinds)
		local sizes = {}
		for _, room in inside.rooms do
			for _, jar in room.jars or {} do
				sizes[jar.key] = jar.natural
			end
		end
		local world = {
			size = function(key)
				return sizes[key]
			end,
		}
		local me, now, wait = { id = "u1", x = 0, z = 2, size = 1 }, 100, 0
		local rooms = {}
		while not inside.engine.open and now < 500 do
			now += 0.2
			wait -= 0.2
			rooms[inside.room] = (rooms[inside.room] or 0) + 0.2
			local hint = Plan.hint(inside, me, world)
			if hint and wait <= 0 then
				if hint.size and me.size ~= hint.size then
					me.size, wait = hint.size, 0.6
				elseif hint.key then
					sizes[hint.key], wait = hint.to, 1.5
				else
					local dx, dz = hint.x - me.x, hint.z - me.z
					local far = math.sqrt(dx * dx + dz * dz)
					local step = math.min(far, (if me.size == 1 then 14 else 9) * 0.2)
					if far > 0.01 then
						me.x += dx / far * step
						me.z += dz / far * step
					end
					if hint.cast and far < 1 then
						Plan.cast(inside, me, now)
						wait = 8
					end
				end
			end
			for _, fact in Plan.step(inside, { me }, now, world) do
				if fact.what == "slip" and both then
					me.z = Room.start(fact.room) + fact.back
				end
			end
		end
		return inside, now - 100, rooms
	end

	describe("The wagons", function()
		it("are three of those that are built, never the same twice, and the seed decides", function()
			local seen = {}
			for seed = 1, 40 do
				local kinds = Plan.kinds(seed)
				expect(#kinds).toBe(3)
				expect(kinds[1] ~= kinds[2] and kinds[2] ~= kinds[3] and kinds[1] ~= kinds[3]).toBe(true)
				expect(Plan.kinds(seed)).toEqual(kinds)
				seen[kinds[1]] = true
			end
			for _, row in Config.Kinds do
				expect({ row.id, seen[row.id] == true }).toEqual({ row.id, row.built })
			end
		end)

		it("can be crossed alone with a kitten and a horse, whatever the seed, without a slip", function()
			for seed = 1, 60 do
				local inside, long = play(seed, nil, true)
				expect({ seed, inside.engine.open, long < 300 }).toEqual({ seed, true, true })
				for _, room in inside.rooms do
					expect(room.slips or 0).toBe(0)
				end
			end
		end)

		it("jars: no light is made or lost, and never is a jar too large for the wagon", function()
			local Jars = Plan.KINDS.jars
			for seed = 1, 40 do
				local state = Jars.new(t.Package("Rng").new(seed), "x")
				expect(Jars.lights(state.jars, "natural")).toBe(Jars.lights(state.jars, "want"))
				for _, jar in state.jars do
					expect(jar.want <= Jars.CAP and jar.natural <= Jars.CAP).toBe(true)
				end
			end
		end)

		it(
			"kitchen: the cup is for a kitten, the pot for a horse, and what nobody catches costs only time",
			function()
				local Kitchen = Plan.KINDS.kitchen
				local state = Kitchen.new(t.Package("Rng").new(5))
				local me = { id = "a", x = 0, z = 5, size = 1 }
				expect(Kitchen.step(state, { me }, 100)[1].what).toBe("start")
				for round = 1, 3 do
					local x, z = Kitchen.drop(state, round, 1)
					local cx, cz = Kitchen.drop(state, round, 0)
					expect(math.abs(x) < 9 and math.abs(cx) < 9 and (x - cx) ^ 2 + (z - cz) ^ 2 > 16).toBe(
						true
					)
					me.x, me.z = x, z
					me.size = if round == 2 then 0 else 1
					local facts = Kitchen.step(state, { me }, Kitchen.lands(state, round) + 0.05)
					expect(#facts).toBe(2)
					expect(facts[2].what).toBe(if round == 2 then "crash" else "catch")
					expect(facts[2].who).toBe("a")
				end
				expect(state.got).toBe(2)
				expect(state.open).toBe(false)
			end
		)

		it(
			"stoker: runs over a kitten into the wall, butts a horse back, and flies when one pushes him while he is dizzy",
			function()
				local Stoker = Plan.KINDS.stoker
				local state = Stoker.new()
				local me, now = { id = "a", x = 2, z = 20, size = 0 }, 100
				local seen = {}
				local function live(seconds)
					for _ = 1, seconds * 10 do
						now += 0.1
						for _, fact in Stoker.step(state, { me }, now) do
							table.insert(seen, fact.what)
						end
					end
				end
				live(3.3)
				expect(state.phase).toBe("dizzy")
				me.size, me.z = 1, 12
				live(0.2)
				expect(state.n).toBe(1)
				live(4.3) -- he flies, aims, and she stays large in his way
				expect(state.slips).toBe(1)
				expect(table.concat(seen, " ")).toBe("aims runs dizzy push flies aims runs slip laughs")
				expect(state.open).toBe(false)
			end
		)

		it("walls hold, doors only as long as they are shut, and through an open one goes a horse", function()
			local x, z = Room.push(30, 20, 3, 1)
			expect(x < Room.HALF and x > 5 and z == 20).toBe(true)
			local line = Room.start(2)
			expect(select(2, Room.push(0, line - 0.5, 3, 1)) < line - 3).toBe(true)
			expect({ Room.push(0, line - 0.5, 3, 2) }).toEqual({ 0, line - 0.5, 0 })
			expect(select(2, Room.push(8, line - 0.5, 3, 2)) < line - 3).toBe(true)
			expect(select(2, Room.push(8, line + 0.5, 3, 2)) > line + 3).toBe(true)
			expect(select(2, Room.push(0, -9, 3, 1)) > 0).toBe(true)
		end)

		it("upside: a table and a skylight take turns, never the same twice", function()
			for seed = 1, 20 do
				local state = Plan.KINDS.upside.new(t.Package("Rng").new(seed))
				expect(#state.strips).toBe(3)
				expect(state.strips[1].size + state.strips[2].size).toBe(1)
				expect(state.strips[3].to < Room.LONG - 5).toBe(true)
			end
		end)

		it("sleep: the wrong size, or a jump over a piece, has to begin again; the others go on", function()
			local Sleep = Plan.KINDS.sleep
			local state = Sleep.new(t.Package("Rng").new(3))
			local strip = state.strips[1]
			local a, b =
				{ id = "a", x = 0, z = strip.from + 1, size = 1 - strip.size },
				{ id = "b", x = 0, z = strip.from + 1, size = strip.size }
			local facts = Sleep.step(state, { a, b }, 1)
			expect({ #facts, facts[1].what, facts[1].who }).toEqual({ 1, "slip", "a" })
			expect(facts[1].back < strip.from).toBe(true)
			b.z = strip.to + 0.5
			Sleep.step(state, { b }, 2)
			expect(state.past.b).toBe(1)
			b.z = state.strips[4].to + 1
			expect(Sleep.step(state, { b }, 3)[1].what).toBe("slip")
			expect(state.open).toBe(false)
		end)

		it("loot: whoever changes with it on his back drops it where he is; who goes away as well", function()
			local Loot = Plan.KINDS.loot
			local state = Loot.new(t.Package("Rng").new(5))
			local thing = state.things[1]
			local me = { id = "a", x = thing.x, z = thing.z, size = thing.size }
			Loot.step(state, { me }, 1)
			expect(thing.by).toBe("a")
			me.x, me.size = 2, 1 - me.size
			expect(Loot.step(state, { me }, 2)[1].what).toBe("drop")
			expect({ thing.by, thing.x }).toEqual({ false, 2 })
			me.size = thing.size
			Loot.step(state, { me }, 3)
			Loot.step(state, {}, 4)
			expect(thing.by).toBe(false)
		end)

		it(
			"the machine smacks its lips at the wrong size, and nobody is heard from two wagons away",
			function()
				local inside = Plan.new(1, "s")
				local mouth = inside.engine.mouths[1]
				local me = { id = "a", x = 0, z = Room.start(4) + 20, size = mouth }
				expect(Plan.cast(inside, me, 10)).toBeNil()
				inside.room = 4
				me.size = 1 - mouth
				expect(Plan.cast(inside, me, 10).what).toBe("burp")
				me.size, me.z = mouth, 20
				expect(Plan.cast(inside, me, 10)).toBeNil()
				me.z = Room.start(4) + 20
				expect(Plan.cast(inside, me, 10).what).toBe("hic")
				expect(Plan.cast(inside, me, 10.2)).toBeNil()
			end
		)
	end)
end
