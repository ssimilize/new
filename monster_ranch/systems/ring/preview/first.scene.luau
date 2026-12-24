-- The very first fight, on the bridge: it waits and hiccups, the first hit pops it, a tie, the end.
--   python tools/slot.py look python tools/shot.py ring/first --size 568x320 --strip 5
return function(s)
	local Fight = require("../tools/Fight")
	local f = Fight.open(s, {
		mine = "staticat",
		lights = 1,
		wild = { line = "budling", size = 2, brain = "first" },
		clients = { "big", "hud", "land", "ring" },
	})
	f:Ground(300, 300)
	s:PaintedSky()
	f:Begin()
	local function turned(show, beat)
		local plan = show.plans[beat]
		return show.beat == beat and plan and plan.turned == true
	end
	-- She does nothing: hic.
	f:Until(6, function(show)
		return show.it.jolt ~= nil and show.it.jolt > 0.12
	end, "hic", true)
	f:Until(8, function(show)
		return show:Hint() ~= nil and show.it.jolt == nil
	end, "swell", true)
	f:Until(9, function(show)
		return show.now - show.plans[1].at > 13.1
	end, "finger", true)
	f:Until(4, function(show)
		return show.meeting ~= nil and show.meeting.t > 0.05
	end, "tickle")
	f:Until(4, function(show)
		return show.shrunk and show.it.pop == nil
	end, "lights")
	-- In the last beat a kitten against a kitten, on purpose.
	f:Until(25, function(show)
		return turned(show, 4)
	end)
	s:Step(0.4)
	f.c.world:Run(function()
		f.c.kernel:Get("Big"):Tap(0)
	end)
	for _, share in { 0.55, 0.12, -0.05 } do
		f:Until(4, function(show)
			local nose = show.nose.event
			return nose ~= nil and nose.at - show.now <= share * nose.long
		end, "tie" .. math.floor(share * 100), true)
	end
	f:Until(3, function(show)
		return show.meeting ~= nil and show.meeting.t > 0.12
	end, "pushed", true)
	f:Until(20, function(show)
		return show.over ~= nil
	end, "over")
end
