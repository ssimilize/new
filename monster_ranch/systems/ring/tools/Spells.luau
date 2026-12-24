-- Some of the twelve powers (or stuffs) in the ring, four pictures each: it goes with this beat, the clash (the moment at which the
-- picture holds its breath), a moment later, and what holds the other one in the next beat. The fight itself stands still.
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
	local Ring = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Ring
	local Show, Rows = f.c:require(Ring.Show), f.c:require(if how.stuffs then Ring.Traits else Ring.Spells)
	Rows = Rows.of or Rows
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
	-- In the game the server bakes the drawings when it starts. Here nobody has: this client makes them itself, three thousandths of
	-- a second a frame, so without waiting there is a fight with light, rims and no drawing at all (24 Dec 2026).
	local kit = real.ctx.World.Kit
	local signs = {}
	for name in f.c:require(s.game:GetService("ReplicatedStorage").Systems.Ring.Kit.Signs) do
		table.insert(signs, name)
	end
	kit._line._options.slice = 0.25
	for _ = 1, 400 do
		if kit:Expect(signs, 9999) then
			break
		end
		s:Step(FRAME, FRAME)
	end
	for _, name in signs do
		if not kit:Expect(name, 9999) then
			error("this drawing did not come: " .. name)
		end
	end
	go(1.2)
	for _, name in names do
		local peak = Rows[name].still[1] + 0.034
		if how.stuffs then
			go(0.1, name)
			magic:Shows(name, me, show.it)
		else
			magic:Ready(me, name, show.it)
			go(0.5, name .. ": it goes with this beat")
			magic:Use(name, me, show.it, { won = true })
		end
		go(peak, name .. ": the clash")
		go(0.3, name .. ": a moment later")
		magic:Beat()
		go(1.25 - peak, name .. ": the next beat")
		magic:Beat()
		magic:Beat()
		magic:Clear()
		magic:Gone(show.it)
		magic:Gone(me)
		go(0.3)
	end
end
