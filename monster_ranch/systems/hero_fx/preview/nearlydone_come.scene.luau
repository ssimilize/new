-- Hold Still, Please: the entrance of the Painted Forest in twelve pictures.
local TIMES = { 0.3, 0.5, 0.95, 1.2, 1.5, 1.6, 1.9, 2.2, 2.6, 2.9, 3.1, 3.35 }
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(s, "nearlydone", TIMES, { set = "nearlydone" })
end
