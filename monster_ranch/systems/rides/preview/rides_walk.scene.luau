-- On a giant's head: up, a walk, the washing line, the pond, a nap.
return function(s)
	local shared = game:GetService("ReplicatedStorage").Systems.Rides
	local Cast, Spots = require(shared.Cast), require(shared.Spots)
	local Sky = require(game:GetService("ReplicatedStorage").Content.Sky)
	local plot, friend
	local c, h, player = s:Play({
		systems = Cast.SYSTEMS,
		clients = Cast.CLIENTS,
		startTime = 1798891200 + 60,
	}, function(c, h, one)
		Cast.fill(h, one, 1, s.Content.Laws)
		friend = h:Join(nil, "Ana")
		h:System("Ranch")
		h.kernel.State:FlushAll()
		c:Advance(0.2)
	end)
	plot = Sky.plot(h:System("Ranch"):PlotOf(player))
	local Rides, Pets = c.kernel:Get("Rides"), c.kernel:Get("Pets")
	local parts = Rides:_parts()
	local line = "aurowl"
	s:Step(1, 0.05)
	local body = Pets:Body(line)
	local avatar: any
	local wish = Vector3.zero
	function parts.world.wish()
		return wish
	end
	local function show(label: string, from: Vector3?, look: Vector3?)
		local at = parts.rider.Mount and parts.rider.Mount.Body.place.Position
			or c.character.PrimaryPart.Position
		s:Camera(
			c.globals.CFrame.lookAt(
				at + (from or Vector3.new(16, 14, 22)),
				at + (look or Vector3.new(0, 8, 0))
			),
			60
		)
		s:Step(0.04)
		if avatar then
			avatar:Destroy()
		end
		avatar = s:Avatar(c.character.PrimaryPart.CFrame * CFrame.new(0, -3, 0))
		s:Shot(label)
	end
	local function to(place: Vector3, seconds: number)
		for _ = 1, seconds * 10 do
			local mount = parts.rider.Mount
			local way = (plot * place - mount.Body.place.Position) * Vector3.new(1, 0, 1)
			wish = if way.Magnitude > 1.5 then way.Unit else Vector3.zero
			s:Step(0.1, 0.05)
		end
		wish = Vector3.zero
	end
	body:Place(plot * CFrame.new(Spots.LINE + Vector3.new(-1.5, 0, -26)))
	c.character:PivotTo(body.place * CFrame.new(5, 3, -4))
	s:Step(0.5, 0.05)
	Rides:Ride()
	s:Step(0.4, 0.05)
	show("up")
	s:Step(1, 0.05)
	show("sits", plot.LookVector * 20 + Vector3.new(0, 8, 0))
	to(Spots.LINE + Vector3.new(-1.5, 0, -4.5), 1.5)
	show("ducks", plot.RightVector * 24 + Vector3.new(0, 9, 0))
	to(Spots.LINE + Vector3.new(-1.5, 0, 14), 1.4)
	show("blind", plot.LookVector * -17 + plot.RightVector * -9 + Vector3.new(0, 9, 0))
	s:Step(2.6, 0.05)
	body:Place(plot * CFrame.new(Spots.POND + Vector3.new(8, 0, 6)))
	to(Spots.POND, 1.2)
	show("wades", plot.RightVector * 20 + Vector3.new(0, 12, 0) + plot.LookVector * 12)
	s:Step(1.9, 0.05)
	show(
		"sprays",
		plot.RightVector * 20 + Vector3.new(0, 12, 0) + plot.LookVector * 12,
		Vector3.new(0, 10, 0)
	)
	parts.rider:Trick("nap")
	s:Step(2.5, 0.05)
	show("nap", plot.RightVector * 14 + plot.LookVector * 10 + Vector3.new(0, 9, 0), Vector3.new(0, 4, 0))
	parts.rider:Trick("hop")
	s:Step(0.7, 0.05)
	show("hop", plot.RightVector * 24 + Vector3.new(0, 10, 0), Vector3.new(0, 9, 0))
	return friend
end
