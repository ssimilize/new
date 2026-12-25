-- The floor is soup with the real client on a small phone: what floats carries her, the soup slows her, the ladle takes her up.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	describe("Soup on a phone", function()
		it("is played with one thumb until the ladle and the picture", function()
			local g = require("./Phone")(t, { game = "soup" })
			local w, c = g.w, g.c
			local Soup = t.Shared("Plays", "Games.Soup")
			g.Live(2)
			g.Until("play", 25)
			local lawn = w.Plays:_lawn("toon")
			local key = "u" .. g.p.UserId
			local function on()
				local p, at = g.Mount:Place().Position, w.h.kernel.Clock.Unix() - lawn.play.start
				return Soup.on(p.X - w.at.x, p.Z - w.at.z, at, function(n)
					return lawn.play:_size(n)
				end),
					at,
					p
			end
			-- onto the nearest thing; then the thumb rests, and it carries her
			local function to(n)
				local _, at, p = on()
				local x, z = Soup.thing(n, at + 0.1)
				local dx, dz = w.at.x + x - p.X, w.at.z + z - p.Z
				if dx * dx + dz * dz < 4 then
					g.Thumb(0, 0)
				else
					g.Thumb(dx, dz)
				end
			end
			local _, now, p = on()
			local first = lawn.play:_near(p.X - w.at.x, p.Z - w.at.z, now)
			g.Live(7, function()
				to(first)
			end)
			g.Thumb(0, 0)
			expect((on())).toBe(first)
			g.Live(5)
			expect((on())).toBe(first) -- it took her along
			local _, _, stands = on()
			expect(stands.Y > w.at.y + 1.3).toBe(true)
			-- further in, from ring to ring
			local goal, till, wet = first, 0, 0
			g.Until("rest", 60, function()
				if w.Row().now and w.Row().now.saved then
					return g.Thumb(0, 0)
				end
				local n, at, q = on()
				if at > till then
					till = at + 1.5
					goal = lawn.play:_inward(q.X - w.at.x, q.Z - w.at.z, at, n)
				end
				wet += if n then 0 else 1
				return to(goal)
			end)
			print(
				string.format(
					"  phone: carried up %s, %.1f s in the soup",
					tostring(w.Row().now.saved[key]),
					wet / 20
				)
			)
			expect(w.Row().now.saved[key]).toBe(true)
			w.Row().round = 3 -- one soup is enough here
			w.Row().phase = "play"
			lawn.play.done = 0
			g.Until("feast", 5)
			g.Live(4)
			g.Until("call", 12)
			g.Live(1)
			expect(g.Mount:Busy()).toBe(nil)
			expect(c:Problems({ "^%[Kit%]" })).toEqual({})
		end)
	end)
end
