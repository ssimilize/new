-- Snore organ: every one of them can be sung right, also with empty hands, in as many slides as sleepers are wrong; and nobody cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Plan = t.Shared("Tasks", "Kinds.Organ")
	local Big, Lines = t.Content("Big"), t.Content("Lines")
	local ID = "snore_meadow"

	local function lights(sizes: { number }): number
		local sum = 0
		for _, size in sizes do
			sum += Big.cost(size)
		end
		return sum
	end

	-- The fewest slides from how they lie to how they should, with `free` lights in the hand: every order is tried.
	local function fewest(plan: any, free: number): number?
		local function code(sizes: { number }): number
			return sizes[1] + 3 * sizes[2] + 9 * sizes[3] + 27 * sizes[4]
		end
		local seen, queue, goal = { [code(plan.start)] = 0 }, { plan.start }, code(plan.wanted)
		local head = 1
		while queue[head] do
			local sizes = queue[head]
			head += 1
			local far = seen[code(sizes)]
			if code(sizes) == goal then
				return far
			end
			for n = 1, Plan.MANY do
				for size = 0, 2 do
					local next = table.clone(sizes)
					next[n] = size
					local hand, borrowed = free + lights(plan.start) - lights(next), 0
					for m = 1, Plan.MANY do
						borrowed += math.max(0, Big.cost(plan.start[m]) - Big.cost(next[m]))
					end
					if not seen[code(next)] and hand >= 0 and borrowed <= Big.BORROW then
						seen[code(next)] = far + 1
						table.insert(queue, next)
					end
				end
			end
		end
		return nil
	end

	describe("The snore organ, its rules", function()
		it("holds as many lights at the end as at the start, and three or four lie wrong", function()
			for seed = 1, 300 do
				local plan = Plan.make(seed, "toon")
				expect(lights(plan.start)).toBe(lights(plan.wanted))
				expect(plan.par >= 3 and plan.par <= 4).toBe(true)
				expect(plan.par).toBe(Plan.wrong(plan, plan.start))
				expect(Plan.wrong(plan, plan.wanted)).toBe(0)
			end
		end)

		it("can be sung right with no free light and with three, in par slides", function()
			for seed = 1, 300 do
				local plan = Plan.make(seed, ({ "toon", "plush", "jelly" })[seed % 3 + 1])
				expect({ seed, fewest(plan, 0), fewest(plan, 3) }).toEqual({ seed, plan.par, plan.par })
			end
		end)

		it("has four who live in that land, and each sings twice, never twice in a row", function()
			for seed = 1, 100 do
				for _, land in { "toon", "plush", "jelly" } do
					local plan = Plan.make(seed, land)
					local who = {}
					for _, line in plan.lines do
						expect(Lines.ById[line].world).toBe(land)
						expect(who[line]).toBe(nil)
						who[line] = true
					end
					local times = { 0, 0, 0, 0 }
					for i, n in plan.tune do
						times[n] += 1
						expect(n ~= plan.tune[i % Plan.BEATS + 1]).toBe(true)
					end
					expect(times).toEqual({ 2, 2, 2, 2 })
				end
			end
		end)

		it("is another one the next time", function()
			local tunes, wanted, ones, sizes = {}, {}, 0, 0
			for seed = 1, 10 do
				local plan = Plan.make(seed * 7919, "toon")
				local a, b = table.concat(plan.tune), table.concat(plan.wanted)
				ones += if tunes[a] then 0 else 1
				sizes += if wanted[b] then 0 else 1
				tunes[a], wanted[b] = true, true
			end
			expect({ ones >= 8, sizes >= 5 }).toEqual({ true, true })
		end)

		it("goes round by the clock", function()
			local plan = Plan.make(3, "toon")
			local n, i, share = Plan.beat(plan, Plan.BEAT * 9.5)
			expect({ n, i }).toEqual({ plan.tune[2], 2 })
			expect(math.abs(share - 0.5) < 1e-6).toBe(true)
		end)
	end)

	-- Does what the hint says until it is solved; how many slides that took.
	local function sing(w: any, p: any): number
		local slides = 0
		for _ = 1, 200 do
			if w:State(ID).till then
				return slides
			end
			local hint = w.Tasks:Hint(p, ID)
			if hint and hint.x then
				w:Go(p, hint.x, hint.z)
			end
			if hint and hint.key and w.Big:Size(hint.key) ~= hint.to then
				w.h:Call(p, "Big.Size", { key = hint.key, size = hint.to })
				slides += 1
			end
			w.h:Advance(0.2)
		end
		error("the organ is not solved in time")
	end

	describe("The snore organ on the shelf", function()
		local World = require("./World")(t)
		local Config = t.Shared("Tasks", "Config")

		it("is solved by the hints with one light and with none, and pays", function()
			for _, size in { 0, 1, 0, 1 } do
				local w = World.new()
				local p = w:Join(1)
				w:Size(p, size) -- as a horse she has no light left
				local free = w.Big:Free(p)
				expect(free).toBe(1 - size)
				local plan = Plan.make(w:State(ID).now.seed, "toon")
				expect(sing(w, p)).toBe(plan.par)
				expect(w.paid.star).toBe(Config.KINDS.organ.stars)
				w.h:Advance(Config.HOME + 0.6)
				expect(w.Big:Free(p) >= free).toBe(true)
			end
		end)

		it("waits until nobody touches it", function()
			local w = World.new()
			local p = w:Join(3)
			local now = w:State(ID).now
			local plan = Plan.make(now.seed, "toon")
			for _ = 1, 200 do
				local hint = w.Tasks:Hint(p, ID)
				w:Go(p, hint.x, hint.z)
				if not hint.key then
					break
				end
				w.h:Call(p, "Big.Size", { key = hint.key, size = hint.to })
				w.h:Advance(0.2)
			end
			w.h:Advance(0.2) -- the shelf looks five times a second
			expect(Plan.wrong(plan, now.sizes)).toBe(0)
			expect(w:State(ID).till).toBe(false)
			w.h:Advance(Plan.REST + 0.4)
			expect(w:State(ID).till ~= false).toBe(true)
		end)

		it("cannot be said done, lets nobody take another's lights out, and pays once a day", function()
			local w = World.new()
			local her, him = w:Join(1), w:Join(3)
			local now = w:State(ID).now
			w.h:Reject(her, "Tasks.Act", { task = ID, what = "done" })
			w.h:Reject(her, "Tasks.Begin", { task = ID })
			local hint = w.Tasks:Hint(her, ID)
			w:Go(her, hint.x, hint.z)
			w:Go(him, hint.x, hint.z)
			w.h:Call(her, "Big.Size", { key = hint.key, size = hint.to })
			w.h:Advance(0.4)
			w.h:Reject(him, "Big.Size", { key = hint.key, size = 2 })
			sing(w, her)
			expect(w.paid.star).toBe(2 * Config.KINDS.organ.stars) -- both stood there
			w.h:Reject(her, "Big.Size", { key = now.keys[1], size = 0 }) -- they sleep on
			local Rules = t.Shared("Tasks", "Rules")
			local day = Rules.day(w.h.adapters.Clock.Unix())
			w.h:Advance((Config.KINDS.organ.rest or Config.REST) + Config.FEAST + 1)
			expect(w:State(ID).now.seed ~= now.seed).toBe(true)
			w:Go(him, 0, 0)
			sing(w, her)
			if Rules.day(w.h.adapters.Clock.Unix()) == day then
				expect(w.paid.star).toBe(2 * Config.KINDS.organ.stars)
			end
		end)
	end)
end
