-- White in the light of the worlds, without the correction of Toon: which painted colour comes out as white?
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, Toon = require(HeroFx.Preview), require(HeroFx.Build.Toon)
	Toon.Fit = false
	local LIST = {}
	for _, r in { 195, 210, 225 } do
		for _, b in { 195, 205, 215, 225, 235, 245, 255 } do
			table.insert(LIST, r * 65536 + r * 256 + b)
		end
	end
	for _, world in { "toon", "moon" } do
		local hero = P.hero(s, { set = "surge", world = world })
		hero:Place(CFrame.new(0, 0, 40))
		hero:Effect({
			id = "white",
			slot = "aura",
			budget = { particles = 0 },
			start = function(kit)
				for i, colour in LIST do
					local thing = Toon.thing(kit, "white" .. i, function(w)
						local card = Toon.card(w)
						card:Fill({ -0.5, -0.5, 0.5, -0.5, 0.5, 0.5, -0.5, 0.5 }, colour)
						return card.shape
					end, { line = 0, tones = false })
					thing:Put(CFrame.new(4 - (i - 1) % 7, 5 - (i - 1) // 7, 0))
				end
				return {}
			end,
			step = function() end,
		})
		s:Camera(CFrame.lookAt(Vector3.new(1, 4, -9), Vector3.new(1, 4, 0)), 50)
		P.run(s, hero, 0.2)
		s:Shot(world)
		hero:Destroy()
	end
	Toon.Fit = true
end
