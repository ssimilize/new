-- Whoever left the footprints, and a sunflower of the Washing Street: only the things, no game. python tools/shot.py story/face --strip 2
-- --size 800x600
return function(s)
	local Kit = s.Core.World.Kit
	local V = Vector3.new
	local names = {
		"toon/print_head",
		"toon/print_look",
		"toon/print_glad",
		"toon/print_lean",
		"toon/print_body",
		"toon/street_stalk",
		"toon/street_leaves",
		"toon/street_bloom",
		"toon/street_sad",
	}
	local O = V(0, 300, 0)
	local floor = Instance.new("Part")
	floor.Anchored, floor.Size, floor.Position = true, V(600, 1, 600), O - V(0, 0.5, 0)
	floor.Color, floor.Material = Color3.fromRGB(94, 178, 226), Enum.Material.SmoothPlastic
	floor.Parent = s.workspace
	-- Lying on the water, its top away from the eye; drawn from +y, so x is turned round.
	local function face(x: number, z: number, eyes: string, open: number)
		local lies = CFrame.new(O + V(x, 0.3, z)) * CFrame.Angles(0, math.pi, 0)
		Kit:Put("toon/print_lean", lies * CFrame.new(0, -0.05, 0))
		Kit:Put("toon/print_head", lies)
		local look = Kit:Put(eyes, lies * CFrame.new(0, 0, 24))
		look.Size = V(look.Size.X, look.Size.Y, look.Size.Z * open)
	end
	Kit:Ready(names, 30)
	face(-45, 30, "toon/print_look", 1)
	face(45, 30, "toon/print_glad", 1)
	s:Avatar(CFrame.new(O + V(0, 0, 40)))
	s:Camera(CFrame.lookAt(O + V(0, 130, 95), O + V(0, 0, 0)), 50)
	s:Step(0.2)
	s:Shot("it looks, and it is glad")
	s:Camera(CFrame.lookAt(O + V(-45, 60, 70), O + V(-45, 0, 0)), 58)
	s:Step(0.1)
	s:Shot("as from the raised eye")
	local far = O + V(0, 0, -260)
	for i, hangs in { true, false } do
		local at = CFrame.new(far + V(if hangs then -14 else 14, 0.5, 0))
		for n, lean in if hangs then { 4, 14, 32, 38, -6 } else { 1, -3, -4, -2, -10 } do
			at *= CFrame.Angles(math.rad(lean), 0, 0)
			if n == 5 then
				Kit:Put(if hangs then "toon/street_sad" else "toon/street_bloom", at)
				break
			end
			Kit:Put("toon/street_stalk", at)
			if n == 2 then
				Kit:Put("toon/street_leaves", at)
			end
			at *= CFrame.new(0, 5, 0)
		end
	end
	s:Avatar(CFrame.new(far + V(0, 0, 8)))
	s:Camera(CFrame.lookAt(far + V(0, 8, 44), far + V(0, 12, 0)), 50)
	s:Step(0.2)
	s:Shot("under the cloth, and after it")
	s:Camera(CFrame.lookAt(far + V(-14, 6, 26), far + V(-14, 14, 4)), 50)
	s:Step(0.1)
	s:Shot("from below into her face")
end
