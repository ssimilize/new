-- Somebody whose first minute is over, with the pets, stars and worlds a spec asks for.
return function(t)
	local Child = require("./Child")(t)
	local Laws = t.Content("Laws")

	-- options = { pets = { { line, kg } }, jump, fly, jar, open, places, seen, clients }
	return function(options: any): any
		local h, p = Child.server()
		local Pets = h:System("Pets")
		for _, row in options.pets do
			Pets:Welcome(p, row[1])
			h:Section(p, "Pets").pets[row[1]].eaten = Laws.eatenFor(row[2])
		end
		local save = h:Section(p, "Pets")
		save.team = { jump = options.jump or { options.pets[1][1] }, fly = options.fly or {} }
		save.jar = options.jar or 0
		h:Section(p, "Worlds").open = options.open or 1
		h:Section(p, "Seesaw").places = options.places or 1
		h:Section(p, "Flight").last = 100
		local opening = h:Section(p, "Opening")
		opening.thrown, opening.done, opening.seen = true, true, options.seen or {}
		p = h:Rejoin(p, 1) -- the save is read again, so everybody knows
		local me = Child.join({ h = h, p = p, clients = options.clients })
		local pad = t.Content("Sky").plot(1) * me.c.globals.CFrame.new(t.Content("Ranch").PAD)
		me.c.character:PivotTo(pad + t.Roblox.Vector3.new(0, 3, 0))
		return me
	end
end
