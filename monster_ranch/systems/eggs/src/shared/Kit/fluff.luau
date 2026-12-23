-- The egg of the Fluff Peaks: a cloud that sleeps, with a smile, and breathes (World/Egg).
local Shell = require(script.Parent.Parent.Shell)

return Shell.halves("fluff", { inside = 0xE6E2FF, edge = 0xFFFFFF, material = "Snow" }, function(make)
	local Shape, c = make.Shape, make.colours
	local egg = Shell.body(Shape, { sides = 12, smooth = 1, colour = c.base })
	egg:Paint(function(_, y, _, _, _, _, colour)
		return if y < -0.7 then c.second elseif y < 0 then 0xEDEAFF else colour
	end)
	-- Three big tufts make it a cloud from far away.
	for _, tuft in
		{
			{ 0.35, 1.95, 0, 0.62 },
			{ -0.5, 1.6, 0.1, 0.72 },
			{ 1.1, 0.25, -0.35, 0.6 },
			{ -1.12, 0.2, -0.3, 0.6 },
			{ 0.7, -1.3, 0.35, 0.72 },
			{ -0.6, -1.4, -0.2, 0.7 },
		}
	do
		egg:Add(
			Shape.ball(tuft[4] * 2, 2):Paint(if tuft[2] < -0.7 then c.second else c.base),
			tuft[1],
			tuft[2],
			tuft[3]
		)
	end
	local pieces = make.Craft.fluff(egg, {
		unit = 3.4,
		puffs = 26,
		length = 0.2,
		seed = 6,
		where = function(x, y, z)
			-- Not over the face.
			return not (z > 0.7 and math.abs(x) < 1 and y > -0.5 and y < 0.8)
		end,
	})
	local face = Shape.new()
	for _, side in { -1, 1 } do
		local lid = {}
		for index = 0, 4 do
			local u = index / 4 * 2 - 1
			lid[index + 1] = { side * 0.52 + u * 0.27, 0.32 + 0.16 * (u * u) - 0.1, 0 }
		end
		for _, point in lid do
			point[3] = 1.5 - 0.22 * point[1] * point[1]
		end
		face:Add(Shape.tube(lid, 0.06, { sides = 4, smooth = 2, colour = c.ink }))
		face:Add(
			Shape.ball(Vector3.new(0.42, 0.24, 0.1), 2):Paint(c.third):Turn(0, side * 26, 0),
			side * 0.82,
			-0.02,
			1.3
		)
	end
	face:Add(
		Shape.tube(
			{ { -0.16, -0.04, 1.5 }, { 0, -0.14, 1.53 }, { 0.16, -0.04, 1.5 } },
			0.05,
			{ sides = 4, smooth = 2, colour = c.ink }
		)
	)
	pieces[1].shape:Add(face:Minor():Calm(0.8))
	return pieces
end)
