-- With less motion (Prefs.Motion off), the ten sets from crosswind to stitches: just before the great cut, on it, and after it.
-- The picture has to close softly and to open softly: never from dark to bright in one step.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	s.Core.Stage.Camera._prefs = {
		Motion = function()
			return false
		end,
	}
	local born = { crosswind = 4.1, hatched = 3.32 }
	for _, set in
		{
			"crosswind",
			"gemqueen",
			"hatched",
			"windup",
			"toasted",
			"firstcheese",
			"yellowrooms",
			"comet",
			"laurel",
			"stitches",
		}
	do
		local at = born[set] or 4
		local hero, show = P.awaken(s, set, { at - 0.3, at - 0.03, at + 0.1, at + 0.4, at + 0.8 })
		show:Skip()
		show:Home()
		hero:Destroy()
	end
end
