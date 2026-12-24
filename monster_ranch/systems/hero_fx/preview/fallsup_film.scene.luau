-- Total Eclipse: the awakening of the Moon in sixteen pictures.
local TIMES = { 0.18, 0.42, 1.0, 1.7, 2.2, 2.8, 3.1, 3.4, 3.75, 4.1, 4.36, 4.9, 5.4, 6.1, 6.5, 7.1 }
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(s, "fallsup", TIMES)
end
