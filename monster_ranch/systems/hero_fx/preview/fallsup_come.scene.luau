-- Soft Landing: the entrance of the Moon in twelve pictures.
local TIMES = { 0.3, 0.6, 0.8, 1.05, 1.24, 1.4, 1.6, 1.85, 2.3, 2.6, 3.0, 3.3 }
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(s, "fallsup", TIMES, { set = "fallsup" })
end
