-- Ready or Not: the awakening in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(s, "readyornot", { 0.24, 0.95, 1.6, 2.76, 3.22, 3.75, 4.4, 4.8, 5.2, 5.7, 6.6, 7.08 })
end
