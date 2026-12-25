-- Hot Big with the real client on a small phone, from the first paw on the lawn to the picture at the end.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	describe("Hot Big on a phone", function()
		it("is played with one thumb from beginning to end", function()
			local g = require("./Phone")(t, {})
			local w, c, key = g.w, g.c, "u" .. g.p.UserId
			g.Live(2)
			expect(g.Plays:View("toon") ~= nil).toBe(true)
			g.Until("play", 25)
			expect(g.Plays:In()).toBe("toon")
			local held, flew, most, fastest, was = 0, 0, 0, {}, nil
			local seconds = g.Until("feast", 260, function()
				g.Play()
				w.Row().round = 3 -- one round is enough here; the server spec plays all three
				local state = w.Row().now
				local at = g.Mount:Place().Position
				if state and state.hold and state.hold.key == key then
					held += 1
					local size = g.Mount:Size()
					most = math.max(most, size)
					if was then
						fastest[size] = math.max(fastest[size] or 0, (at - was).Magnitude * 20)
					end
				end
				if g.Mount:Busy() == "plays" then
					flew = math.max(flew, at.Y - w.at.y)
				end
				was = at
				local r = math.sqrt((at.X - w.at.x) ^ 2 + (at.Z - w.at.z) ^ 2)
				if g.Mount:Busy() ~= "plays" and flew == 0 and r > w.Config.PLAY + 3 then
					error("ran off the lawn: " .. r)
				end
			end)
			print(
				string.format(
					"  phone: %.0f s, had it %.0f s, largest %d, flew %.0f high",
					seconds,
					held / 20,
					most,
					flew
				),
				fastest[0],
				fastest[1],
				fastest[2],
				fastest[3]
			)
			for who, one in w.Row().who do
				print("    ", who, one.points)
			end
			expect(held > 40).toBe(true)
			g.Live(4)
			expect(g.Mount:Busy()).toBe("plays") -- the picture
			g.Until("call", 12)
			g.Live(1)
			expect(g.Mount:Busy()).toBe(nil)
			expect(g.Plays:In()).toBe(nil)
			expect(w.h:LastEvent(g.p, "Plays.Paid") ~= nil).toBe(true)
			expect(c:Problems({ "^%[Kit%]" })).toEqual({})
		end)
	end)
end
