-- Relay of lights with the real client on a small phone: one thumb, one race.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	describe("Relay on a phone", function()
		it("is run with one thumb to the finish and to the picture", function()
			local g = require("./Phone")(t, { game = "relay" })
			local w, c = g.w, g.c
			local Relay = t.Shared("Plays", "Games.Relay")
			g.Live(2)
			g.Until("play", 25)
			local lawn, key = w.Plays:_lawn("toon"), "u" .. g.p.UserId
			local sizes = {}
			local seconds = g.Until("rest", 120, function()
				local state, play = w.Row().now, lawn.play
				if not state or not state.teams or play.done then
					return g.Thumb(0, 0)
				end
				local team = w.Row().who[key].team
				local one, p = state.teams[team], g.Mount:Place().Position
				local x, z = p.X - w.at.x, p.Z - w.at.z
				local gx, gz
				if one.run == key or one.next == key and 2 * math.pi - play.race[team].far < 0.55 then
					gx, gz = Relay.at(math.atan2(x, z) + 0.3, Relay.R)
					local mate = one.back and one.run == key and one.next and lawn.bodies[one.next]
					if mate then
						gx, gz = mate.x - w.at.x, mate.z - w.at.z
					end
				else
					gx, gz = Relay.at(w.at.turn + Relay.gate(team) + 0.1, Relay.R)
				end
				if one.run == key then
					sizes[g.Mount:Size()] = true
				end
				return g.Thumb(gx - x, gz - z)
			end)
			print(
				string.format(
					"  phone: %.0f s, ran as %s %s %s %s",
					seconds,
					tostring(sizes[0]),
					tostring(sizes[1]),
					tostring(sizes[2]),
					tostring(sizes[3])
				)
			)
			expect(next(sizes) ~= nil).toBe(true)
			w.Row().round = 3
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
