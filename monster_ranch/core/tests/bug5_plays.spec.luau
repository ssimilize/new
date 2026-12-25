-- Faults of plays, care, warm and kites that somebody else has found by reading (previews/reports/bugs_new_plays.md, 24 Dec). The number of a
-- case is the one in the report. Each says what should be true, so it is red until the fault is mended; the ones called "control" are green and
-- show that the case itself is sound. Whoever mends one may move its case to the tests of that system.
return function(t)
	local describe, expect = t.describe, t.expect
	-- BUG5="4." runs only the cases whose name has these words in it: all of them together take many minutes.
	local only = require("@lune/process").env.BUG5
	local function it(name: string, fn: () -> ())
		if not only or string.find(name, only, 1, true) then
			t.it(name, function()
				local began = os.clock()
				local ok, why = pcall(fn)
				print(string.format("%s %.0f s: %s", if ok then "ok" else "RED", os.clock() - began, name))
				if not ok then
					error(why, 0)
				end
			end)
		end
	end
	-- A whole match with the real client takes minutes. The same cases stand beside the system (systems/plays/tests/client_faults, client_onto),
	-- so here they run only when BUG5 names them.
	local function long(name: string, fn: () -> ())
		if only then
			it(name, fn)
		end
	end
	local PlaysWorld = require("../../systems/plays/tests/World")
	local PlaysPhone = require("../../systems/plays/tests/Phone")
	local CareWorld = require("../../systems/care/tests/World")
	local Lands = t.Content("Lands")

	-- ─── plays ───────────────────────────────────────────────────────────────────────

	describe("plays", function()
		-- She stands on the lawn, the first round runs, somebody else fetches her and begins a round of his own with her.
		local function fetched(on: boolean)
			local w = PlaysWorld(t, {})
			local p = w.Join(0, if on then 20 else 300)
			if on then
				w.Until("play", 40)
				expect(w.Plays:In(p)).toBe("toon")
			end
			expect(w.Mount:Take(p, "night")).toBe(true)
			w.Big:Play(p, 5, "night")
			w.Big:SetSize(p, w.Mount:Lead(p), 1)
			return w, p
		end
		it("1. whoever is fetched from the lawn into another round keeps the lights of that one", function()
			local w, p = fetched(true)
			w.Live(3)
			expect(w.Plays:In(p)).toBe(nil)
			expect(w.Big:Givers(p)).toBe(nil) -- she is still in the other round
			expect(w.Big:Size(w.Mount:Lead(p))).toBe(1)
		end)
		it("1. and the lawn does not make her small in there", function()
			local w, p = fetched(true)
			w.Live(0.5)
			expect(w.Big:Size(w.Mount:Lead(p))).toBe(1)
		end)
		it("control 1: without the lawn both stay as they are", function()
			local w, p = fetched(false)
			w.Live(3)
			expect(w.Big:Givers(p)).toBe(nil)
			expect(w.Big:Size(w.Mount:Lead(p))).toBe(1)
		end)

		it("4. whoever came for the last round is paid the rest of the day in the next match", function()
			local w = PlaysWorld(t, {})
			w.Join(0, 20)
			local late = w.Join(0, 300)
			local rounds, a = t.Shared("Plays", "Games.Hot").ROUNDS, 0
			local function runs() -- in circles, so that nobody can say she only stood there
				if w.Plays:In(late) then
					a += 0.12
					w.Run(late, math.sin(a) * 40, math.cos(a) * 40, 0.1, 20)
				end
			end
			local waited = 0
			while not (w.Row().round == rounds - 1 and w.Row().phase == "rest") and waited < 300 do
				w.Live(0.5)
				waited += 0.5
			end
			w.Go(late, 0, -20)
			w.Until("feast", 90, runs)
			local first = w.Bag:Count(late, "star")
			expect(first > 0 and first < w.Config.PAYS).toBe(true)
			w.Until("play", 60, runs)
			w.Until("feast", 300, runs)
			w.Live(0.2)
			print("last round only", first, "then a whole match", w.Bag:Count(late, "star") - first)
			expect(w.Bag:Count(late, "star") >= w.Config.PAYS - 60).toBe(true)
		end)

		-- What the Hills do after the last pull (hills/server/init.luau, photo): everybody who helped has the lights of the picture for 90
		-- seconds, wherever he is, unless Mount has him; then they are taken back with "stay".
		it("18. the picture of a Hill does not end the round on the lawn", function()
			local w = PlaysWorld(t, {})
			local p = w.Join(0, 20)
			w.Until("play", 40)
			expect({ w.Plays:In(p), w.Big:Givers(p) == nil }).toEqual({ "toon", true })
			expect(w.Mount:Busy(p)).toBe(nil) -- so the Hills do not leave her out
			w.Big:Play(p, 8, "hill")
			w.Live(2)
			w.Big:Play(p, nil, "stay")
			w.Live(1)
			expect(w.Plays:In(p)).toBe("toon")
			print("in the round, lights of the round:", w.Big:Givers(p) == nil, "free", w.Big:Free(p))
			expect(w.Big:Givers(p)).toBe(nil)
		end)

		-- A whole match on a phone whose player never touches it. slow = seconds from picture to picture; the server runs as always.
		local seen: { [number]: any } = {} -- one match for two cases: it takes a while
		local function idle(slow: number, whole: boolean?)
			if seen[slow] then
				return seen[slow]
			end
			local g = PlaysPhone(t, {})
			local h, thrown, out = g.w.h, 0, nil
			local key = "u" .. g.p.UserId
			local function live(seconds)
				for _ = 1, math.ceil(seconds / slow) do
					for _ = 1, math.max(1, math.round(slow / 0.1)) do
						h.adapters.advance(slow / math.max(1, math.round(slow / 0.1)))
						h.adapters._step()
					end
					g.c.world:Frame(slow)
				end
			end
			local waited, flew, since = 0, false, 0
			while g.w.Row().phase ~= "play" and waited < 40 do
				live(0.5)
				waited += 0.5
			end
			if not whole then
				live(4)
				g.w.Plays:_lawn("toon").play:_hold(key, h.kernel.Clock.Unix())
				live(1)
				g.w.Plays:_lawn("toon").play:_sneeze(h.kernel.Clock.Unix())
				thrown, flew = 1, true
			end
			local stars = g.w.Bag:Count(g.p, "star")
			waited = 0
			while g.w.Row().phase ~= "feast" and waited < 300 do
				live(0.5)
				waited += 0.5
				local fly = g.w.Row().now and g.w.Row().now.fly
				local flies = fly and fly.key == key or false
				thrown += if flies and not flew then 1 else 0
				flew = flies
				since = if thrown > 0 then since + 0.5 else 0
				if not whole and since > 7 then
					break -- the flight, the cushion and the way back have been seen
				end
				if not out and not g.w.Plays:In(g.p) then
					out = waited
					break
				end
			end
			live(0.5)
			seen[slow] = {
				thrown = thrown,
				out = out,
				stars = g.w.Bag:Count(g.p, "star") - stars,
				ran = (g.w.Plays:_lawn("toon").bodies[key] or {}).ran,
			}
			return seen[slow]
		end
		-- Told by the lane "start", checked here: from the meadow beside it straight towards its middle, as a child runs.
		for _, land in { "toon", "plush", "jelly" } do
			long("17. one can run onto the lawn of " .. land, function()
				local g = PlaysPhone(t, { land = land, x = 0, z = -88 })
				g.Live(1)
				local from = g.Mount:Place().Position
				g.Live(9, function()
					local at = g.Mount:Place().Position
					g.Thumb(g.w.at.x - at.X, g.w.at.z - at.Z)
				end)
				local at = g.Mount:Place().Position
				local r = math.sqrt((at.X - g.w.at.x) ^ 2 + (at.Z - g.w.at.z) ^ 2)
				print(land, "grass at", g.w.at.y, "she began at", from.Y, "is at", at.Y, "from the middle", r)
				expect(r < 40).toBe(true)
				expect(g.w.Plays:_lawn(land):_on(g.p)).toBe(true)
			end)
		end

		long("9. whoever never touches the thumb is paid nothing", function()
			local was = idle(0.1, true)
			print("never touched: thrown", was.thrown, "out", was.out, "ran", was.ran, "stars", was.stars)
			expect(was.stars).toBe(0)
		end)
		long("control 11: at ten pictures a second she is still in after she has been thrown", function()
			local was = idle(0.1, true)
			expect(was.thrown > 0).toBe(true)
			expect(was.out).toBe(nil)
		end)
		long("11. at two pictures a second she is still in after she has been thrown", function()
			local was = idle(0.5) -- a phone so slow is never caught by itself, so the ball is put into her hands
			print("two pictures a second: thrown", was.thrown, "out", was.out)
			expect(was.thrown > 0).toBe(true)
			expect(was.out).toBe(nil)
		end)
	end)

	-- ─── care ────────────────────────────────────────────────────────────────────────

	describe("care", function()
		local Config = t.Shared("Care", "Config")
		local Firsts = t.Content("Firsts")

		for _, goes in { false, true } do
			local name = if goes
				then "5. whoever lost her line in the middle and comes back is thanked for the whole meal"
				else "control 5: whoever stays is thanked"
			it(name, function()
				local w = CareWorld(t, { n = 2 })
				local stars = w.Bag:Count(w.players[1], "star")
				w.Play(40)
				expect(w.See().stage).toBe("play")
				if goes then
					w.players[1] = w.h:Rejoin(w.players[1], 0)
					w.h:Advance(0.5)
					local x, z = t.Shared("Care", "Site").out(w.site, w.me[1].x, w.me[1].z)
					w.Mount:Put(w.players[1], x, w.Land:Height(x, z), z, "spec")
				end
				expect(w.Play(260) ~= nil).toBe(true)
				w.h:Advance(1)
				local got = w.Bag:Count(w.players[1], "star") - stars
				print("care, goes", goes, "stars", got)
				expect(got >= Config.LEAST).toBe(true)
				expect(w.h:LastEvent(w.players[1], "Care.Thanks") ~= nil).toBe(true)
			end)
		end

		for _, rises in { false, true } do
			local name = if rises
				then "6. what was finished after the sun has risen shines as well"
				else "control 6: what was finished shines"
			it(name, function()
				local w = CareWorld(t, { key = "g_toon_2" }) -- the gong wakes the first one at just that sunrise
				local function sun(ahead)
					return Firsts.sun(w.h.adapters.Clock.Unix() + ahead)
				end
				if rises then
					while sun(0) == sun(50) do
						w.h:Advance(1)
					end
				end
				local see = w.Care:Need(w.land, w.key, "breakfast")
				if rises then -- it is being played when the sun rises
					w.Play(45)
					expect({ see.stage, sun(0) }).toEqual({ "play", see.sun })
				end
				expect(w.Play(260) ~= nil).toBe(true)
				if rises then
					expect(sun(0) ~= see.sun).toBe(true)
				end
				w.h:Advance(3)
				expect({ w.See().stage, w.See().kind }).toEqual({ "shines", "breakfast" })
			end)
		end

		it("7. whoever is in a round already keeps its lights when she runs through the ring", function()
			local w = CareWorld(t)
			local p, me = w.players[1], w.me[1]
			local x, z = t.Shared("Care", "Site").out(w.site, me.x, me.z)
			w.Mount:Put(p, -900, 0, 900, "spec")
			w.h:Advance(1)
			w.Big:Play(p, 7, "chords")
			w.Mount:Put(p, x, w.Land:Height(x, z), z, "spec")
			w.h:Advance(1)
			expect(w.Big:Free(p)).toBe(7)
			w.Mount:Put(p, -900, 0, 900, "spec")
			w.h:Advance(1)
			expect(w.Big:Givers(p)).toBe(nil) -- and is still in it when she has left the ring
		end)

		it("8. after a fight inside the ring she has the equal lights again", function()
			local w = CareWorld(t)
			local p = w.players[1]
			w.h:Advance(0.5)
			expect(w.Big:Free(p)).toBe(Config.LIGHTS)
			expect(w.Mount:Take(p, "ring")).toBe(true)
			w.Big:Play(p, 3, "ring")
			w.h:Advance(2)
			w.Big:Play(p, nil, "ring")
			w.Mount:Give(p, "ring")
			w.h:Advance(2)
			expect(w.Big:Free(p)).toBe(Config.LIGHTS)
		end)
	end)

	-- ─── warm ────────────────────────────────────────────────────────────────────────

	describe("warm", function()
		local Config = t.Shared("Warm", "Config")
		-- Two are there when she is warm: one lays a hand on her, the other stands a hundred studs away and has put the phone down.
		local function hour()
			local h = t.TestKernel.new({
				systems = {
					"big",
					"bag",
					"land",
					"friends",
					"mount",
					"wild",
					"hold",
					"story",
					"home",
					"nests",
					"hills",
					"warm",
				},
				startTime = 1_800_000_720,
			})
			local w = { h = h, Warm = h:System("Warm"), Mount = h:System("Mount"), Bag = h:System("Bag") }
			w.hand, w.asleep = h:Join(), h:Join()
			for _, p in { w.hand, w.asleep } do
				h:System("Friends"):Join(p, { line = "budling", stuff = "ink", way = "giveBack", start = 1 })
			end
			h:Advance(200)
			local see = w.Warm:Come("toon", 1)
			for p, far in { [w.hand] = 12, [w.asleep] = 100 } do
				local x, z = see.x + far, see.z
				w.Mount:Put(p, x, h:System("Land"):Height(x, z), z, "test")
			end
			local waited = 0
			while w.Warm:Now().phase ~= "call" and waited < 1500 do
				h:Advance(1)
				waited += 1
			end
			expect(h:Invoke(w.hand, "Warm.Glow", {}).ok).toBe(true)
			w.stars = { hand = w.Bag:Count(w.hand, "star"), asleep = w.Bag:Count(w.asleep, "star") }
			h:Advance(Config.CALL + 2)
			expect(w.Warm:Now().phase).toBe("rise")
			return w
		end
		it("control 3: whoever had a hand on her goes up and is paid", function()
			local w = hour()
			expect(w.Mount:Busy(w.hand)).toBe("warm")
			w.h:Advance(Config.RISE + 1)
			expect(w.Bag:Count(w.hand, "star") - w.stars.hand).toBe(Config.PAY.trip)
		end)
		it("3. whoever only stood near is not paid for it", function()
			local w = hour()
			print("carried without a hand on her:", w.Mount:Busy(w.asleep))
			w.h:Advance(Config.RISE + 1)
			expect(w.Bag:Count(w.asleep, "star") - w.stars.asleep).toBe(0)
		end)
		it("12. her star stands over the land for one day of the land", function()
			expect(Config.STAR).toBe(Lands.DAY)
		end)
	end)

	-- ─── kites ───────────────────────────────────────────────────────────────────────

	describe("kites", function()
		local Config, Spot = t.Shared("Kites", "Config"), t.Shared("Kites", "Spot")
		local function hill(more: { string }?)
			local systems = { "big", "bag", "land", "friends", "mount", "wild", "hold", "home", "nests" }
			for _, id in more or {} do
				table.insert(systems, id)
			end
			table.insert(systems, "kites")
			local h = t.TestKernel.new({ systems = systems })
			local w = { h = h, Kites = h:System("Kites"), Mount = h:System("Mount"), Big = h:System("Big") }
			w.Bag = h:System("Bag")
			function w.Puts(player, side)
				local x, z = Spot.at(Config.HILLS.toon, side, 0)
				w.Mount:Put(player, x, h:System("Land"):Height(x, z), z, "test")
			end
			function w.Live(seconds, fn)
				for _ = 1, seconds * 10 do
					if fn then
						fn()
					end
					h:Advance(0.1)
				end
			end
			return w
		end

		it("2. whoever holds a rope and does nothing gets no star", function()
			local w = hill()
			w.Kites:Blow("toon", Config.LONG, "breeze", 7)
			local p = w.h:Join()
			w.h:Advance(1)
			w.Puts(p, 0)
			w.Live(2)
			expect(w.Kites:Of(p) ~= nil).toBe(true)
			local stars = w.Bag:Count(p, "star")
			w.Live(Config.LONG + 2)
			expect(w.Kites:Of(p)).toBe(nil)
			print("held a rope and did nothing:", w.Bag:Count(p, "star") - stars, "stars")
			expect(w.Bag:Count(p, "star") - stars).toBe(0)
		end)

		for _, hides in { false, true } do
			local name = if hides
				then "13. two who have hidden each other do not rub noses"
				else "control 13: two who are near each other do"
			it(name, function()
				local w = hill({ "hud" })
				local a, b, met = w.h:Join(), w.h:Join(), 0
				w.h.kernel.Bus:Subscribe("Kites.Nosed", function(player)
					met += if player == a then 1 else 0
				end)
				w.h:Advance(1)
				if hides then
					w.h:Call(a, "Hud.Hide", { user = b.UserId })
				end
				w.Kites:Blow("toon", 200, "breeze", 7)
				w.Puts(a, 0)
				w.Puts(b, Spot.offset(2))
				w.Live(1.5)
				w.h:Call(a, "Kites.Stand", { x = 9 })
				w.h:Call(b, "Kites.Stand", { x = -9 })
				w.Live(14, function()
					for _, p in { a, b } do
						local lead = w.Mount:Lead(p)
						if w.Big:Size(lead) ~= 1 then
							w.Big:SetSize(p, lead, 1)
						end
					end
				end)
				expect(met).toBe(if hides then 0 else 1)
			end)
		end

		it("14. a peg does not take somebody who is in a round of something else", function()
			local w = hill()
			w.Kites:Blow("toon", 60, "breeze", 7)
			local p = w.h:Join()
			w.h:Advance(1)
			w.Big:Play(p, 5, "chords")
			w.Puts(p, 0)
			w.Live(2)
			expect(w.Big:Free(p)).toBe(5)
		end)
	end)
end
