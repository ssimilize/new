-- What stays with her while she is awake (Build/Glory), for every set: standing. SET picks one by its place in the list.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Sets = require(game:GetService("ReplicatedStorage").Systems.HeroStudio.Sets)
	for _, set in Sets.List do
		if set.id ~= "stormstar" then
			local hero = P.hero(s, { set = set.id, turn = math.pi })
			hero:Pose("stand")
			s:Camera(CFrame.lookAt(Vector3.new(0, 3.8, 15), Vector3.new(0, 3.2, 0)), 45)
			local effect = hero:Effect(hero.Make.piece("awakening/" .. set.id).aura)
			effect.kit.strength = 0.6
			P.run(s, hero, 2.6)
			s:Shot(set.id)
			effect:Stop(true)
			hero:Destroy()
		end
	end
end
