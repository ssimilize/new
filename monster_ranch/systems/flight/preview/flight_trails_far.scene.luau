-- The eighteen trails on somebody else, near and from a ranch.    python tools/shot.py flight/flight_trails_far --strip 6 --size 568x320
return function(s)
	local Trails = s.Content.Trails
	local client, server
	s:Play({ systems = { "pets", "worlds", "eggs", "flight" }, clients = { "flight" } }, function(c, h)
		client, server = c, h
	end)
	client.kernel.Core.Stage.World("toon", 0)
	local rows = server.kernel.State:GlobalRoot("Flight").flyers
	local function show(id: string?)
		rows.u9001 = id
				and { at = client.kernel:Now(), top = 3.2, seconds = 14, leg = 1, crew = {}, trail = id }
			or nil
		server.kernel.State:DirtyGlobal({ "Flight", "flyers", "u9001" })
	end
	local function middle(): Vector3?
		local folder = s.workspace.Flight:FindFirstChild("Flyer")
		local scarf = folder and folder:FindFirstChild("Scarf")
		return scarf and scarf.Position
	end
	for index, trail in Trails.List do
		show(trail.id)
		s:Step(3.2, 1 / 30)
		local at = middle()
		if at then
			local out = (at * Vector3.new(1, 0, 1)).Unit
			local far = if index % 6 == 0 then 120 else 30
			s:Camera(
				CFrame.lookAt(at + out * far + Vector3.new(0, -far * 0.3, 0), at - Vector3.new(0, 4, 0)),
				55
			)
		end
		s:Shot(trail.name)
		show(nil)
		s:Step(1.2, 1 / 20)
	end
end
