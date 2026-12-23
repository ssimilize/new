-- The King Wakes as it is told in the flight (1.6 s, first row, seen from behind as the player flies) and to the others (second row).
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local hero = P.awaken(s, "shadowking", { 0.2, 0.45, 0.65, 0.85, 1.15, 1.5 }, { as = "flight" })
	hero:Destroy()
	P.awaken(s, "shadowking", { 0.3, 0.7, 0.9, 1.1, 1.5, 1.85 }, { as = "far" })
end
