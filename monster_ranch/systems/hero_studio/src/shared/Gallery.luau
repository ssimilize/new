-- For systems/hero_studio/preview only. What the scenes of the studio share: a player at home with the studio open, and fingers.
return function(s, options)
	local o = options or {}
	local c, h = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio" },
		clients = { "pets", "flight", "seesaw", "ranch", "hero_studio" },
		startTime = 86400 * 20000 + 3600,
		save = o.save,
	})
	s:Step(0.3)
	local own = c.kernel:Get("HeroStudio")
	own:Open(o.page)
	local Portrait = require(own.Portrait)
	local play = { c = c, h = h, own = own }
	-- Until every photo hangs there.
	function play.wait(seconds)
		s:Step(seconds or 1)
		for _ = 1, 100 do
			if Portrait.waiting() == 0 then
				break
			end
			s:Step(0.1)
		end
		s:Step(0.4)
	end
	function play.click(name, seconds)
		c:Click(c.playerGui:FindFirstChild(name, true))
		s:Step(seconds or 0.6)
	end
	return play
end
