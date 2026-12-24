-- Second Helping: the awakening of One Wobble Behind in twenty pictures.
local TIMES = {
	0.2,
	0.6,
	1.1,
	1.5,
	1.7,
	1.95,
	2.42,
	2.6,
	2.9,
	3.2,
	3.45,
	3.65,
	3.9,
	4.2,
	4.6,
	5.2,
	5.6,
	5.9,
	6.6,
	7.65,
}
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(s, "wobble", TIMES)
end
