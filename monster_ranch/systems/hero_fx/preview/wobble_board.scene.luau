-- Everything Mould can make, for a look at the material and the silhouettes.
return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P = require(shared.Preview)
	local Mould = require(shared.Build.Mould)
	local V = Vector3.new
	local last = nil
	local hero = P.hero(s, { set = "wobble" })
	hero:Pose("stand")
	local function show(label: string, from: Vector3, at: Vector3, lens: number, fn: (any) -> ())
		s:Camera(CFrame.lookAt(from, at), lens)
		if last then
			last:Stop(true)
		end
		last = hero:Effect({
			id = "board" .. label,
			slot = "aura",
			name = "Board",
			line = "-",
			tier = 1,
			channels = { "main" },
			budget = { particles = 0, parts = 90, lights = 0 },
			start = function(kit)
				return { kit = kit, put = fn(kit) }
			end,
			step = function(state)
				state.put()
			end,
		})
		P.film(s, hero, { from = 0.2, to = 0.2, count = 1, label = label .. " " })
	end
	show("cubes", V(0, 3.4, -11), V(0, 2.2, 0), 40, function(kit)
		local list = {}
		for i = 1, 5 do
			list[i] = Mould.cube(kit, i)
		end
		local ring = Mould.ring(kit)
		return function()
			for i, one in list do
				local side = i - 3
				one:Show(
					({ "smile", "hold", "happy", "oh", "smile" })[i],
					CFrame.new(-side * 2.1, 0, if i == 3 then -2.6 else -1.2),
					V(0.85, 0.85, 0.85)
				)
			end
			ring:Put(CFrame.new(0, 0.05, 0), V(4.4, 1, 4.4))
		end
	end)
	show("pudding", V(0, 4.2, -15), V(0, 3.4, 0), 40, function(kit)
		local pudding, plate, tin = Mould.pudding(kit), Mould.plate(kit), Mould.tin(kit)
		return function()
			pudding:Show(1, CFrame.new(), V(1, 1, 1))
			plate:Put(CFrame.new(0, 0.05, 0), V(4.4, 1, 4.4))
			tin:Put(CFrame.new(-7, 0, 1), V(0.9, 0.9, 0.9))
		end
	end)
	show("small", V(0, 3.4, -11), V(0, 2.6, 0), 40, function(kit)
		local spoon, cherry = Mould.spoon(kit), {}
		for i = 1, 3 do
			cherry[i] = Mould.cherry(kit)
		end
		return function()
			spoon:Put(CFrame.new(-3.4, 1, 0), V(0.6, 0.6, 0.3))
			for i, one in cherry do
				one:Show(i, CFrame.new(5 - i * 1.4, 0.2, -1), V(1, 1, 0.3))
			end
		end
	end)
	for i, mood in { "sleep", "up", "happy" } do
		show("fish " .. mood, V(0, 3.4, -13), V(0, 2.6, 0), 42, function(kit)
			local fish, arms = Mould.fish(kit), Mould.arms(kit, 7)
			return function()
				local place = CFrame.new(0, 3.2, 3)
				fish:Show(mood, place, V(3.1, 3.1, 3.1))
				arms:Put(place, 3.1, 0.6, i * 3 - 3)
			end
		end)
	end
end
