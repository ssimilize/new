-- One line from 20 kg to 100 tons beside a player and a house, then the giant alone looking down at the player.
return function(s)
	local C = s.Core.Critters
	local function part(size, at, colour, class)
		local p = Instance.new(class or "Part")
		p.Size, p.CFrame, p.Color, p.Anchored = size, at, colour, true
		p.Material = Enum.Material.SmoothPlastic
		p.Parent = s.workspace
	end
	local function house(at)
		part(Vector3.new(14, 9, 12), at * CFrame.new(0, 4.5, 0), Color3.fromRGB(255, 236, 200))
		part(Vector3.new(3, 6, 0.4), at * CFrame.new(0, 3, 6.1), Color3.fromRGB(120, 78, 50))
		for side = -1, 1, 2 do
			part(
				Vector3.new(16, 6, 8),
				at * CFrame.new(0, 12, 4 * side) * CFrame.Angles(0, if side == 1 then math.pi else 0, 0),
				Color3.fromRGB(220, 84, 66),
				"WedgePart"
			)
		end
	end
	house(CFrame.new(-26, 0, -16))
	s:Avatar(CFrame.new(-14, 0, 4) * CFrame.Angles(0, math.pi, 0))
	local x = -8.5
	local pets = {}
	for i, kg in { 20, 160, 1000, 8000, 30000, 100000 } do
		local pet = C.New({ line = "staticat", kg = kg, still = true, own = true, detail = "full" })
		local wide = pet.height * 0.95
		pet:Place(CFrame.new(x + wide / 2, 0, -pet.height * 0.5) * CFrame.Angles(0, math.pi + 0.35, 0))
		x += wide + 1.5
		pets[i] = pet
	end
	s:Camera(CFrame.lookAt(Vector3.new(16, 14, 78), Vector3.new(16, 14, 0)), 44)
	s:Step(1)
	s:Shot("20 kg to 100 tons")
	local giant = pets[6]
	local at = giant.place * Vector3.new(0, 0, -giant.height * 0.9)
	s:Avatar(CFrame.new(at) * CFrame.Angles(0, 0.35, 0))
	giant:LookAt(at + Vector3.new(0, 4, 0))
	s:Step(2)
	s:Camera(CFrame.lookAt(at + Vector3.new(-9, 5, 16), giant.place.Position + Vector3.new(0, 17, 0)), 70)
	s:Shot("the giant looks down")
	giant:Do("doze")
	s:Step(3)
	s:Shot("one eye open")
end
