-- The freezing kitten is warm: she comes before everybody who has not called yet (Claim, how.first). The whole clock of a server on a shelf of its
-- own, a second at a time: the gongs, the wonders, the giant at dusk, the train, and a first Hill that somebody new has booked.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Clock, Config = t.Shared("Hills", "Clock"), t.Shared("Hills", "Config")
	local Wonders = t.Content("Wonders")
	local Dusk, DuskVisit = t.Shared("Dusk", "Config"), t.Shared("Dusk", "Visit")
	local Train, TrainVisit = t.Shared("Train", "Config"), t.Shared("Train", "Visit")
	local Warm = t.Shared("Warm", "Config")
	local LONG, QUIET = Clock.rows[1].long, Clock.QUIET
	local HERS = Warm.CALL + Warm.RISE + Warm.UP + Warm.DOWN + Warm.NAP
	local ROUND = 2 * Wonders.HOUR -- 6840 s
	local FROM = 1797000000 // ROUND * ROUND

	-- As the server of Hills, of Dusk and of Train do it (server/init, `gong`, `book`, `clock`).
	local function world(from: number)
		local w: any = { now = from, came = {}, spans = {}, up = nil, next = 0, due = 0, books = {} }
		local global = {}
		w.global = global
		local player = { UserId = 1, save = { pulls = {}, paid = {} } }
		local ctx = {
			Global = function()
				return global
			end,
			DirtyGlobal = function() end,
			Dirty = function() end,
			RequestSave = function() end,
			Exact = function()
				return w.now
			end,
			Players = function()
				return { player }
			end,
			PlayerByUserId = function() end,
			Section = function(_, p)
				return p.save
			end,
			GetSystem = function() end,
			Bus = { Publish = function() end },
		}
		local marvel
		marvel = t.Server("Hills", "Marvel").new(ctx, {
			busy = function()
				return w.up
			end,
			calls = function()
				return w.up or w.next - w.now < Config.WARN + 5 and math.max(w.next, w.now) + LONG or nil
			end,
			walks = function() end,
			quiet = function()
				local at, soon = marvel:Free(w.due, LONG), w.now + Config.WARN
				if at < w.next and at < soon then
					at = marvel:Free(math.min(soon, w.next), LONG)
				end
				w.next = at
			end,
			Mount = {
				Where = function() -- she goes and looks at each wonder
					local land = global.wonder and t.Content("Lands").ById[global.wonder.land]
					return land and { x = land.x, y = 0, z = land.z }
				end,
			},
			Story = {
				Sew = function() end,
				Sewn = function()
					return false
				end,
			},
		})
		w.marvel = marvel
		local function begin(name: string, long: number)
			table.insert(w.came, name)
			table.insert(w.spans, { name = name, at = w.now, till = w.now + long })
		end
		local function plan()
			w.due = (Clock.next("gong", w.now) :: any).at
			w.next = marvel:Free(w.due, LONG)
		end
		plan()
		marvel:Joined(player)
		local function book(name: string, visit: any, config: any, long: number, ahead: number)
			local one = w.books[name] or { missed = -1 }
			w.books[name] = one
			local due, n = visit.due(w.now)
			if one.at and w.now >= one.at then
				one.at = nil
				begin(name, long)
			elseif not one.at and n ~= one.missed and due - w.now < ahead then
				one.missed = n
				local at = marvel:Claim(due, long, name, {
					told = config.TOLD,
					moves = function(new)
						expect(w.now < one.at - config.TOLD).toBe(true) -- nobody is moved who has called
						expect(new > one.at).toBe(true)
						one.at = new
					end,
				})
				if at - due < config.LATE then
					one.at = at
				else
					marvel:Claim(due, 0, name)
					table.insert(w.came, name .. " stays away")
				end
			end
		end
		function w.step()
			w.now += 1
			local was = global.wonder
			marvel:Step(w.now)
			if global.wonder and w.now == math.ceil(global.wonder.at) then
				begin("wonder", global.wonder.till - global.wonder.at)
			end
			assert(not was or global.wonder == was or w.now >= was.till, "a wonder that was told has gone")
			book("dusk", DuskVisit, Dusk, Dusk.LONG, Dusk.BOOKS)
			book("train", TrainVisit, Train, Train.LONG + 60, 3 * Train.TOLD)
			if w.up and w.now >= w.up then
				w.up = nil
				if w.next < w.now + QUIET then -- it was up when the gong was due: first a rest
					w.due = w.now + QUIET
					w.next = marvel:Free(w.due, LONG)
				end
			end
			if w.now >= w.next and not w.up then
				begin("gong", LONG)
				w.up = w.now + LONG
				plan()
			end
			if w.warm and w.now >= w.warm then
				begin("warm", HERS)
				w.warm = nil
			end
		end
		function w.asks()
			w.warm = marvel:Claim(w.now + 2, HERS, "warm", { first = true })
			return w.warm - w.now
		end
		return w
	end

	local function count(w, name)
		local n = 0
		for _, one in w.came do
			n += if one == name then 1 else 0
		end
		return n
	end

	local function apart(w, from)
		table.sort(w.spans, function(a, b)
			return a.at < b.at
		end)
		for i = 2, #w.spans do
			local a, b = w.spans[i - 1], w.spans[i]
			if b.at < a.till + (if b.name == "warm" then -1 else QUIET - 2) then -- nobody has called: she comes at once
				error(
					string.format(
						"warm at %d: %s begins %d s after the end of %s",
						from,
						b.name,
						b.at - a.till,
						a.name
					)
				)
			end
		end
	end

	-- The longest that can be before her: one that has just called, all of it, and a breath.
	local most = 0
	for _, one in
		{
			{ Config.WARN + 5, LONG },
			{ Dusk.TOLD, Dusk.LONG },
			{ Train.TOLD, Train.LONG + 60 },
			{ Wonders.NOTICE, Wonders.ById.toon.long },
		}
	do
		most = math.max(most, one[1] + one[2] + 20 + 4)
	end

	describe("She is warm", function()
		it("in any second of three rounds, and waits for one waking and its call at the most", function()
			local worst, sum, now0 = 0, 0, 0
			local w = world(FROM)
			local marvel, global = w.marvel, w.global
			for _ = 1, 3 * ROUND do
				w.step()
				-- What she would hear now; then all is as it was.
				local claims, line, books = {}, {}, {}
				for id, one in marvel.claims do
					claims[id] = table.clone(one)
				end
				for n, one in marvel.line do
					line[n] = table.clone(one)
				end
				for name, one in w.books do
					books[name] = one.at or false
				end
				local over = { till = marvel.over.till, land = table.clone(marvel.over.land) }
				local next, due, wonder = w.next, w.due, global.wonder
				local waits = w.asks()
				if waits > most then
					error("she waits " .. waits .. " s, " .. w.now - FROM .. " s after the beginning")
				end
				local quiet = not w.up and next - w.now >= Config.WARN + 5 and not wonder
				for name in w.books do
					quiet = quiet and not (marvel.claims[name] and w.now >= marvel.claims[name].at - 62)
				end
				if quiet and waits > 2 then
					error("nobody has called, and she waits " .. waits .. " s")
				end
				now0 += if waits <= 2 then 1 else 0
				worst, sum = math.max(worst, waits), sum + waits
				w.warm, marvel.claims, marvel.line, marvel.over = nil, claims, line, over
				w.next, w.due = next, due
				for name, at in books do
					w.books[name].at = at or nil
				end
			end
			print(
				string.format(
					"she waits at once in %d of 100, %d s on average, %d s at the most (allowed %d)",
					now0 / (3 * ROUND) * 100,
					sum / (3 * ROUND),
					worst,
					most
				)
			)
		end)

		it("and nothing is lost, only moved, and nothing falls into anything else", function()
			local days = 4 * ROUND
			local control = world(FROM)
			for _ = 1, days do
				control.step()
			end
			apart(control, -1)
			for at = 90, ROUND - 1, 360 do
				local w = world(FROM)
				for second = 1, days do
					w.step()
					if second == at + 1 or w.warm and second % 5 == 0 then -- she asks again as long as she waits
						local was = w.warm
						w.asks()
						expect(not was or w.warm <= was).toBe(true)
					end
				end
				apart(w, at)
				expect(count(w, "warm")).toBe(1)
				for _, name in { "wonder", "dusk", "train" } do
					-- The giant stays away by himself when he would be too late (Dusk LATE).
					if count(w, name) + count(w, name .. " stays away") < count(control, name) then
						error(
							string.format(
								"warm at %d: %d times %s instead of %d",
								at,
								count(w, name),
								name,
								count(control, name)
							)
						)
					end
				end
				if count(w, "gong") < count(control, "gong") - 1 then
					error(
						string.format(
							"warm at %d: %d gongs instead of %d",
							at,
							count(w, "gong"),
							count(control, "gong")
						)
					)
				end
			end
		end)

		it("does not move whoever has not said that he may be moved, and asks again for nothing", function()
			local w = world(FROM + 700)
			w.step()
			local mine = w.marvel:Claim(w.now + 300, 400, "somebody")
			local first = w.asks()
			expect(w.marvel.claims.somebody.at).toBe(mine)
			expect(w.now + first >= mine + 400 or w.now + first + HERS + QUIET <= mine).toBe(true)
			local moves = 0
			w.marvel:Claim(w.now + first + 100, 300, "soft", {
				moves = function()
					moves += 1
				end,
			})
			for _ = 1, 20 do
				expect(w.asks() <= first).toBe(true)
			end
			expect(moves <= 1).toBe(true)
			w.marvel:Claim(w.now, 0, "somebody") -- he has gone home early
			expect(w.asks() < first).toBe(true)
		end)
	end)
end
