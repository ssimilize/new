-- Some of the twelve powers (or stuffs) in the ring, four pictures each: it goes with this beat, the clash, a moment later, and what
-- holds the other one in the next beat. The fight itself stands still.
--		require("./Spells")(s, { "bolt", ... }, { mine = 1, its = 2, stuffs = false })
return function(s, names: { string }, options: any?)
	local Fight = require("./Fight")
	local how = options or {}
	local f = Fight.open(s, {
		mine = "staticat",
		lights = 8,
		wild = { line = "budling", size = how.its or 2 },
		systems = { "big", "land", "friends", "mount", "wild", "ring", "powers" },
		clients = { "big", "hud", "land", "friends", "mount", "ring", "powers" },
	})
	f:Ground(300, 300)
	s:PaintedSky()
	f:Begin()
	-- A picture of my own beside the fight: the real one ends when nobody answers.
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
	show:_pop(show.people[real.uid], how.mine or 1)
	local FRAME = 1 / 30
	local function go(seconds: number, name: string?)
		for _ = 1, math.round(seconds / FRAME) do
			local eye = Vector3.new(0, show.lens.at.y, show.lens.at.z)
			show.lens:Step(FRAME)
			show.stand:Step(FRAME)
			me:Step(FRAME, eye)
			show.it:Step(FRAME, eye)
			show:_meeting(FRAME)
			magic:Step(FRAME)
			s:Step(FRAME, FRAME)
		end
		if name then
			s:Shot(name)
		end
	end
	go(1.2)
	for _, name in names do
		if how.stuffs then
			magic:Shows(name, me, show.it)
			go(0.12, name)
			go(0.3, name .. ": a moment later")
			magic:Beat()
			go(0.7, name .. ": the next beat")
		else
			magic:Ready(me, name, show.it)
			go(0.5, name .. ": it goes with this beat")
			magic:Use(name, me, show.it, { won = true })
			go(0.14, name .. ": the clash")
			go(0.26, name .. ": a moment later")
			magic:Beat()
			go(0.8, name .. ": the next beat")
		end
		magic:Beat()
		magic:Beat()
		magic:Clear()
		magic:Gone(show.it)
		magic:Gone(me)
		go(0.3)
	end
end
