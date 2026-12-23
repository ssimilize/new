-- The eight zones of the Deep Sky side by side, as a flyer sees them. python tools/shot.py world_moon/rules --strip 4 --size 568x320
return function(s)
	s:PaintedSky()
	local out
	s:Play({ systems = { "pets", "worlds" }, clients = { "worlds", "world_moon", "world_toon" } }, function(c)
		out = c
	end)
	local Sky, SkyRules, Worlds = s.Content.Sky, s.Content.SkyRules, s.Content.Worlds.List
	local _ = Sky
	for zone = 1, 8 do
		local rule = SkyRules.ofZone(zone)
		local Stage = s.Core.Stage
		Stage.World("toon", 0)
		Stage.Light:Look(Stage.Light.deep(Worlds[1].id, zone), 0)
		s:Camera(CFrame.new(0, 3000, 0) * CFrame.Angles(0, 0.4, 0) * CFrame.Angles(math.rad(22), 0, 0), 80)
		out.kernel:_cue("Worlds.Entered"):Fire({ place = 9 + zone, art = "toon", rule = rule.id })
		s:Step(2.1, 1 / 15)
		s:Shot(rule.name)
	end
	out.kernel:_cue("Worlds.Entered"):Fire({ place = 1, art = "toon" })
end
