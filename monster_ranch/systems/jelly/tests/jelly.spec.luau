-- The law of the lagoon as numbers: in time one flies higher, late one still bounces, and every landing lies on a beat.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local Beat, Bounce = t.Shared("Jelly", "Beat"), t.Shared("Jelly", "Bounce")
	local Clock, Toys = t.Shared("Jelly", "Clock"), t.Shared("Jelly", "Toys")
	local ZERO = { x = 0, y = 0, z = 0 }

	describe("Jelly: the beat", function()
		it("is kind to thumbs and hard on hammering", function()
			expect(Beat.good(Beat.off(7.28))).toBe(true)
			expect(Beat.good(Beat.off(7.72))).toBe(true)
			expect(Beat.good(Beat.off(7.5))).toBe(false)
			expect(Beat.fresh(nil, 3)).toBe(true)
			expect(Beat.fresh(3, 3.4)).toBe(false)
			expect(Beat.fresh(3, 3.9)).toBe(true)
			expect(Beat.passed(7.9, 8.1, 8)).toBe(true)
			expect(Beat.passed(8.1, 9, 8)).toBe(false)
		end)
	end)

	describe("Jelly: the bounce", function()
		it("knows jelly from glass, and jelly toys of other lands", function()
			expect(Bounce.skin("jelly/gum")).toBe(Bounce.JELLY)
			expect(Bounce.skin("jelly/bell")).toBe(Bounce.JELLY)
			expect(Bounce.skin("toon/tree@jelly")).toBe(Bounce.JELLY)
			expect(Bounce.skin("jelly/plate")).toBe(nil)
			expect(Bounce.skin("toon/rock")).toBe(nil)
		end)
		it("climbs in time, sinks without, and never goes higher than 130", function()
			for size = 0, 3 do
				local high = Bounce.OWN[size + 1]
				for _ = 1, 20 do
					local more = Bounce.next(high, true, Bounce.JELLY, size)
					expect(more > high or more == Bounce.MOST).toBe(true)
					high = more
				end
				expect(high).toBe(130)
				local count = 0
				while high do
					local less = Bounce.next(high, false, Bounce.JELLY, size)
					expect(less == nil or less < high).toBe(true)
					high = less
					count += 1
				end
				expect(count > 3 and count < 45).toBe(true)
			end
		end)
		it("the cake is reached by falling: three or four taps from slice to slice", function()
			local tops = { 30, 60, 95, 140 }
			for i = 1, 3 do
				local high, taps = tops[i], 0
				while high < math.min(tops[i + 1], 130) do
					high = Bounce.next(high, true, Bounce.WATER, 1)
					taps += 1
				end
				expect(taps <= 4).toBe(true)
			end
		end)
		it("lands on a beat, whatever the height, and is no faster than mount allows", function()
			for _, high in { 2, 5, 14, 40, 90, 130 } do
				for _, beat in { 10, 10.2, 10.49, 10.51, 10.9 } do
					local flight = Bounce.flight(beat, high, ZERO)
					expect(flight.till % 1).toBe(0)
					expect(flight.till - beat >= 0.75).toBe(true)
					local best, last, fastest = 0, 0, 0
					for i = 1, 400 do
						local at = beat + (flight.till - beat) * i / 400
						local _, y = Bounce.at(flight, at)
						fastest =
							math.max(fastest, (y - last) / ((flight.till - beat) / 400 / Beat.PER_SECOND))
						best, last = math.max(best, y), y
					end
					expect(math.abs(best - high) < 0.05).toBe(true)
					expect(math.abs(last) < 1e-6).toBe(true)
					expect(fastest < 166).toBe(true)
				end
			end
		end)
		it("goes from one gumdrop to the next, up and down", function()
			for _, to in { { x = 0, y = 12, z = -25 }, { x = 5, y = -20, z = 40 } } do
				local flight = Bounce.flight(4, 30, ZERO, to)
				local x, y, z = Bounce.at(flight, flight.till)
				expect(math.abs(x - to.x) + math.abs(y - to.y) + math.abs(z - to.z) < 1e-6).toBe(true)
				local best = 0
				for i = 0, 200 do
					local _, h = Bounce.at(flight, 4 + (flight.till - 4) * i / 200)
					best = math.max(best, h)
				end
				expect(math.abs(best - 30) < 0.05).toBe(true)
				expect(Bounce.judge(flight, flight.till - 0.25)).toBe(true)
				expect(Bounce.judge(flight, flight.till + 0.4)).toBe(false)
			end
		end)
	end)

	describe("Jelly: what happens by itself", function()
		it("Medusa opens her mouth only between two bubbles", function()
			for beat = 0, 63, 0.25 do
				if Clock.open(beat) then
					expect(Clock.gum(beat)).toBe(0)
				end
				expect(Clock.pulse(beat) >= 0 and Clock.pulse(beat) <= 1).toBe(true)
			end
			expect(Clock.pulse(8.35) > 0.99).toBe(true)
			expect(Clock.gum(15.99) > 0.99).toBe(true)
		end)
		it("the wave of the cow passes everybody once, the near ones first", function()
			for _, far in { 5, 120, 280 } do
				local hits, at = 0, nil
				local was = 0
				for i = 1, 480 * 10 do
					local now = i / 10
					if Clock.washed(was, now, far) > 0 then
						hits += 1
						at = at or now
						expect(math.abs((Clock.wave(now) or 0) - far) <= Clock.RUN * 0.11).toBe(true)
					end
					was = now
				end
				expect(hits).toBe(2)
				expect(at > 12 and at < 22).toBe(true)
			end
			expect((Clock.cow(3))).toBe("wiggles")
			expect((Clock.cow(10))).toBe("dives")
			expect((Clock.cow(200))).toBe("waits")
		end)
		it("the Long Breath comes when the wonders say so, and she gives everything back", function()
			local Wonders, at = t.Content("Wonders"), 1_800_000_000
			expect(Clock.breath(at + 100)).toBe(0)
			Wonders.Force("toon", at)
			expect(Clock.breath(at + 100)).toBe(0)
			Wonders.Force("jelly", at)
			expect(Clock.breath(at - 1)).toBe(0)
			local was = 0
			for second = 0, Clock.LONG + 5 do
				local now = Clock.breath(at + second)
				expect(now >= 0 and now <= 1 and math.abs(now - was) < 0.1).toBe(true)
				was = now
			end
			expect(Clock.breath(at + 100)).toBe(1)
			expect(Clock.breath(at + Clock.LONG + 1)).toBe(0)
			Wonders.Force(nil)
		end)
	end)

	describe("The lagoon's own hours", function()
		it(
			"in sugar drizzle a tap goes half as high again, a miss costs nothing, and nobody flies off",
			function()
				local Bounce = t.Shared("Jelly", "Bounce")
				for size = 0, 3 do
					local own = Bounce.OWN[size + 1]
					local dry = Bounce.next(own, true, Bounce.JELLY, size)
					local sweet = Bounce.next(own, true, Bounce.JELLY, size, true)
					expect(math.abs(sweet - math.min(dry * 1.5, Bounce.MOST)) < 0.01).toBe(true)
					local high = own
					for _ = 1, 20 do
						high = Bounce.next(high, false, Bounce.JELLY, size, true)
					end
					expect(high).toBe(own)
					for _ = 1, 20 do
						high = Bounce.next(high, true, Bounce.JELLY, size, true)
					end
					expect(high).toBe(Bounce.MOST)
				end
			end
		)
		it("at dusk one head yawns after another, and none at any other hour", function()
			local Clock, Lands = t.Shared("Jelly", "Clock"), t.Content("Lands")
			local first = {}
			for tick = 0, 24 * 600 do
				local hour = tick / 600
				for n = 1, 4 do
					local wide = Clock.yawn(hour, n)
					expect(wide >= 0 and wide <= 1).toBe(true)
					if wide > 0 then
						first[n] = first[n] or hour
						expect(hour > 19 and hour < 20).toBe(true)
					end
				end
			end
			for n = 2, 4 do
				local gap = (first[n] - first[n - 1]) * Lands.DAY / 24
				expect(math.abs(gap - Clock.NEXT) < 0.3).toBe(true)
			end
		end)
	end)

	describe("Jelly: toys", function()
		it("five gumdrops in time end over the gate, a miss costs a bounce and not the way", function()
			local run = Toys.steps()
			local at, throws = 1, 0
			for i = 1, 6 do
				local to = Toys.step(run, at, i ~= 3)
				if to then
					at = to
					throws += 1
				end
			end
			expect(at).toBe(Toys.OVER)
			expect(throws).toBe(5)
			expect(Toys.step(run, 9, true)).toBe(nil)
		end)
		it("a gallop over the bridge plays the song, from either side; a stumble does not", function()
			local ribs = { -52, -26, 0, 26, 52 }
			local function ride(from, to, speed)
				local run, songs, notes = Toys.harp(), 0, 0
				local x, beat = from, 0.3
				local way = if to > from then 1 else -1
				while (to - x) * way > 0 do
					local nextX = x + way * speed / 30
					beat += Beat.PER_SECOND / 30
					for _, rib in Toys.between(ribs, x, nextX) do
						local got = Toys.pluck(run, rib, beat)
						notes += 1
						songs += if got.song then 1 else 0
					end
					x = nextX
				end
				return songs, notes
			end
			expect((ride(-80, 80, 52))).toBe(1)
			expect((ride(80, -80, 60))).toBe(1)
			expect((ride(-80, 80, 20))).toBe(0)
			local _, notes = ride(-80, 80, 20)
			expect(notes).toBe(5)
		end)
	end)

	describe("The piano in the frog", function()
		local Piano = t.Shared("Jelly", "Piano")
		it("has seven keys with gaps between them", function()
			for key = 1, 7 do
				expect(Piano.key(Piano.x(key))).toBe(key)
				expect(Piano.key(Piano.x(key) + 1.9)).toBe(key)
				expect(Piano.key(Piano.x(key) + 3.5)).toBe(nil)
			end
			expect(Piano.key(-40)).toBe(nil)
		end)
		it("four notes and a bar of nothing are a tune, eight are one at once, three are none", function()
			local run = Piano.new()
			for i, key in { 1, 3, 3, 5 } do
				Piano.press(run, key, 10 + i)
				expect(Piano.done(run, 10 + i)).toBe(nil)
			end
			expect(Piano.done(run, 17)).toBe(nil)
			expect(Piano.done(run, 18)).toEqual({ { 1, 0 }, { 3, 2 }, { 3, 4 }, { 5, 6 } })
			for i = 1, 8 do
				Piano.press(run, i % 7 + 1, 20 + i * 0.1) -- faster than any song: still one after the other
			end
			local tune = Piano.done(run, 21)
			expect(#tune).toBe(8)
			expect(Piano.valid(tune)).toBe(true)
			for i = 1, 3 do
				Piano.press(run, i, 30 + i)
			end
			expect(Piano.done(run, 40)).toBe(nil)
			expect(#run.notes).toBe(0)
		end)
		it("he hums every note once a round, and only what is a tune", function()
			expect(Piano.valid(Piano.FIRST)).toBe(true)
			local heard = {}
			for frame = 1, 60 * 16 do
				local beat = 640 + frame / 30
				for _, key in Piano.due(Piano.FIRST, beat - 1 / 30, beat) do
					table.insert(heard, key)
				end
			end
			expect(#heard).toBe(#Piano.FIRST)
			for _, bad in
				{
					{},
					{ { 1, 0 }, { 2, 1 }, { 3, 2 } },
					{ { 1, 0 }, { 8, 1 }, { 3, 2 }, { 3, 3 } },
					{ { 1, 0 }, { 2, 0 }, { 3, 2 }, { 3, 3 } },
					{ { 1, 1 }, { 2, 2 }, { 3, 3 }, { 3, 4 } },
				}
			do
				expect(Piano.valid(bad)).toBe(false)
			end
		end)
	end)

	describe("The toe in the sock", function()
		local Toe = t.Shared("Jelly", "Toe")
		local Bounce = t.Shared("Jelly", "Bounce")
		it(
			"another one every day, each on its own beats, and every one can be tickled five times running",
			function()
				local seen = {}
				for day = 0, 4 do
					seen[Toe.today(day)] = true
				end
				expect(#seen).toBe(5)
				local spot = { x = 0, y = 0, z = 0 }
				for n = 1, Toe.COUNT do
					-- A tap is two beats and touches it in their middle, no tap is one: look one beat ahead.
					local run, beat, count = Toe.new(), 100, 0
					while count < Toe.TICKLES and beat < 160 do
						local tap = Toe.out(n, beat + 1) > 0.9
						local flight = Bounce.flight(beat, if tap then Toe.HIGH else Toe.HOP, spot, spot)
						expect(flight.till - beat).toBe(if tap then 2 else 1)
						if tap then
							local _, y = Bounce.at(flight, beat + 1)
							expect(y >= Toe.REACH).toBe(true)
							count = Toe.tickle(run, n, beat + 1) or count
						end
						beat = flight.till
					end
					expect(count).toBe(Toe.TICKLES)
					expect(beat < 128).toBe(true)
				end
				expect(Toe.HOP < Toe.REACH).toBe(true)
			end
		)
		it("is ticklish once a peek, not when it is in, and forgets", function()
			local run = Toe.new()
			expect(Toe.tickle(run, 5, 3)).toBe(1)
			expect(Toe.tickle(run, 5, 3.1)).toBe(nil)
			expect(Toe.tickle(run, 5, 4.5)).toBe(nil)
			expect(Toe.tickle(run, 5, 6)).toBe(2)
			expect(Toe.tickle(run, 5, 35)).toBe(1)
		end)
		it("five toes are a foot", function()
			local mask, new = 0, false
			for n = 1, 5 do
				expect(Toe.whole(mask)).toBe(false)
				mask, new = Toe.seen(mask, n)
				expect(new).toBe(true)
			end
			expect(Toe.whole(mask)).toBe(true)
			local _, again = Toe.seen(mask, 3)
			expect(again).toBe(false)
		end)
	end)

	describe("Under the Bell", function()
		local Bell = t.Shared("Jelly", "Bell")
		it("swallows whoever falls from high up between two bubbles, but no hill", function()
			expect(Bell.swallows(1, 60, 160.5)).toBe(true)
			expect(Bell.swallows(1, 20, 160.5)).toBe(false)
			expect(Bell.swallows(1, 60, 165)).toBe(false)
			expect(Bell.swallows(3, 90, 160.5)).toBe(false)
		end)
		it("a chain of pearls from the floor to the bubble, each within one bounce of the last", function()
			local before
			for n, one in Bell.PEARLS do
				expect(Bell.pearl(one.x, one.y, one.z)).toBe(n)
				expect(math.sqrt(one.x ^ 2 + one.z ^ 2) + Bell.WIDE < Bell.R).toBe(true)
				if before then
					local far = math.sqrt((one.x - before.x) ^ 2 + (one.z - before.z) ^ 2)
					expect(far > 2 * Bell.WIDE and far < 45).toBe(true)
					expect(one.y > before.y).toBe(true)
				end
				before = one
			end
			expect(Bell.BUBBLE.y < Bell.HIGH - Bell.BUBBLE.r).toBe(true)
		end)
		it("a miss costs a bounce, the second one the pearl, and the floor brings all back", function()
			local run = Bell.new()
			expect(Bell.touch(run, 4, true)).toBe(5)
			expect(Bell.touch(run, 5, false)).toBe(nil)
			expect(Bell.gone(run, 5)).toBe(false)
			expect(Bell.touch(run, 5, false)).toBe(nil)
			expect(Bell.gone(run, 5)).toBe(true)
			Bell.floor(run)
			expect(Bell.gone(run, 5)).toBe(false)
			expect(Bell.touch(run, #Bell.PEARLS, true)).toBe(#Bell.PEARLS + 1)
		end)
	end)
end
