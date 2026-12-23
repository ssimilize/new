-- The shop corner on the ranch: Hermann, the chest, the mirror, and what they do.
-- python tools/shot.py decor/decor_corner --strip 3 --size 1136x640
return function(s)
	local Laws, Sky = s.Content.Laws, s.Content.Sky
	local plot = Sky.plot(1)
	local c = s:Play({
		systems = { "pets", "worlds", "eggs", "flight", "seesaw", "ranch", "decor", "toys" },
		clients = { "pets", "worlds", "world_toon", "ranch", "decor", "toys" },
	}, function(_, h, player)
		for line, kg in { staticat = 6, budling = 40, bubblin = 3000 } do
			h:System("Pets"):Welcome(player, line)
			local pet = h:Section(player, "Pets").pets[line]
			pet.eaten, pet.hearts, pet.shown = Laws.eatenFor(kg, 0), 40, Laws.form(kg)
		end
		h.kernel.State:Dirty(player, { "profile", "Pets", "pets" })
		h.kernel.State:FlushAll()
	end)
	local Kit = s.Core.World.Kit
	Kit:Ready(Kit:Names("toon"), 100)
	Kit:Ready(Kit:Names("corner"), 60)
	c.character.PrimaryPart.CFrame = plot * CFrame.new(47, 3, 16)
	s:Avatar(plot * CFrame.new(40, 0, 27) * CFrame.Angles(0, 2.4, 0))
	s:Step(2)
	local parts = c.kernel:Get("Decor"):_parts()
	parts.play.next, parts.play.giant = math.huge, math.huge
	local function look(from: Vector3, to: Vector3, lens: number)
		s:Camera(plot * CFrame.lookAt(from, to), lens)
		s:Step(0.05)
	end
	local troupe = parts.troupe
	local pieces = troupe.pieces
	look(Vector3.new(18, 12, 6), Vector3.new(41, 4, 42), 46)
	s:Shot("the corner")
	look(Vector3.new(33, 6, 18), Vector3.new(46, 4.5, 40), 46)
	pieces.corner_wagon:Touch(troupe.player, "touch")
	s:Step(0.45)
	s:Shot("Hermann")
	s:Step(2)
	look(Vector3.new(26, 6, 24), Vector3.new(36, 3.5, 41), 50)
	pieces.corner_chest:Touch(troupe.player, "touch")
	pieces.corner_mirror:Touch(troupe.player, "touch")
	s:Step(0.35)
	s:Shot("chest and mirror")
	s:Step(2)
	local guest = troupe.cast:Take("staticat", 12)
	guest.piece = pieces.corner_chest
	guest.Body:Place(plot * CFrame.new(32, 0, 27))
	pieces.corner_chest:Touch(guest, "pet")
	s:Step(0.45)
	s:Shot("a pet for the chest")
	s:Step(2.9)
	s:Shot("and out again")
	s:Step(3)
	look(Vector3.new(33, 6, 18), Vector3.new(46, 4.5, 40), 46)
	pieces.corner_wagon:Touch(guest, "giant")
	s:Step(0.6)
	s:Shot("a giant came by")
	s:Step(2.6)
	s:Shot("one eye has a look")
	s:Step(4)
	pieces.corner_wagon:Touch(troupe.player, "tap")
	s:Step(1.4)
	s:Shot("his shelf")
	s:Step(0.1)
	s:Shot("end")
end
