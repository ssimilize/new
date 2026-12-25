-- Hot Big from far away to the picture at the end, as she sees it on a phone.
-- python tools/shot.py plays/hot --size 568x320 --scale 2 --strip 3
return function(s)
	local Vector3 = s.Vector3 or Vector3 -- the rehearsal (tools/dry.spec) has its own
	local g = require("./Set")(s, {})
	local w = g.w
	local key = "u" .. g.p.UserId
	w.Row().game = "hot"
	g.Look(Vector3.new(60, 60, 260), Vector3.new(0, 4, 0), 55)
	g.Shot("from 270 studs")
	g.Eyes()
	g.Run(1.5)
	g.Shot("she steps in")
	g.To("run", 20)
	g.Run(2.4)
	g.Shot("the light runs round")
	g.To("play", 10)
	g.Run(1)
	g.Shot("it hops onto somebody")
	local function hold()
		return w.Row().now and w.Row().now.hold
	end
	g.Wait(12, function()
		local at = hold()
		return at and at.key ~= key and w.h.kernel.Clock.Unix() - at.since > 3.4
	end)
	g.Shot("somebody has it")
	g.Wait(40, function()
		return hold() and hold().key == key
	end, g.Play)
	g.Run(0.3, g.Play)
	g.Shot("it is mine")
	g.Wait(30, function()
		return hold() and hold().key == key and w.h.kernel.Clock.Unix() - hold().since > 6.6
	end, g.Play)
	g.Shot("mine, a house")
	-- a sneeze of mine: nobody takes it from her until then
	local lawn = w.Plays:_lawn("toon")
	local function keep()
		g.Thumb(0, 0)
		local at, now = hold(), w.h.kernel.Clock.Unix()
		if not at or at.key ~= key then
			lawn.play:_hold(key, now - 6.5)
		end
	end
	w.Go(g.p, 10, 8)
	keep()
	g.Run(2, keep)
	lawn.play.blows = w.h.kernel.Clock.Unix() + 1.5
	g.Run(1.1, keep)
	g.Shot("its ears are back")
	g.Wait(3, function()
		local fly = w.Row().now.fly
		return fly and fly.key == key
	end, keep)
	g.Run(0.25)
	g.Shot("achoo")
	g.Run(0.6)
	g.Shot("up")
	g.Run(0.85)
	g.Shot("at the top")
	g.Run(1)
	g.Shot("down")
	g.Run(0.75)
	g.Shot("on the cushion")
	-- to the end
	w.Row().round = 3
	g.To("feast", 90, g.Play)
	g.Run(2)
	g.Shot("the picture")
	g.Run(3)
	g.Shot("the picture, near")
	g.To("call", 12)
	g.Run(2)
	g.Shot("and again")
end
