-- What Build/Nest draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Nest = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Nest)
	local hero = P.hero(s, { set = "hatched", turn = math.pi })
	hero:Place(CFrame.new(0, 0, 60))
	local kit = hero:Effect("aura/surge").kit
	local function put(thing, x, y, size, z)
		thing:Put(CFrame.new(x, y, z or 0) * CFrame.Angles(0, math.pi, 0), Vector3.new(size, size, 0.3))
	end
	for i, how in Nest.EGG do
		put(Nest.egg(kit, how, i % 3 + 1), -9.6 + i * 1.9, 0.2, 1.05)
	end
	for i, how in { "one", "two", "eye", "blink", "glad" } do
		put(Nest.hole(kit, how), -9.4 + i * 2.5, 4.1, 1.05)
	end
	put(Nest.thought(kit), 6, 4.2, 1.2)
	put(Nest.great(kit), -4.6, 9.4, 3)
	put(Nest.face(kit, "happy"), -4.6, 9.4, 3, 0.6)
	put(Nest.wing(kit), -7.3, 9.6, 3, 0.7)
	put(Nest.wing(kit, true), -1.9, 9.6, 3, 0.7)
	for i, how in { "back", "front", "top" } do
		put(Nest.half(kit, how), 3, if how == "top" then 10.6 else 7.2, 1.2, i * 0.4)
	end
	put(Nest.shadow(kit), 8.6, 9, 2)
	s:Camera(CFrame.lookAt(Vector3.new(0, 6.6, 24), Vector3.new(0, 6.6, 0)), 34)
	P.run(s, hero, 0.05)
	s:Shot("board")
end
