-- How the first evening ends: the hill under her ranch looks at her, then at the light on her shoulder. It is glad, and asleep again.
-- python tools/shot.py story/eye --strip 4 --size 844x390
return function(s)
	local Set = require("../../home/preview/Set")
	local set = Set.new(s, { "hold", "nests", "hills", "walk" }, function(h, p)
		local seen = h:Section(p, "Story").seen
		for _, id in { "horse", "bridge", "friend", "hole", "touch", "place", "hill" } do
			seen[id] = true
		end
	end, 21.5)
	local Giant = require(game:GetService("Players").LocalPlayer.PlayerScripts.Systems.Walk.Giant) -- there only once the set stands
	set.real:Size(0)
	s.Core.World.Kit:Ready(Giant.Names(true), 90)
	set:Go(6, 58)
	set:Settle()
	set:Shot("at her gate, before")
	set.h.kernel.Net:Fire(set.p, "Story.Film", { id = "eye" })
	for _, row in
		{
			{ 2.6 + 0.9 + 0.8, "it looks at her" },
			{ 1.1, "it knows that light" },
			{ 1.0, "glad" },
		}
	do
		s:Step(row[1], 1 / 15)
		set:Shot(row[2])
	end
end
