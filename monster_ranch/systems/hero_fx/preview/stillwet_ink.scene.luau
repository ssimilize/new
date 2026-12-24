-- Coloured In: the awakening of Still Wet in twenty pictures.
local TIMES = {
	0.2,
	0.46,
	0.8,
	1.14,
	1.46,
	1.84,
	2.12,
	2.26,
	2.5,
	2.9,
	3.3,
	3.44,
	3.6,
	3.95,
	4.2,
	4.42,
	4.86,
	5.4,
	6.2,
	6.6,
}
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(s, "stillwet", TIMES)
end
