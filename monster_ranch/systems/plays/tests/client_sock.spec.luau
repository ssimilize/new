-- Sock football with the real client on a small phone: one thumb that runs into the ball, until the match is over.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	describe("Sock football on a phone", function()
		it("is played to a goal and to the picture", function()
			local g = require("./Phone")(t, { game = "sock" })
			local w, c = g.w, g.c
			local Sock = t.Shared("Plays", "Games.Sock")
			g.Live(2)
			g.Until("play", 25)
			g.Live(1)
			expect(#c:Problems({ "^%[Kit%]" })).toBe(0)
			local lawn = w.Plays:_lawn("toon")
			local key, kicks, was = "u" .. g.p.UserId, 0, nil
			-- a thumb may change her size here, and it costs the hand of the team
			expect(w.Big:SetSize(g.p, w.Mount:Lead(g.p), 1, true)).toBe(true)
			local seconds = g.Until("feast", 420, function()
				local play = lawn.play
				if w.Row().phase ~= "play" or not play or not play.ball then
					return g.Thumb(0, 0)
				end
				play.over = play.goals[1] + play.goals[2] > 0 and kicks > 2 -- one goal is enough here
				local x, z = Sock.out(w.at, play.ball.x, play.ball.z)
				local me = g.Mount:Place().Position
				g.Thumb(x - me.X, z - me.Z)
				if play.kicked[key] ~= was then
					was, kicks = play.kicked[key], kicks + 1
				end
				return nil
			end)
			print(string.format("  phone: %.0f s, %d kicks of mine", seconds, kicks))
			expect(kicks > 2).toBe(true)
			g.Live(4)
			expect(g.Mount:Busy()).toBe("plays")
			g.Until("call", 12)
			g.Live(1)
			expect(g.Mount:Busy()).toBe(nil)
			expect(w.Row().last.line ~= nil).toBe(true)
			expect(c:Problems({ "^%[Kit%]" })).toEqual({})
		end)
	end)
end
