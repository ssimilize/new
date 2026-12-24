-- Second Helping: three moments for a check.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(s, "wobble", { 4.7, 5.8, 6.4 })
end
