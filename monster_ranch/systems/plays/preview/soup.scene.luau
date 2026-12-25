-- The floor is soup, from the hungry spoon to the ladle.   python tools/shot.py plays/soup --size 568x320 --scale 2 --strip 3
return function(s)
	local Vector3 = s.Vector3 or Vector3 -- the rehearsal (tools/dry.spec) has its own
	local need = s.need or require
	local g = require("./Set")(s, { x = 40, z = 60 })
	local w = g.w
	local lawn = w.Plays:_lawn("toon")
	local Soup = need(s.game:GetService("ReplicatedStorage").Systems.Plays.Games.Soup)
	w.Plays:Wake("toon", "soup")
	g.Run(1)
	g.Look(Vector3.new(10, 26, 84), Vector3.new(0, 17, 0), 50)
	g.Shot("a hungry spoon")
	w.Go(g.p, 14, 30)
	g.Eyes()
	g.To("play", 30)
	local goal, till = nil, 0
	local function hop()
		local play = lawn.play
		if not play or not play.start or play.done then
			return g.Thumb(0, 0)
		end
		local at, p = w.h.kernel.Clock.Unix() - play.start, g.Mount:Place().Position
		local x, z = p.X - w.at.x, p.Z - w.at.z
		if at > till then
			till = at + 1.5
			local on = Soup.on(x, z, at, function(n)
				return play:_size(n)
			end)
			goal = at > 22 and play:_inward(x, z, at, on) or on or play:_near(x, z, at)
		end
		if not goal then
			return g.Thumb(-x, -z)
		end
		local tx, tz = Soup.thing(goal, at + 0.1)
		return g.Thumb(tx - x, tz - z)
	end
	g.Run(6, hop)
	g.Shot("it comes")
	g.Run(12, hop)
	g.Shot("on a slice")
	g.Look(Vector3.new(0, 60, 96), Vector3.new(0, 4, 0), 52)
	g.Shot("the whole bowl")
	g.Eyes()
	g.Run(20, hop)
	g.Shot("the ladle")
	g.Wait(20, function()
		return w.Row().now and w.Row().now.saved
	end, hop)
	g.Run(2.6)
	g.Shot("up")
	g.Look(Vector3.new(16, 34, 50), Vector3.new(0, 26, 0), 52)
	g.Shot("up, from beside")
end
