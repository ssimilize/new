-- What the picture shows by itself in a round: at the start where it goes, a little left of the middle; later the ball, when it is behind her
-- and no finger looks around.
return function(t)
	local describe, it, expect = t.describe, t.it, t.expect
	local PI = math.pi
	local function wrap(a)
		return (a + PI) % (2 * PI) - PI
	end

	describe("The eye of a round", function()
		it("turns to ball and goal at the start, brings back a ball behind her, and a finger wins", function()
			local g = require("./Phone")(t, { game = "sock" })
			local w = g.w
			local Sock = t.Shared("Plays", "Games.Sock")
			local eye = g.Mount:Eye()
			g.Live(2)
			eye:Look(2.4, 0)
			g.Until("play", 25)
			local lawn = w.Plays:_lawn("toon")
			local function off(x, z) -- so far left of the middle of the picture, in radians
				local me = g.Mount:Place().Position
				return wrap(math.atan2(me.X - x, me.Z - z) - eye.yaw)
			end
			local function hold(x, z) -- the ball lies there and nobody gets it
				local ball = lawn.play.ball
				ball.x, ball.z, ball.vx, ball.vz = x, z, 0, 0
				lawn.news = 0
			end
			g.Live(0.7)
			local mine = w.Row().who["u" .. g.p.UserId]
			expect(mine ~= nil).toBe(true)
			local gx, gz = Sock.out(w.at, (if mine.team == 1 then 1 else -1) * Sock.GOAL, 0)
			local function seen(x, z) -- where in the picture: -1 its left edge, 1 its right
				local V3 = g.c.globals.Vector3
				local p =
					g.c.globals.workspace.CurrentCamera.CFrame:PointToObjectSpace(V3.new(x, w.at.y + 4, z))
				return p.X / -p.Z / (math.tan(math.rad(29)) * 568 / 320), p.Z < 0
			end
			local goal, before = seen(gx, gz)
			local ball, there = seen(Sock.out(w.at, lawn.play.ball.x, lawn.play.ball.z))
			print(string.format("  at kick-off, from -1 to 1: goal %.2f, ball %.2f", goal, ball))
			expect(before and there).toBe(true)
			expect(goal > -0.9 and goal < 0).toBe(true)
			expect(ball > -0.9 and ball < 0.9).toBe(true)

			-- behind her
			local function behind()
				local me = g.Mount:Place().Position
				local bx, bz = math.sin(eye.yaw), math.cos(eye.yaw)
				local x, z = Sock.into(w.at, me.X + bx * 22, me.Z + bz * 22)
				return x, z
			end
			local x, z = behind()
			local wx, wz = Sock.out(w.at, x, z)
			expect(math.abs(off(wx, wz)) > 2.5).toBe(true)
			local yaw = eye.yaw
			for _ = 1, 10 do -- a finger looks around
				eye:Look(0.012, 0)
				g.Live(0.1, function()
					hold(x, z)
				end)
			end
			expect(math.abs(wrap(eye.yaw - yaw)) < 0.2).toBe(true)
			g.Live(5.5, function()
				hold(x, z)
			end)
			print(string.format("  the ball behind her, 5.5 s later: %.2f", off(wx, wz)))
			expect(math.abs(off(wx, wz)) < 1.3).toBe(true)
			expect(g.c:Problems({ "^%[Kit%]" })).toEqual({})
		end)
	end)
end
