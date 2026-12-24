-- Splat: the entrance of Still Wet in sixteen pictures.
local TIMES = { 0.14, 0.42, 0.62, 0.96, 1.26, 1.46, 1.6, 1.76, 1.9, 2.14, 2.34, 2.46, 2.6, 2.76, 2.96, 3.24 }
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(s, "stillwet", TIMES, { set = "stillwet" })
end
