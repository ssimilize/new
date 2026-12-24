-- What stays with her while she is awake: she stands, walks, is seen from behind, and it closes.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	for _, set in { "stitches", "sixwings" } do
		local hero = P.hero(s, { set = set, turn = math.pi })
		local effect = hero:Effect(hero.Make.piece("awakening/" .. set).aura)
		effect.kit.strength = 0.6
		local x, going = 0, false
		local function step(_, dt)
			if going then
				x += 14 * dt
				hero:Place(CFrame.new(x, 0, 0) * CFrame.Angles(0, -math.pi / 2, 0))
			end
			s:Camera(
				CFrame.lookAt(
					Vector3.new(x - (if going then 13 else 0), 6, if going then 4 else 15),
					Vector3.new(x, 3, 0)
				),
				50
			)
		end
		hero:Pose("stand")
		P.run(s, hero, 0.5, step)
		s:Shot(set .. " opens")
		P.run(s, hero, 1.6, step)
		s:Shot("open")
		going = true
		hero:Pose("run")
		P.run(s, hero, 1.2, step)
		s:Shot("walks")
		effect.kit.strength = 0
		P.run(s, hero, 0.9, step)
		s:Shot("closed")
		effect:Stop(true)
		hero:Destroy()
	end
end
