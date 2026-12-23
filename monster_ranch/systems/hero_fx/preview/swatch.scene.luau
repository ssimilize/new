-- What the painted colours of effects become in the light of the worlds: ten colours, as they are and at 0.85 and 0.7.
return function(s)
	local HeroFx = game:GetService("ReplicatedStorage").Systems.HeroFx
	local P, Toon = require(HeroFx.Preview), require(HeroFx.Build.Toon)
	local LIST =
		{ 0xFFFFFF, 0xFDF0D0, 0xFCA848, 0xFF6F61, 0x85233D, 0x2A1430, 0x808080, 0x4FA8E8, 0x6FBF5A, 0xFF9DAE }
	for _, world in { "toon", "moon" } do
		local hero = P.hero(s, { set = "surge", world = world })
		hero:Place(CFrame.new(0, 0, 40))
		hero:Effect({
			id = "swatch",
			slot = "aura",
			budget = { particles = 0 },
			start = function(kit)
				for row, share in { 1, 0.85, 0.7 } do
					for i, colour in LIST do
						local thing = Toon.thing(kit, "swatch" .. row .. " " .. i, function(w)
							local card = Toon.card(w)
							card:Fill(
								{ -0.5, -0.5, 0.5, -0.5, 0.5, 0.5, -0.5, 0.5 },
								w.Colour.mix(0x000000, colour, share)
							)
							return card.shape
						end, { line = 0, tones = false })
						thing:Put(CFrame.new(5.5 - i, 5 - row, 0))
					end
				end
				return {}
			end,
			step = function() end,
		})
		s:Camera(CFrame.lookAt(Vector3.new(0, 3, -12), Vector3.new(0, 3, 0)), 34)
		P.run(s, hero, 0.2)
		s:Shot(world)
		hero:Destroy()
	end
end
