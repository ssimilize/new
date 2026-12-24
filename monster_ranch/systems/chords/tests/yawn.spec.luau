-- The yawn that arrives (way 29): as far as the yawner is tall, from one to the next, until somebody who never sleeps does.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Rules, Config = t.Shared("Chords", "Yawn"), t.Shared("Chords", "Config")

	local function world(size)
		local w = require("./World")(t)
		w.p = w.Join(150, 150, size or 1)
		w.Hour(22)
		w.Cap(w.p, "yawn")
		w.Live(6)
		w.id, w.row = next(w.h.kernel.State:GlobalRoot("Chords").yawns)
		return w
	end
	-- Until it hangs over somebody who is awake: over number n of the chain, or a rider.
	local function wait(w, fn, most)
		for _ = 1, (most or 60) * 10 do
			if fn(w.row) then
				return true
			end
			w.Live(0.1)
		end
		return false
	end
	-- A place in the gap after number n, so many studs from it towards the next.
	local function gap(w, n, far)
		local a, b = w.row.links[n], w.row.links[n + 1] or w.row.goal
		local dx, dz = b.x - a.x, b.z - a.z
		local d = math.sqrt(dx * dx + dz * dz)
		return a.x + dx / d * far, a.z + dz / d * far
	end

	describe("A yawn", function()
		it("takes whoever is in reach and nearest to the goal, never backwards, never a sleeper", function()
			local goal = { x = 300, z = 0 }
			local at = { x = 100, z = 0, size = 1 }
			local links = { { x = 70, z = 0 }, { x = 120, z = 0 }, { x = 138, z = 0 }, { x = 145, z = 0 } }
			expect(Rules.next(at, links, goal)).toBe(3)
			links[3].slept = true
			expect(Rules.next(at, links, goal)).toBe(2)
			links[4].half = 6
			expect(Rules.next(at, links, goal)).toBe(4)
			expect(Rules.next({ x = 200, z = 0, size = 0 }, links, goal)).toBeNil()
			expect(Rules.needs(200, 0, { goal }, goal)).toBe(3)
			expect(Rules.needs(225, 0, { goal }, goal)).toBe(2)
			expect(Rules.needs(100, 0, { goal }, goal)).toBeNil()
		end)

		it("leaves gaps that somebody of her size can close, and nobody else does", function()
			for most = 0, 3 do
				local steps = Rules.steps(most)
				expect(steps[1] < Rules.reach(1)).toBe(true)
				for n = 2, 3 do
					local size = math.clamp(most, 1, if n == 2 then 2 else 3)
					expect(steps[n] > Rules.reach(1)).toBe(true)
					expect(steps[n] <= Rules.reach(1) + Rules.reach(size)).toBe(true)
				end
			end
		end)
	end)

	describe("The one that never sleeps", function()
		it("waits at night for whoever may meet it, and nobody closes the gaps by himself", function()
			local w = world()
			expect(w.row.land).toBe("toon")
			expect(#w.row.links).toBe(3)
			expect(wait(w, function(row)
				return row.fails == 1
			end)).toBe(true)
			-- the second one has taken it over and sleeps; from there the next one begins
			expect({ w.row.links[1].slept, w.row.links[2].slept, w.row.links[3].slept }).toEqual({
				true,
				true,
				false,
			})
			expect(w.row.from.key).toBe(w.row.links[2].key)
			expect(#w.met).toBe(0)
		end)

		it("is not there by day, unless a cap has sent her", function()
			local w = require("./World")(t)
			local p = w.Join(150, 150, 1)
			w.Hour(12)
			w.Live(6)
			expect(next(w.h.kernel.State:GlobalRoot("Chords").yawns)).toBeNil()
			expect(w.Chords:Open(p, "yawn")).toBe(false)
			w.Cap(p, "yawn")
			w.Live(6)
			expect(next(w.h.kernel.State:GlobalRoot("Chords").yawns) ~= nil).toBe(true)
			expect(w.Chords:Open(p, "yawn")).toBe(true)
		end)

		it("falls asleep when she is the link twice, and goes home with her", function()
			local w = world(1)
			local x, z = gap(w, 2, 30)
			w.Go(w.p, x, z, 1)
			expect(wait(w, function(row)
				return row.links[3].slept
			end)).toBe(true)
			x, z = gap(w, 3, 30)
			w.Go(w.p, x, z, 1)
			expect(wait(w, function()
				return #w.met > 0
			end)).toBe(true)
			expect(w.met[1].player).toBe(w.p)
			w.Live(1)
			expect(w.Mine(w.p)[w.met[1].line]).toBe("yawn")
			expect(next(w.h.kernel.State:GlobalRoot("Chords").yawns)).toBeNil()
			-- it rests: nobody is awake for her now, not at once
			w.Live(12)
			expect(next(w.h.kernel.State:GlobalRoot("Chords").yawns)).toBeNil()
			expect(#w.met).toBe(1)
		end)

		it("stays awake when she is too small, and needs no second try where somebody sleeps", function()
			local w = world(1)
			local x, z = gap(w, 2, 30)
			w.Go(w.p, x, z, 0) -- a kitten reaches fifteen studs
			expect(wait(w, function(row)
				return row.fails == 1
			end, 60)).toBe(true)
			expect(w.row.links[3].slept).toBe(false)
			expect(#w.met).toBe(0)
			expect(w.row.from.key).toBe(w.row.links[2].key)
			-- still on her when she grows: it lingers a moment
			expect(wait(w, function(row)
				return row.phase == "yawn" and row.from.user ~= nil
			end)).toBe(true)
			w.Live(3)
			w.Go(w.p, x, z, 1)
			expect(wait(w, function(row)
				return row.links[3].slept
			end, 8)).toBe(true)
		end)

		it("takes friends who stand in the gap, and everybody who helped has one of their own", function()
			local w = world(1)
			local q = w.Join(500, -500, 0)
			for _, one in { w.p, q } do
				w.Friends:Join(one, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
				w.Big:Grant(one, "friend")
			end
			w.Live(0.5)
			local function set(player, n, size)
				local x, z = gap(w, n, 30)
				w.Go(player, x, z, 0)
				w.Live(0.2)
				local id = w.Friends:Team(player)[2]
				w.h:Call(player, "Friends.Set", { id = id })
				w.h:Advance(2)
				assert(w.Big:SetSize(player, w.Friends:Key(player, id), size))
				w.Go(player, x + 60, z + 60, 0)
				w.h:Advance(2)
				expect(#w.Friends:Out(player)).toBe(1)
			end
			set(w.p, 2, 1)
			set(q, 3, 1)
			expect(wait(w, function()
				return #w.met >= 2
			end, 90)).toBe(true)
			expect(w.met[1].player ~= w.met[2].player).toBe(true)
			w.Live(1)
			expect(w.Mine(w.p)[w.met[1].line]).toBe("yawn")
			expect(w.Mine(q)[w.met[2].line]).toBe("yawn")
		end)

		it("is put away when nobody is near", function()
			local w = world()
			w.Go(w.p, -500, -500)
			w.h:Advance(Config.WAITS + 30)
			local rows = w.h.kernel.State:GlobalRoot("Chords").yawns
			expect(rows[w.id]).toBeNil()
			expect(w.Wild:Get(w.row.goal.key)).toBeNil()
		end)
	end)
end
