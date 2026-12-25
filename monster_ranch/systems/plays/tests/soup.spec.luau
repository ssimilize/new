-- The floor is soup: what floats as numbers, and matches on the server.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")

	-- She plays as a child would: on the next thing further in, and stands there.
	local function hops(w, p, Soup)
		local goal, till = nil, 0
		return function(now)
			local play = w.Plays:_lawn(w.land).play
			if w.Row().phase ~= "play" or not play or not play.start or play.done then
				return
			end
			local at = now - play.start
			local x, z = w.At(p)
			local on = Soup.on(x, z, at, function(n)
				return play:_size(n)
			end)
			if now > till then
				till = now + 1.5
				goal = play:_inward(x, z, at, on)
			end
			local gx, gz = Soup.thing(goal, at + 0.1)
			w.Run(p, gx, gz, 0.1, if on then 20 else 13)
		end
	end

	describe("Soup", function()
		World(t)
		local Soup = t.Shared("Plays", "Games.Soup")
		it("rises in four steps and stays inside its bowl", function()
			local last = 0
			for s = 0, Soup.LONG * 10 do
				local level = Soup.level(s / 10)
				expect(level >= last - 1e-9 and level < 9).toBe(true)
				last = level
			end
			expect(math.abs(last - Soup.STEPS[4]) < 1e-6).toBe(true)
		end)
		it("lets everything that floats stay on the lawn, and never two of one ring touch", function()
			for s = 0, Soup.LONG do
				for a, one in Soup.THINGS do
					local x, z = Soup.thing(a, s)
					expect(math.sqrt(x * x + z * z) + Soup.radius(2, s) < 54).toBe(true)
					for b, other in Soup.THINGS do
						if b > a and one.r == other.r then
							local ox, oz = Soup.thing(b, s)
							expect((x - ox) ^ 2 + (z - oz) ^ 2 > (2 * Soup.radius(1, s)) ^ 2).toBe(true)
						end
					end
				end
			end
		end)
	end)

	describe("Three soups", function()
		it("are played by folk and one child, and somebody is carried up", function()
			local w = World(t, { game = "soup" })
			local Soup = t.Shared("Plays", "Games.Soup")
			local p = w.Join(10, 30)
			local had = w.Bag:Count(p, "star")
			w.Until("play", 30)
			local lawn, up, under, pops = w.Plays:_lawn("toon"), {}, 0, 0
			local play, round = hops(w, p, Soup), 0
			local seconds = w.Until("feast", 300, function(now)
				play(now)
				local state = w.Row().now
				if state and state.saved and w.Row().round ~= round then
					round = w.Row().round
					local n = 0
					for _ in state.saved do
						n += 1
					end
					for _ in state.pops do
						pops += 1
					end
					table.insert(up, n)
				end
				if lawn.play and lawn.play.sink then
					for _, s in lawn.play.sink do
						under = math.max(under, s)
					end
				end
			end)
			print(
				string.format(
					"  soup: %.0f s, carried up %s, bubbles %d, deepest %.2f",
					seconds,
					table.concat(up, " "),
					pops,
					under
				)
			)
			expect(#up).toBe(3)
			expect(math.max(table.unpack(up)) > 0).toBe(true)
			expect(w.Bag:Count(p, "star") > had).toBe(true)
		end)
		it("throws out whoever stands in it, and does not carry her", function()
			local w = World(t, { game = "soup" })
			local p = w.Join(2, 2) -- in the middle, where nothing floats
			w.Until("play", 30)
			local key = "u" .. p.UserId
			w.Live(14, function()
				w.Go(p, 1, 1)
			end)
			expect(w.Row().now.pops[key] ~= nil).toBe(true)
			w.Until("rest", 60, function()
				w.Go(p, 1, 1)
			end)
			expect(w.Row().who[key].points).toBe(0)
		end)
		it("lets her make what she stands on larger, with lights of her own, and gives them back", function()
			local w = World(t, { game = "soup" })
			local Soup = t.Shared("Plays", "Games.Soup")
			local p = w.Join(10, 30)
			w.Until("play", 30)
			w.Live(1)
			local play = w.Plays:_lawn("toon").play
			local x, z = Soup.thing(1, w.h.kernel.Clock.Unix() - play.start)
			w.Go(p, x, z)
			w.h:Advance(0.1)
			local free = w.Big:Free(p)
			local ok, why = w.Big:SetSize(p, "l_toon_1", 2, true)
			expect({ ok, why }).toEqual({ true })
			expect(w.Big:Free(p) < free).toBe(true)
			expect(play:_size(1)).toBe(2)
			w.Until("rest", 60)
			w.Until("play", 20)
			expect(w.Big:Size("l_toon_1")).toBe(1)
			expect(w.Big:Free(p)).toBe(free)
		end)
	end)
end
