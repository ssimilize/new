-- What Build/Inkwell draws, each thing for itself.
return function(s)
	local P = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Preview)
	local Inkwell = require(game:GetService("ReplicatedStorage").Systems.HeroFx.Build.Inkwell)
	local hero = P.hero(s, { set = "stillwet", turn = math.pi })
	local kit = hero:Effect("aura/surge").kit
	kit.strength = 0
	local all = {}
	local function put(thing, x, y, size, n, z)
		local place = CFrame.new(x, y, z or 0) * CFrame.Angles(0, math.pi, 0)
		local much = Vector3.new(size, size, 0.3)
		if n then
			thing:Show(n, place, much)
		else
			thing:Put(place, much)
		end
		table.insert(all, thing)
	end
	local function shot(name)
		P.run(s, hero, 0.05)
		s:Shot(name)
		for _, thing in all do
			thing:Hide()
		end
		all = {}
	end
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.6, 13), Vector3.new(0, 3.1, 0)), 44)
	P.run(s, hero, 0.3)
	put(Inkwell.she(kit), 4, 0, 1, 1)
	put(Inkwell.shape(kit), -4.6, 0, 1, 3)
	s:Camera(CFrame.lookAt(Vector3.new(0, 3.6, 15), Vector3.new(0, 3, 0)), 44)
	shot("she")
	hero:Place(CFrame.new(0, 0, 90))
	s:Camera(CFrame.lookAt(Vector3.new(0, 4.6, 16), Vector3.new(0, 4.4, 0)), 36)
	for i, kind in { "snail", "dog", "bird", "fish" } do
		put(Inkwell.runner(kit, kind), -7 + i * 2.9 - 0.3, 5, 1, 1)
		put(Inkwell.runner(kit, kind), -7 + i * 2.9 - 0.3, 1, 1, 2)
	end
	shot("runners")
	put(Inkwell.drop(kit), -7, 7, 1)
	put(Inkwell.drop(kit, "open"), -5, 7, 1)
	put(Inkwell.drop(kit, "oh"), -3, 7, 1)
	put(Inkwell.bump(kit), 0, 6.2, 1)
	for i = 1, 3 do
		put(Inkwell.crown(kit), 0.2 + i * 3, 6, 1, i)
		put(Inkwell.shape(kit), -11.5 + i * 5.8, 0.2, 0.8, i)
	end
	put(Inkwell.eyes(kit), -11.5 + 5.8 * 3, 3, 0.8, 1, 0.4)
	shot("wet")
	for i = 1, 6 do
		put(Inkwell.sun(kit), -9 + i * 2.7, 7, 0.8, i)
	end
	for i = 1, 4 do
		put(Inkwell.asleep(kit), -8 + i * 3.4, 3.8, 0.9, i)
	end
	for i = 1, 4 do
		put(Inkwell.she(kit), -8.4 + i * 3, 0.1, 0.62, i)
	end
	put(Inkwell.nib(kit), 6.6, 0.2, 0.32)
	shot("sun")
	s:Camera(CFrame.lookAt(Vector3.new(0, 5, 16), Vector3.new(0, 5.8, 0)), 60)
	s:Camera(CFrame.lookAt(Vector3.new(0, 4.6, 26), Vector3.new(0, 4.4, 0)), 36)
	for i = 1, 4 do
		put(Inkwell.page(kit), -14.4 + i * 5.8, 1.4, 0.7, i)
	end
	put(Inkwell.page(kit), 0, -3.2, 0.7, 5)
	shot("page")
	s:Camera(CFrame.lookAt(Vector3.new(0, 5, 16), Vector3.new(0, 5.8, 0)), 60)
	local white, bright = Inkwell.white(kit), Inkwell.bright(kit)
	local place = CFrame.new(0, 0.05, 0) * CFrame.Angles(0, math.pi, 0)
	for _, i in { 3, 6, 7, 8, 9, 10 } do
		local room = if i == 10 then bright else white
		room:Put(place)
		table.insert(all, room)
		local land = Inkwell.land(kit)
		land:Show(i, CFrame.new(0, 0, -11) * CFrame.Angles(0, math.pi, 0))
		table.insert(all, land)
		shot("land " .. i)
	end
	local floor = CFrame.new(0, 0.3, 3) * CFrame.Angles(0, math.pi, 0)
	Inkwell.puddle(kit, 1):Put(floor * CFrame.new(5, 0, 0), Vector3.new(2, 1, 2))
	Inkwell.run(kit):Put(floor * CFrame.new(-3, 0, 0), Vector3.new(6, 1, 6))
	put(Inkwell.sheet(kit), -9, 8, 2)
	put(Inkwell.stroke(kit), 2, 8, 6)
	shot("flat")
end
