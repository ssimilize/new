-- By Numbers: the awakening of the Painted Forest in sixteen pictures.
local TIMES = { 0.24, 0.9, 1.4, 1.7, 2.1, 2.45, 2.75, 3.1, 3.5, 4.0, 4.6, 5.15, 5.35, 5.6, 6.4, 7.4 }
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(s, "nearlydone", TIMES)
end
