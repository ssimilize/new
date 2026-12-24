-- The ring at ten pictures a second, for a film with sound (README.md). what: six powers, or { "light" }.
return function(s, names: { string })
	local Fight = require("../../systems/ring/tools/Fight")
	local f = Fight.open(s, {
		mine = "staticat",
		lights = 8,
		wild = { line = "budling", size = 2 },
		systems = { "big", "land", "friends", "mount", "wild", "ring", "powers" },
		clients = { "big", "hud", "land", "friends", "mount", "ring", "powers" },
	})
	f:Ground(300, 300)
	s:PaintedSky()
	f:Begin()
	local real = f.ring:Show()
	local Show = f.c:require(s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Ring.Show)
	local row = table.clone(real.row)
	f.c.world:Run(function()
		f.ring:Leave()
	end)
	s:Step(1)
	local show = Show.new(real.ctx, real.uid, row)
	local me = show.people[real.uid].fighter
	local magic = show.magic
	show:_pop(show.people[real.uid], 1)
	local FRAME, EVERY = 1 / 30, 3
	local count = 0
	local function go(seconds: number, silent: boolean?)
		for index = 1, math.round(seconds / FRAME) do
			local eye = Vector3.new(0, show.lens.at.y, show.lens.at.z)
			show.lens:Step(FRAME)
			show.stand:Step(FRAME)
			me:Step(FRAME, eye)
			show.it:Step(FRAME, eye)
			show:_meeting(FRAME)
			magic:Step(FRAME)
			show.ribbon:Step(FRAME)
			s:Step(FRAME, FRAME)
			if not silent and index % EVERY == 0 then
				count += 1
				s:Shot("f" .. count)
			end
		end
	end
	go(1.2, true)
	for _, name in names do
		if name == "light" then -- one, three, eight fly over: 0.6, 1.2 and 1.8 s
			for _, many in { 1, 3, 8 } do
				show.ribbon:Fly(show.it, me, many, function() end)
				go(0.9 + 0.11 * many + 0.6)
			end
		else -- 1.8 s each: 0.5 ready, 1.3 from the hit on
			magic:Ready(me, name, show.it)
			go(0.5)
			magic:Use(name, me, show.it, { won = true })
			go(0.4)
			magic:Beat()
			go(0.9)
			magic:Beat()
			magic:Beat()
			magic:Clear()
			magic:Gone(show.it)
			magic:Gone(me)
			go(0.3, true)
		end
	end
end
