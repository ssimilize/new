-- Ready or Not: short.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.awaken(s, "readyornot", { 0.35, 0.6, 0.95, 1.4 }, { as = "flight" })
	hero:Destroy()
	P.awaken(s, "readyornot", { 0.55, 0.8, 1.2, 1.65 }, { as = "far" })
end
