-- For the scenes of the clashes: the real show of the ring, any two sizes, either version, held at any moment; no server, no thumb.
--		local Pairs = require("systems/ring/tools/Pairs")
--		Pairs.show(s, { { 3, 2 }, { 3, 2, 1 } }, { 0, 0.3, 0.6 })      winner, loser, version (0 first, 1 second); seconds after the hit
--		Pairs.rest(s, { mine = { line }, its = { line } })              all sixteen as they stand, these families by turns, each in the
--		                                                               stuff it was made in: another one is minutes of work here
local Fight = require("./Fight")

-- A fight against a hill in which nothing goes on by itself.
local function still(s, set: any): any
	local f = Fight.open(s, {
		mine = set.mine or "staticat",
		stuff = set.stuff,
		lights = 15,
		wild = { line = set.its or "budling", stuff = set.other, size = 3, brain = "first" }, -- the server waits for good
		clients = set.clients,
	})
	f:Ground(300, 300)
	s:PaintedSky()
	f:Begin()
	local show = f.ring:Show()
	show.row = table.clone(show.row)
	show.row.endless = false -- and no finger says that it does
	show.phase = "scene" -- nothing of the fight goes on: what happens is said here
	return show
end

-- These two sizes, at once, as soon as both bodies are there.
local function stand(s, show: any, mine: number, its: number)
	local Places = require(s.game:GetService("ReplicatedStorage").Systems.Ring.Places)
	local me = show.people[show.uid]
	s.c.world:Run(function()
		me.size, show.its = mine, its
		me.fighter:Want(mine)
		show.it:Want(its)
		me.fighter:Set(mine, Places.home("me", mine, its))
		show.it:Set(its, Places.home("it", mine, its))
		show:_pair()
	end)
	s:Step(1.5, 1 / 10)
	for _ = 1, 100 do
		if show:Ready() then
			break
		end
		s:Step(0.1)
	end
end

return {
	rest = function(s, families: any)
		local show = still(s, { clients = { "big", "hud", "land", "ring", "wild" } })
		local me, n = show.people[show.uid], 0
		for mine = 0, 3 do
			for its = 0, 3 do
				n += 1
				s.c.world:Run(function()
					me.fighter:Wear({ line = families.mine[(n - 1) % #families.mine + 1] })
					show.it:Wear({ line = families.its[(n * 3 + mine) % #families.its + 1] })
				end)
				stand(s, show, mine, its)
				s:Shot(string.format("%d%d", mine, its))
			end
		end
	end,
	show = function(s, pairs: { { number } }, times: { number }, options: any?)
		local show = still(s, options or {})
		local scripts = s.game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Ring
		local Clashes = require(scripts.Clashes)
		local me = show.people[show.uid]
		local of = Clashes.of
		for number, pair in pairs do
			local w, l, version = pair[1], pair[2], pair[3] or 0
			Clashes.of = function(a, b)
				return of(a, b, version)
			end
			stand(s, show, w, l)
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
