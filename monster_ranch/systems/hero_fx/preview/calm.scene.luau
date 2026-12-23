-- With less motion (Prefs.Motion off): what fills the picture, and every jump to bright, comes and goes softly.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	s.Core.Stage.Camera._prefs = {
		Motion = function()
			return false
		end,
	}
	P.awaken(
		s,
		"foxlantern",
		{ 0.1, 0.25, 0.38, 0.6, 0.9, 3.6, 3.8, 3.93, 4.2, 4.6, 6.5, 6.7, 6.95, 7.2, 7.5, 7.75 }
	)
end
