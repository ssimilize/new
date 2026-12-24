-- Tumble Dry Low: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(s, "tumbledry", { 0.9, 1.9, 2.95 }, { set = "tumbledry" })
end
