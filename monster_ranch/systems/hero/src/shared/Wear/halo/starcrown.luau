--!native
-- Starcrown: a ring of light behind the head with five stars on it. Comes with the awakening of the storm.
local V = Vector3.new
return {
	id = "starcrown",
	slot = "halo",
	name = "Starcrown",
	set = "stormstar",
	tier = 5,
	channels = { "glow", "metal" },
	make = function(w)
		local Loft, Shape = w.Loft, w.Shape
		local c = w.colours
		local head = w.M.head
		-- Standing behind her, a little tilted: seen from the front it frames the hair, from behind it lies over it.
		local place = CFrame.new(head + V(0, 0.55, 1.05)) * CFrame.Angles(math.rad(-78), 0, 0)
		local function put(shape: any, at: CFrame, finish: string, line: any)
			w:Put(
				Shape.new():Add(shape, place * at),
				{ name = "halo", bind = "neck", finish = finish, line = line, home = "neck" }
			)
		end
		put(Loft.hoop(1.66, 0.16, 0.1, { sides = 36, colour = c.glow }), CFrame.identity, "glow", false)
		put(Loft.hoop(1.88, 0.06, 0.06, { sides = 36, colour = c.metal }), CFrame.identity, "glow", false)
		for i = -3, 3 do
			local a = math.rad(i * 34)
			local r = if i == 0 then 0.46 elseif math.abs(i) == 1 then 0.32 else 0.22
			local star = Loft.star(r, 0.46, 0.16, c.metal)
			put(star, CFrame.Angles(0, -a, 0) * CFrame.new(0, 0, -1.76), "gold", 0.02)
		end
	end,
}
