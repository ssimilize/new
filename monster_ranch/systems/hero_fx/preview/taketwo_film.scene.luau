-- Take Two: the awakening of Film City in sixteen pictures.
local TIMES = { 0.24, 0.6, 0.95, 1.2, 1.7, 2.3, 2.8, 3.1, 3.5, 4.2, 4.5, 4.8, 5.2, 5.5, 6.2, 6.9 }
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(s, "taketwo", TIMES)
end
