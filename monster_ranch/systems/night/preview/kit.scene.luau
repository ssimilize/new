-- Everything sewn for the night, on a table.
-- python tools/shot.py night/kit --size 1136x640
return function(s)
	s:Play({ systems = {}, clients = {} })
	local Kit = s.Core.World.Kit
	local names = Kit:Names("night")
	Kit:Ready(names, 60)
	local x, z, tall = -14, 0, { bell = true, machine = true, gap = true }
	table.sort(names)
	for _, name in names do
		if not tall[string.sub(name, 7)] then
			local big = string.find(name, "chair") or string.find(name, "umbrella")
			Kit:Put(name, CFrame.new(x, if big then 0 else 1, z) * CFrame.Angles(0, 0.35, 0), {})
			x += 4
			if x > 14 then
				x, z = -14, z + 5
			end
		end
	end
	Kit:Put("night/bell", CFrame.new(-13, 0, -12), {})
	Kit:Put("night/gap", CFrame.new(-2, 0, -13), {})
	Kit:Put("night/machine", CFrame.new(11, 0, -13) * CFrame.Angles(0, -0.3, 0), {})
	s:Camera(CFrame.lookAt(Vector3.new(0, 17, 30), Vector3.new(0, 2, -2)), 58)
	s:Step(0.5)
	s:Shot("sewn for the night")
end
