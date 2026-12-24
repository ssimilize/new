-- For the scenes of the clashes: the real show of the ring, any two sizes, either version, held at any moment; no server, no thumb.
--		local Pairs = require("systems/ring/tools/Pairs")
--		Pairs.show(s, { { 3, 2 }, { 3, 2, 1 } }, { 0, 0.3, 0.6 })      winner, loser, version (0 first, 1 second); seconds after the hit
return {
	show = function(s, pairs: { { number } }, times: { number }, options: any?)
		local Fight = require("./Fight")
		local set = options or {}
		local f = Fight.open(s, {
			mine = set.mine or "staticat",
			stuff = set.stuff,
			lights = 15,
			wild = { line = set.its or "budling", stuff = set.other, size = 3 },
		})
		f:Ground(300, 300)
		s:PaintedSky()
		f:Begin()
		local show = f.ring:Show()
		local scripts = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Ring
		local Clashes = require(scripts.Clashes)
		local Places = require(s.game:GetService("ReplicatedStorage").Systems.Ring.Places)
		local me = show.people[show.uid]
		local of = Clashes.of
		show.phase = "scene" -- nothing of the fight goes on: what happens is said here
		for number, pair in pairs do
			local w, l, version = pair[1], pair[2], pair[3] or 0
			Clashes.of = function(a, b)
				return of(a, b, version)
			end
			s.c.world:Run(function()
				me.size, show.its = w, l
				me.fighter:Want(w)
				show.it:Want(l)
				me.fighter:Set(w, Places.home("me", w, l))
				show.it:Set(l, Places.home("it", w, l))
				show:_pair()
			end)
			s:Step(1.5, 1 / 10)
			for _ = 1, 100 do
				if show:Ready() then
					break
				end
				s:Step(0.1)
			end
			local beat = 900 + number
			show.clashes[beat] = { sides = { [show.uid] = { won = 1 } } }
			s.c.world:Run(function()
				show:_meet(me, true, { beat = beat, ends = show.now + 0.2 })
			end)
			local row, shot = show.meeting.row, 1
			for _ = 1, 60 do
				s:Step(1 / 30, 1 / 30)
				local m = show.meeting
				if not m then
					break
				elseif times[shot] and m.t >= times[shot] then
					s:Shot(string.format("%d%d_%s_%d", w, l, row.name, shot))
					shot += 1
				end
			end
			Clashes.of = of
		end
	end,
}
