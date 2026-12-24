-- The ranch next door: from home, from the gate, inside, and when its owner flies. python tools/shot.py ranch/ranch_neighbours --strip 3
return function(s)
	local home = require(game:GetService("ReplicatedStorage").Systems.Ranch.Homes)(s)
	local Lines, Sky, Toys = s.Content.Lines, s.Content.Sky, s.Content.Toys
	local function row(user, name, from, sizes, pages, pile)
		local pets = {}
		for index, kg in sizes do
			local line = Lines.List[(from + index * 5) % #Lines.List + 1]
			pets[line.id] = {
				kg = kg,
				rank = index % 4,
				twins = 0,
				gift = index % 3,
				job = if index <= 3 then index else 0,
			}
		end
		local hats, count = {}, 0
		for _, line in Lines.List do
			if pets[line.id] and count < 5 then
				count += 1
				hats[line.id] = Toys.Hats[(count * 4) % #Toys.Hats + 1].id
			end
		end
		return { user = user, name = name, best = 900, pages = pages, pile = pile, pets = pets, hats = hats }
	end
	local c, h, _, Ranch, plot = home({
		pets = { { "staticat", 9 }, { "budling", 40 } },
		jump = { "budling" },
		open = 2,
		mama = false,
		clients = { "pets", "worlds", "world_toon", "flight", "seesaw", "ranch", "toys" },
		others = {
			[2] = row(9002, "Mika", 0, { 30, 120, 9, 4, 700, 2, 60000, 900000 }, { 1, 2, 4, 5 }, 6),
			[3] = row(9003, "Sunny_Bear", 2, { 5, 14, 3, 200000 }, { 1 }, 3),
			[8] = row(9008, "Leo", 3, { 12, 2, 30000 }, {}, 1),
		},
	})
	s:Step(4)
	local all = Ranch:_parts().neighbours
	local next_ = Sky.plot(2)
	local function look(label, frame, from, at, fov)
		s:Camera(
			CFrame.lookAt((frame * CFrame.new(from)).Position, (frame * CFrame.new(at)).Position),
			fov or 60
		)
		s:Step(0.1)
		s:Shot(label)
	end
	local side = plot:PointToObjectSpace(next_.Position)
	look("from home", plot, Vector3.new(0, 14, 0) - side.Unit * 40, side + Vector3.new(0, 10, 0), 60)
	local me = next_ * CFrame.new(3, 0, -68) * CFrame.Angles(0, math.pi, 0)
	c.character:PivotTo(me * CFrame.new(0, 3, 0))
	s:Avatar(me)
	s:Step(9)
	look("gate", next_, Vector3.new(8, 9, -88), Vector3.new(0, 7, -20), 65)
	me = next_ * CFrame.new(8, 0, -14) * CFrame.Angles(0, math.rad(130), 0)
	c.character:PivotTo(me * CFrame.new(0, 3, 0))
	s:Avatar(me)
	s:Step(1.2)
	look("inside", next_, Vector3.new(22, 13, -36), Vector3.new(-8, 3, 12), 65)
	h.kernel.State:GlobalRoot("Flight").flyers.u9002 =
		{ at = c.kernel:Now(), top = 1, seconds = 30, leg = 1, crew = {} }
	h.kernel.State:DirtyGlobal({ "Flight", "flyers", "u9002" })
	s:Camera(
		CFrame.lookAt((next_ * CFrame.new(16, 12, -52)).Position, (next_ * CFrame.new(-2, 7, -32)).Position),
		60
	)
	for _ = 1, 40 do
		s:Step(0.1)
		if all.Homes.p2.flies then
			break
		end
	end
	s:Step(0.6)
	s:Shot("jump")
	s:Step(0.35)
	s:Shot("shoot")
	s:Step(0.6)
	s:Shot("up")
end
