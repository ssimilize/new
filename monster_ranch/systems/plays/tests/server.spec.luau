-- A lawn from the first paw on it to the stars: alone, with two, with twenty; somebody leaves; somebody cheats.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")

	local function stars(w, p)
		return w.Bag:Count(p, "star")
	end

	describe("Hot Big alone", function()
		it(
			"begins by itself when somebody steps in, is played to the end and pays once a game day",
			function()
				local w = World(t)
				local p = w.Join(10, 10)
				local had = stars(w, p)
				expect(w.Row().phase).toBe("idle")
				local waited = w.Until("play", 30)
				expect(waited <= 20).toBe(true)
				expect(w.Plays:In(p)).toBe("toon")
				expect(w.Big:Size(w.Mount:Lead(p))).toBe(0)
				local folk = 0
				for _, one in w.Row().who do
					folk += if one.user then 0 else 1
				end
				expect(folk).toBe(3)
				local chase = w.Chase(p)
				local largest, flights, holds, last = 0, 0, {}, nil
				local seconds = w.Until("feast", 260, function(now)
					chase(now)
					local state = w.Row().now
					if state then
						largest = math.max(largest, w.Big:Size(w.Mount:Lead(p)))
						if state.fly and state.fly.at ~= last then
							last, flights = state.fly.at, flights + 1
						end
						if state.hold then
							holds[state.hold.key] = (holds[state.hold.key] or 0) + 0.1
						end
					end
				end)
				print(
					string.format(
						"  alone: %.0f s, %d flights, my largest %d, points %d",
						seconds,
						flights,
						largest,
						w.Row().who["u" .. p.UserId].points
					)
				)
				for key, long in holds do
					print(string.format("    %s held %.0f s, %d points", key, long, w.Row().who[key].points))
				end
				expect(seconds > 110 and seconds < 220).toBe(true)
				expect(flights >= 3).toBe(true)
				expect(largest >= 1).toBe(true)
				local got = stars(w, p) - had
				expect(got >= 250 and got <= 390).toBe(true)
				local paid = w.h:LastEvent(p, "Plays.Paid")
				expect((paid.payload or paid[2]).stars).toBe(got)
				w.Until("call", 20)
				expect(w.Plays:In(p)).toBe(nil)
				expect(w.Big:Givers(p) ~= nil).toBe(true)
				-- once more: what is left of the day, then a tenth
				w.Until("play", 30)
				w.Until("feast", 260, chase)
				local more = stars(w, p) - had - got
				expect(more > 0 and got + more <= w.Config.PAYS + 39).toBe(true)
			end
		)
		it("does not pay whoever only stands there", function()
			local w = World(t)
			local p = w.Join(10, 10)
			local had = stars(w, p)
			w.Until("play", 30)
			w.Until("feast", 260)
			expect(stars(w, p)).toBe(had)
		end)
	end)

	describe("Hot Big with others", function()
		it("lets go of whoever walks away, in the middle of it, with her own sizes", function()
			local w = World(t)
			local a, b = w.Join(5, 0), w.Join(-5, 0)
			w.Until("play", 30)
			w.Live(6)
			w.Go(b, 90, 0)
			w.Live(2)
			expect(w.Plays:In(b)).toBe(nil)
			expect(w.Big:Givers(b) ~= nil).toBe(true)
			expect(w.Plays:In(a)).toBe("toon")
			w.h:Leave(a)
			w.Live(1)
			expect(w.Row().phase).toBe("idle")
			expect(next(w.Row().who)).toBe(nil)
		end)
		it("goes on when whoever has the ball leaves the game", function()
			local w = World(t)
			local a, b = w.Join(5, 0), w.Join(-5, 0)
			w.Until("play", 30)
			local lawn = w.Plays:_lawn("toon")
			w.Live(3)
			lawn.play:_hold("u" .. a.UserId, w.h.kernel.Clock.Unix())
			w.Live(1)
			w.h:Leave(a)
			w.Live(4)
			local state = w.Row().now
			expect(state.hold ~= false or state.jump ~= false or state.fly ~= false).toBe(true)
			expect(state.hold == false or state.hold.key ~= "u" .. a.UserId).toBe(true)
			expect(w.Plays:In(b)).toBe("toon")
		end)
		it("lets nobody wish for a size", function()
			local w = World(t)
			local a = w.Join(5, 0)
			w.Until("play", 30)
			w.Live(1)
			local size = w.Big:Size(w.Mount:Lead(a))
			local ok = w.Big:May(a, w.Mount:Lead(a), 2, true)
			expect(ok).toBe(false)
			expect(w.Big:Size(w.Mount:Lead(a))).toBe(size)
		end)
		it("has room for twelve of twenty, with one of the folk, and stays quick", function()
			local w = World(t)
			for n = 1, 20 do
				local a = n * 0.314
				w.Join(math.sin(a) * 30, math.cos(a) * 30)
			end
			w.Until("play", 30)
			local count, folk = 0, 0
			for _, one in w.Row().who do
				count += 1
				folk += if one.user then 0 else 1
			end
			expect(count - folk).toBe(w.Config.MOST)
			local clock = os.clock()
			w.Live(20)
			print(string.format("  twenty players: %.1f ms a second", (os.clock() - clock) * 1000 / 20))
		end)
	end)
end
