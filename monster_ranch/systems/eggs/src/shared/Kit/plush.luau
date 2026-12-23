-- The egg of Plush Hills: stuffed, sewn, with a zip down its belly, a button and a big bow.
local Shell = require(script.Parent.Parent.Shell)

return Shell.halves("plush", { inside = 0xFFF4EA, edge = 0xFFFFFF, material = "Snow" }, function(make)
	local Shape, c = make.Shape, make.colours
	local egg = Shell.body(Shape, { sides = 12, smooth = 1, colour = 0xFF9CC4 })
	egg:Split(function(x, y, z)
		return y + 0.35 + 0.12 * math.sin(math.atan2(z, x) * 4)
	end, nil, c.third)
	local plain = egg:Clone()
	local pieces = make.Craft.plush(egg, {
		unit = 3.2,
		stitch = 0.06,
		fine = 0.4,
		seams = {
			function(x)
				return x + 0.62
			end,
		},
	})
	local on = Shape.new()
	-- The zip: a dark band, silver teeth, a puller that hangs down.
	for index = 0, 7 do
		local y = 1.05 - index * 0.29
		local z, _, ny = plain:Front(0.42, y)
		if z then
			local tilt = -math.deg(math.asin(ny :: number))
			local side = if index % 2 == 0 then 1 else -1
			on:Add(
				Shape.box(Vector3.new(0.46, 0.34, 0.08), { colour = c.ink }):Turn(tilt, 14, 0),
				0.42,
				y,
				z :: number + 0.02
			)
			on:Add(
				Shape.box(Vector3.new(0.26, 0.13, 0.12), { colour = 0xF3F5FF }):Turn(tilt, 14, 0),
				0.42 + side * 0.07,
				y,
				z :: number + 0.08
			)
		end
	end
	local z = plain:Front(0.42, 1.05)
	on:Add(Shape.ball(Vector3.new(0.36, 0.4, 0.22), 2):Paint(0xF3F5FF), 0.42, 1.14, z + 0.08)
	on:Add(
		Shape.slab(Shape.Outline.leaf(0.62, 0.3, 3), 0.12, { colour = c.second }):Turn(0, 0, 80),
		0.5,
		0.78,
		z + 0.24
	)
	-- One button of another coat.
	local bz, nx, ny, nz = plain:Front(-0.95, 0.35)
	make.Craft.Details.stand(
		on,
		make.Craft.Details.button(0.62, c.accent, 0xFFF6E0),
		{ -0.95, 0.35, bz, nx, ny, nz },
		1,
		1,
		0.3,
		0,
		0
	)
	-- The bow.
	for _, side in { -1, 1 } do
		on:Add(
			Shape.ball(Vector3.new(1.05, 0.78, 0.5), 2, 2.6):Paint(c.accent):Taper(1, 1):Turn(0, 0, side * 24),
			side * 0.62,
			2.18,
			0.1
		)
		on:Add(
			Shape.ball(Vector3.new(0.34, 0.8, 0.24), 1, 2.6):Paint(c.accent):Turn(-24, 0, side * 26),
			side * 0.36,
			1.76,
			0.62
		)
	end
	on:Add(Shape.ball(0.5, 2):Paint(c.third), 0, 2.12, 0.2)
	on:Shade({ hollow = 0.3, contact = 0.3 })
	pieces[1].shape:Add(on:Minor())
	return pieces
end)
