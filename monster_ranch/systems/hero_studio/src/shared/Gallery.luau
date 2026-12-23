-- For systems/hero_studio/preview only. What the scenes of the studio share: a player at home with the studio open, and fingers.
return function(s, options)
	local o = options or {}
	local c, h = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "hero_studio" },
		clients = { "pets", "flight", "seesaw", "ranch", "hero_studio" },
		startTime = 86400 * 20000 + 3600,
		save = function(server, player)
			local save = server:Section(player, "HeroStudio")
			save.first = o.first ~= true
			save.bag = { o.unpack }
			server:System("Pets"):AddHearts(player, "staticat", 60)
			if o.save then
				o.save(server, player, save)
			end
		end,
	})
	s:Step(0.3)
	local own = c.kernel:Get("HeroStudio")
	local room = own.Portrait.Parent.Room
	for _ = 1, 60 do
		if require(room).ready(own.Context) then
			break
		end
		s:Step(0.1)
	end
	require(own.Portrait).Budget = if o.slow then 0 else 0.5 -- a full PC draws a frame in seconds
	if o.unpack then
		c.kernel.Router:Open("HeroStudio.Unpack")
	elseif o.first then
		own:First()
	else
		own:Open(o.page)
	end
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
		local line = c.playerGui:FindFirstChild("Line", true)
		for at = 0, if line then line.CanvasSize.X.Offset else 0, 90 do
			if c.playerGui:FindFirstChild(name, true) then
				break
			end
			line.CanvasPosition = Vector2.new(at, 0)
		end
		c:Click(c.playerGui:FindFirstChild(name, true))
		s:Step(seconds or 0.6)
	end
	return play
end
