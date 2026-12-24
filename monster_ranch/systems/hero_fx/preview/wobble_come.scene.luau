-- Turned Out: the entrance of One Wobble Behind in sixteen pictures.
local TIMES = { 0.3, 0.5, 0.68, 0.78, 1.18, 1.34, 1.6, 1.74, 1.9, 2.08, 2.3, 2.54, 2.7, 2.9, 3.06, 3.3 }
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(s, "wobble", TIMES, { set = "wobble" })
end
