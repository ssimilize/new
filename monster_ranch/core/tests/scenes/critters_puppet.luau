-- The workshop's line in the game: every form beside the player at 20 kg, 160 kg, 1 t, 30 t.
return function(s)
	local C = s.Core.Critters
	s:Avatar(CFrame.new(-4, 0, 0) * CFrame.Angles(0, math.pi, 0))
	local x = -1
	for _, kg in { 20, 160, 1000, 12000 } do
		local pet = C.New({ line = "staticat", kg = kg, still = true, own = true, detail = "full" })
		local wide = pet.height * 0.95
		pet:Place(CFrame.new(x + wide / 2, 0, -pet.height * 0.3) * CFrame.Angles(0, math.pi + 0.35, 0))
		x += wide + 1
	end
	s:Camera(CFrame.lookAt(Vector3.new(11, 9, 40), Vector3.new(11, 7, 0)), 40)
	s:Step(3)
	s:Shot("four forms")
end
