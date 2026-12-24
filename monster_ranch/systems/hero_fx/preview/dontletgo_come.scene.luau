-- Don't Let Go: the entrance in twelve pictures.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.come(s, "dontletgo", { 1.36, 2.3, 3.0 }, { set = "dontletgo" })
end
