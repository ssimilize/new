-- Take Two once more: her look out of the window, the film stands still, it runs back, the end round her face.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	P.awaken(s, "taketwo", { 1.35, 3.1, 3.5, 6.9 })
end
