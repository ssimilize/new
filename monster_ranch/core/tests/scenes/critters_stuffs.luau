-- One monster in all nine stuffs, made by the game itself: near, and small as at thirty metres. Another one: a copy of this file in
-- build/ with another WANT (line, form, coat or false, stuffs or "all"), drawn with python tools/shot.py build/<copy>.scene.luau
local WANT = { "staticat", 3, false, "all" }

return function(s)
	local C = s.Core.Critters
	local want = WANT
	-- Nobody plays here: a body may take its seconds in one go.
	require(s.c.core.Cover).Share = function()
		return 2
	end
	local names = {}
	for _, row in require(game:GetService("ReplicatedStorage").Content.Stuffs).List do
		if want[4] == "all" or table.find(string.split(want[4] :: string, "+"), row.id) then
			table.insert(names, row.id)
		end
	end
	local cols, pets = math.min(5, #names), {}
	for i, name in names do
		local c, r = (i - 1) % cols, (i - 1) // cols
		local at = Vector3.new(c * 6.6 + r * 3.3, r * 7.2, -r * 5)
		local pet = C.New({
			line = want[1],
			form = want[2],
			coat = want[3] or nil,
			stuff = name,
			size = 5,
			still = true,
			detail = "full",
		})
		pet:Place(CFrame.new(at) * CFrame.Angles(0, math.pi + 0.45, 0))
		if r > 0 then
			local shelf = Instance.new("Part")
			shelf.Anchored, shelf.Size, shelf.CFrame =
				true, Vector3.new(6.4, 0.4, 5), CFrame.new(at - Vector3.new(0, 0.2, 0))
			shelf.Color = Color3.fromRGB(214, 205, 196)
			shelf.Parent = workspace
		end
		table.insert(pets, pet)
	end
	for _ = 1, 40 do
		s:Step(1)
		local all = true
		for _, pet in pets do
			all = all and pet.mesh ~= nil and pet.light == false
		end
		if all then
			break
		end
	end
	for i, pet in pets do
		local template = pet.puppet and pet.puppet.parts[1].from
		print(
			names[i],
			template and template.triangles,
			template and template.side,
			template and template.seconds
		)
	end
	local wide = (cols - 1) * 6.6 + (if #names > cols then 3.3 else 0)
	local high = if #names > cols then 6.2 else 2.9
	s:Camera(
		CFrame.lookAt(Vector3.new(wide / 2, high + 2.5, 24 + wide * 0.55), Vector3.new(wide / 2, high, 0)),
		32
	)
	s:Shot("near")
end
