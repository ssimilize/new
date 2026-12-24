-- What the ring weighs: bodies, things, triangles by the packed meshes. Prints; one shot so that the tool is content.
return function(s)
	s:Play({ systems = {}, clients = { "ring_lab" } })
	local Ring = s.kernel:Get("RingLab")
	local game = Ring.Open({ mine = "staticat", wild = "gravitoad", seed = 3 })
	repeat
		s:Step(0.2)
	until Ring.Ready()
	Ring.Pair(4, 4)
	s:Step(1)
	local function try(name, read)
		local ok, value = pcall(read)
		print("ring", name, if ok then value else "?")
	end
	local parts, bodies = 0, 0
	for _, one in s.workspace:GetDescendants() do
		if one:IsA("BasePart") then
			parts += 1
		end
	end
	for _, who in { "me", "it" } do
		for size = 1, 4 do
			bodies += if game[who].bodies[size].mesh then 1 else 0
		end
	end
	print("ring parts", parts, "bodies with a mesh", bodies)
	try("critters", function()
		local text = ""
		for key, value in s.Core.Critters.Stats() do
			text ..= tostring(key) .. "=" .. tostring(value) .. " "
		end
		return text
	end)
	try("templates", function()
		local text = ""
		for key, one in game.me.bodies[1].world.meshes.ready do
			if type(one) == "table" and one.parts then
				text ..= tostring(key) .. "=" .. tostring(one.triangles) .. "  "
			end
		end
		return text
	end)
	s:Shot("cost")
end
