-- One body in all nine stuffs. ARGS: line, form, far?, from, to
return function(s)
	local C = s.Core.Critters
	local Stuffs = require(game:GetService("ReplicatedStorage").Systems.Stuffs.Stuffs)
	local line, form, far =
		ARGS[1] ~= "" and ARGS[1] or "staticat", tonumber(ARGS[2] or "3"), ARGS[3] == "far"
	local only = ARGS[4] and string.split(ARGS[4], "+") or Stuffs.List
	local dressed = {}
	local cols = if #only > 4 then 5 else #only
	for i, name in only do
		local pet = C.New({
			line = line,
			form = form,
			size = 5,
			still = true,
			detail = if far then "light" else "full",
		})
		local c, r = (i - 1) % cols, (i - 1) // cols
		local at = CFrame.new(c * 7.2 + r * 3.6, r * 7.5, -r * 5) * CFrame.Angles(0, math.pi + 0.45, 0)
		pet:Place(at)
		if r > 0 then
			local shelf = Instance.new("Part")
			shelf.Anchored, shelf.Size, shelf.CFrame =
				true, Vector3.new(6.6, 0.4, 5), CFrame.new(at.Position - Vector3.new(0, 0.2, 0))
			shelf.Color = Color3.fromRGB(214, 205, 196)
			shelf.Parent = workspace
		end
		table.insert(dressed, { pet = pet, name = name, at = at })
	end
	s:Step(2.5)
	for _, one in dressed do
		local ok, made = pcall(Stuffs.make, line, tostring(form), one.name, far)
		if ok then
			one.on = Stuffs.wear(one.pet, made)
			print(
				string.format(
					"%s: %d triangles, %d corners, picture %d, painted %.2f s, all %.2f s",
					one.name,
					made.triangles,
					made.corners,
					made.side,
					made.painted,
					made.seconds
				)
			)
		else
			print("FAILED " .. one.name .. ": " .. tostring(made))
		end
	end
	local t = 0
	for _ = 1, 30 do
		t += 1 / 60
		for _, one in dressed do
			if one.on then
				one.on:Step(t)
				one.pet:Place(one.at * one.on:Offset(t))
			end
		end
		s:Step(1 / 60)
	end
	local wide = (cols - 1) * 7.2 + (if #only > cols then 3.6 else 0)
	local high = if #only > cols then 6.6 else 2.9
	s:Camera(
		CFrame.lookAt(Vector3.new(wide / 2, high + 2.5, 24 + wide * 0.62), Vector3.new(wide / 2, high, 0)),
		32
	)
	s:Shot(line .. " " .. form)
end
