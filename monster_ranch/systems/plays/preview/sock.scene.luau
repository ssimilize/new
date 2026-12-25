-- Sock football from the shoes in the middle to a goal.   python tools/shot.py plays/sock --size 568x320 --scale 2 --strip 3
return function(s)
	local Vector3 = s.Vector3 or Vector3 -- the rehearsal (tools/dry.spec) has its own
	local need = s.need or require
	local g = require("./Set")(s, { x = 40, z = 60 })
	local w = g.w
	local lawn = w.Plays:_lawn("toon")
	w.Plays:Wake("toon", "sock")
	g.Run(1)
	g.Look(Vector3.new(10, 26, 84), Vector3.new(0, 14, 0), 50)
	g.Shot("two shoes and a sock")
	w.Go(g.p, 12, 14)
	g.Eyes()
	g.To("play", 30)
	g.Run(2)
	g.Shot("kick off")
	local function chase()
		local ball = lawn.play and lawn.play.ball
		if ball then
			local Sock = need(s.game:GetService("ReplicatedStorage").Systems.Plays.Games.Sock)
			local x, z = Sock.out(w.at, ball.x, ball.z)
			local me = g.Mount:Place().Position
			g.Thumb(x - me.X, z - me.Z)
		end
	end
	g.Run(5, chase)
	g.Shot("in the thick of it")
	w.Big:SetSize(g.p, w.Mount:Lead(g.p), 2, true)
	g.Run(2.5, chase)
	g.Shot("I am a house")
	g.Look(Vector3.new(0, 62, 104), Vector3.new(0, 4, 0), 52)
	g.Shot("the whole field")
	lawn.play.ball.x, lawn.play.ball.z, lawn.play.ball.vx, lawn.play.ball.vz = 30, 0, 90, 0
	lawn.news = 0
	g.Wait(4, function()
		return w.Row().now.scored
	end)
	g.Run(0.4)
	g.Look(Vector3.new(4, 20, 34), Vector3.new(46, 18, 0), 56)
	g.Shot("goal")
	g.Run(1.5)
	g.Shot("it burps")
end
