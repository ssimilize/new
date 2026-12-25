-- Relay of lights: the track as numbers, and races on the server.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")

	-- She runs like a child who looks ahead: round the thistles; and she waits running when it is her turn.
	local function runs(w, p, Relay)
		local key = "u" .. p.UserId
		return function()
			local state, play = w.Row().now, w.Plays:_lawn(w.land).play
			if w.Row().phase ~= "play" or not state or not state.teams or play.done then
				return
			end
			local team = w.Row().who[key].team
			local one, x, z = state.teams[team], w.At(p)
			local angle, gate = math.atan2(x, z), w.at.turn + Relay.gate(team)
			if one.run == key then
				local mate = one.back and one.next and w.Plays:_lawn(w.land).bodies[one.next]
				local gx, gz = Relay.at(angle + 0.3, Relay.R)
				if mate then
					gx, gz = mate.x - w.at.x, mate.z - w.at.z
				end
				w.Run(p, gx, gz, 0.1, Relay.pace(one.lap - 1, one.push))
			elseif one.next == key and 2 * math.pi - play.race[team].far < 0.55 then
				local gx, gz = Relay.at(angle + 0.25, Relay.R)
				w.Run(p, gx, gz, 0.1, 14)
			elseif one.next == key then
				local gx, gz = Relay.at(gate + 0.1, Relay.R)
				w.Run(p, gx, gz, 0.1, 17)
			end
		end
	end

	describe("The track", function()
		World(t)
		local Relay = t.Shared("Plays", "Games.Relay")
		it("leaves a way through on every lap", function()
			for seed = 0, 996 do
				local gaps = {}
				for _, thing in Relay.things(1, seed) do
					gaps[thing.a] = (gaps[thing.a] or 0) + 1
				end
				for _, n in gaps do
					expect(n).toBe(2)
				end
				for lap = 1, 4 do
					for _, thing in Relay.things(lap, seed) do
						expect(thing.a > 0.6 and thing.a < 2 * math.pi - 0.6).toBe(true) -- nothing where the light goes over
						expect(math.abs(thing.r - Relay.R) <= Relay.WIDE).toBe(true)
					end
				end
			end
		end)
	end)

	describe("Three races", function()
		it("are run by one child and three folk, and the light goes over in flight", function()
			for k = 1, 2 do
				local w = World(t, { game = "relay", time = 1_800_000_100 + k * 2736 })
				local Relay = t.Shared("Plays", "Games.Relay")
				local p = w.Join(10, 30)
				local had = w.Bag:Count(p, "star")
				w.Until("play", 30)
				local round, long, laps, perfect, last = 0, {}, {}, 0, {}
				local play = runs(w, p, Relay)
				local seconds = w.Until("feast", 400, function(now)
					play()
					local state = w.Row().now
					if state and state.teams then
						for team = 1, 2 do
							local one = state.teams[team]
							if last[team] ~= one.lap and one.lap > 1 then
								local took = now - (last["t" .. team] or now)
								table.insert(laps, took)
								-- on the first lap she has to get to her flag as well
								expect(took < if one.lap == 2 then 30 else 20).toBe(true)
								perfect += if w.Plays:_lawn("toon").play.race[team].perfect then 1 else 0
							end
							if last[team] ~= one.lap then
								last[team], last["t" .. team] = one.lap, now
							end
						end
						if state.won and round ~= w.Row().round then
							round = w.Row().round
							table.insert(long, math.floor(now - w.Row().at))
						end
					end
				end)
				table.sort(laps)
				print(
					string.format(
						"  relay %d: %.0f s, races %s, a lap %.0f to %.0f s, %d of %d in flight",
						k,
						seconds,
						table.concat(long, " "),
						laps[1],
						laps[#laps],
						perfect,
						#laps
					)
				)
				expect(#long).toBe(3)
				expect(perfect > 2).toBe(true)
				expect(w.Bag:Count(p, "star") > had).toBe(true)
			end
		end)
		it("does not count a way through the middle", function()
			local w = World(t, { game = "relay" })
			local p = w.Join(0, 35)
			w.Until("play", 30)
			local state = w.Row().now
			local key = "u" .. p.UserId
			local team = w.Row().who[key].team
			state.teams[team].run = key
			local play = w.Plays:_lawn("toon").play
			for n = 1, 40 do -- to and fro over the middle, and round on the spot
				w.Go(p, math.sin(n) * 12, math.cos(n) * 12)
				w.h:Advance(0.1)
				w.Go(p, 0, if n % 2 == 0 then 41 else -41)
				w.h:Advance(0.1)
			end
			expect(play.race[team].far < 0.8).toBe(true)
		end)
		it("goes on when the runner leaves", function()
			local w = World(t, { game = "relay" })
			local a, b = w.Join(10, 30), w.Join(-10, 30)
			w.Until("play", 30)
			w.Live(3)
			w.h:Leave(a)
			w.Live(1)
			local state = w.Row().now
			for team = 1, 2 do
				expect(w.Row().who[state.teams[team].run] ~= nil).toBe(true)
			end
			w.Until("rest", 120, runs(w, b, t.Shared("Plays", "Games.Relay")))
		end)
	end)
end
