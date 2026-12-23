-- The ten coats: on babies seen from close by, and on giants seen from 200 studs. A coat must be known from both.
--   python tools/shot.py fx_coats --strip 2 --size 1500x760
-- With the coats' colours on the skin (small copies of the textures are enough, <folder>/<form>.png):
--   PET_PICTURES="<folder>|<forms>" python tools/shot.py fx_coats ...
return function(s)
	local C = s.Core.Critters
	local coats = s.Content.Coats.List
	local LINES = {
		"budling",
		"pengling",
		"cindlet",
		"jellow",
		"nullkit",
		"mochibun",
		"scarabit",
		"yetikit",
		"wyrmlet",
		"inklet",
	}
	local pets, forms = {}, {}
	local function row(form: number, size: number, wide: number, high: number, turn: number)
		for _, pet in pets do
			pet:Destroy()
		end
		table.clear(pets)
		for i, coat in coats do
			local pet =
				C.New({ line = LINES[i], form = form, size = size, coat = coat.id, still = true, own = true })
			local column, up = (i - 1) % 5, (i - 1) // 5
			pet:Place(
				CFrame.new((column - 2) * wide, (1 - up) * high, 0) * CFrame.Angles(0, math.pi + turn, 0)
			)
			pets[i] = pet
			table.insert(forms, pet.rig.form)
		end
	end
	row(1, 1.6, 2.9, 3.3, 0.35)
	s:Camera(CFrame.lookAt(Vector3.new(0, 3, 13), Vector3.new(0, 2.8, 0)), 32)
	s:Step(2.6)
	s:Shot("babies, close")
	s:Step(0.45)
	s:Shot("babies, a moment later")
	row(4, 34, 62, 72, 0.35)
	s:Camera(CFrame.lookAt(Vector3.new(0, 76, 200), Vector3.new(0, 63, 0)), 42)
	s:Step(2.6)
	s:Shot("giants, 200 studs away")
	s:Step(0.45)
	s:Shot("giants, a moment later")
	print("forms " .. table.concat(forms, ","))
end
