-- Three, Two, One: the entrance of Film City in twelve pictures.
local TIMES = { 0.1, 0.45, 1.1, 1.7, 1.9, 2.05, 2.2, 2.45, 2.8, 3.0, 3.2, 3.5 }
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(s, "taketwo", TIMES, { set = "taketwo" })
end
