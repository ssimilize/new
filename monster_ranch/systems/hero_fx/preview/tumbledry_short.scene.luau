-- Tumble Dry Low: short.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.awaken(s, "tumbledry", { 0.95 }, { as = "flight" })
	hero:Destroy()
	P.awaken(s, "tumbledry", { 0.85, 1.4 }, { as = "far" })
end
