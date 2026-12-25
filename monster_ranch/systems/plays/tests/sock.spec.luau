-- Sock football: the ball as numbers, and matches on the server.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local World = require("./World")

	describe("The ball", function()
		local w = World(t)
		local Sock = t.Shared("Plays", "Games.Sock")
		it("knows its field in the world and back", function()
			for _, lawn in w.Rules.lawns() do
				local wx, wz = Sock.out(lawn, 31, -7)
				local x, z = Sock.into(lawn, wx, wz)
				expect(math.abs(x - 31) + math.abs(z + 7) < 1e-6).toBe(true)
			end
		end)
		it("goes into the shoe, but not as a hill: then it is a hat", function()
			for size = 0, 3 do
				local ball = Sock.new()
				ball.h, ball.size, ball.vx = 0, size, 110
				local said
				for _ = 1, 100 do
					said = Sock.step(ball, 0.05, Sock.MOUTH)
					if said then
						break
					end
				end
				expect({ size, said }).toEqual({ size, if size == 3 then "hat" else 1 })
			end
		end)
		it("stays on the lawn", function()
			local rng = t.Package("Rng").new(4)
			for n = 1, 40 do
				local ball = Sock.new()
				ball.size, ball.vx, ball.vz = n % 4, (rng:Next() - 0.5) * 200, (rng:Next() - 0.5) * 200
				for _ = 1, 200 do
					if type(Sock.step(ball, 0.05, Sock.MOUTH)) == "number" then
						break
					end
					expect(ball.x ^ 2 + ball.z ^ 2 <= 56 ^ 2).toBe(true)
				end
			end
		end)
		it("flies further from somebody larger, and where she runs", function()
			local function power(size)
				local ball = Sock.new()
				ball.h = 0
				expect(Sock.kick(ball, -Sock.touch(size, 1) + 0.1, 0, 20, 0, size)).toBe(true)
				return ball.vx
			end
			expect(power(0) < power(1) and power(1) < power(2) and power(2) < power(3)).toBe(true)
		end)
	end)

	describe("A match", function()
		it("is played by folk and one child to three goals, and pays", function()
			for k = 1, 3 do
				local w = World(t, { game = "sock", time = 1_800_000_100 + k * 2880 })
				local p = w.Join(10, 10)
				w.Until("play", 30)
				local Sock = t.Shared("Plays", "Games.Sock")
				local lawn, had = w.Plays:_lawn("toon"), w.Bag:Count(p, "star")
				local kicks, last, least = 0, nil, 9
				local seconds = w.Until("feast", 420, function()
					local play = lawn.play
					local ball = play and play.ball
					if w.Row().phase == "play" and ball then
						local mx, mz = w.At(p)
						local bx, bz = Sock.out(w.at, ball.x, ball.z)
						w.Run(
							p,
							bx - w.at.x + (bx - w.at.x - mx) * 0.2,
							bz - w.at.z + (bz - w.at.z - mz) * 0.2,
							0.1,
							20
						)
						for key, when in play.kicked do
							if key == play.last and when ~= last then
								last, kicks = when, kicks + 1
							end
						end
						least = math.min(least, w.Row().now.hands[1], w.Row().now.hands[2])
					end
				end)
				local goals = lawn.goals or w.Row().best
				print(
					string.format(
						"  match %d: %.0f s, %d kicks, least lights left %d",
						k,
						seconds,
						kicks,
						least
					)
				)
				local line = {}
				for key, one in w.Row().who do
					table.insert(line, string.format("%s %d:%d", key, one.team, one.points))
				end
				print("    " .. table.concat(line, "  "))
				expect(least >= 0).toBe(true)
				expect(w.Bag:Count(p, "star") > had).toBe(true)
				local _ = goals
			end
		end)
		it("lets her choose her size and that of the ball, out of the hand of her team", function()
			local w = World(t, { game = "sock" })
			local p = w.Join(10, 10)
			w.Until("play", 30)
			w.Live(1)
			local lead = w.Mount:Lead(p)
			expect(w.Big:SetSize(p, lead, 2, true)).toBe(true)
			w.Live(0.3)
			local lawn = w.Plays:_lawn("toon")
			local team = w.Row().who["u" .. p.UserId].team
			expect(w.Row().now.hands[team] <= 5).toBe(true)
			local x, z = w.Plays:_lawn("toon").play.ball.x, 0
			local Sock = t.Shared("Plays", "Games.Sock")
			local bx, bz = Sock.out(w.at, x, z)
			w.Go(p, bx - w.at.x + 9, bz - w.at.z)
			w.h:Advance(0.1)
			local ok, why = w.Big:SetSize(p, "l_toon", 2, true)
			expect({ ok, why }).toEqual({ true })
			w.Live(0.2)
			expect(lawn.play.ball.size).toBe(2)
		end)
	end)
end
