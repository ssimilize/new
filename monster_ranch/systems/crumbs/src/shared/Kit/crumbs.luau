-- One crumb of what a land is made of, about 1 across, the middle at the origin: `<land>/stuff_bit`. Twelve lie there at once, so few triangles.
local Ink = require(game:GetService("ReplicatedStorage").Systems.WorldToon.Ink)

local TAU = 2 * math.pi
local sin, cos = math.sin, math.cos

return {
	-- A drop of ink that has got out of its line, and looks about.
	["toon/stuff_bit"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, 0.72 }, { 0.1, 0.5 }, { 0.32, 0.16 }, { 0.46, -0.12 }, { 0.34, -0.4 }, { 0, -0.5 } },
			{ sides = 10, soft = 180, colour = 0x3A36C9 }
		)
		out:Paint(0x5D6BFF, function(x, y)
			return x < -0.1 and y > -0.2
		end)
		local pieces = make.Craft.toon(out, { unit = 1, line = 0.06, strokes = 0, shade = 0, shine = false })
		for _, side in { -1, 1 } do
			pieces[1].shape:Add(Ink.disc(Shape, 0.2, 0.27, 0xFFFFFF, 8), side * 0.15, -0.08, 0.45)
			pieces[1].shape:Add(Ink.disc(Shape, 0.09, 0.14, Ink.INK, 6), side * 0.13, -0.09, 0.465)
		end
		pieces[1].shape:Add(Ink.disc(Shape, 0.12, 0.2, 0xDCE2FF, 6):Turn(0, 0, -24), -0.2, 0.22, 0.27)
		return pieces
	end,

	-- A little ball of wool; its end sticks out.
	["plush/stuff_bit"] = function(make)
		local Shape = make.Shape
		local out = Shape.sheet(1, 1, {
			cells = { 14, 12 },
			soft = 180,
			colour = 0xF9749F,
			at = function(u, v) -- a ball whose skin goes up and down: seven turns of the thread
				local a, b = u * TAU, (v - 0.5) * math.pi
				local r = 0.46 + (if math.floor(v * 12 + 0.5) % 2 == 0 then 0.035 else -0.03)
				return cos(a) * cos(b) * r, sin(b) * r, -sin(a) * cos(b) * r
			end,
		})
		out:Paint(0xFFD9E6, function(_, y)
			return math.floor((math.asin(math.clamp(y / 0.46, -1, 1)) / math.pi + 0.5) * 6) % 3 == 1
		end)
		out:Turn(24, 0, 32)
		out:Add(
			Shape.tube(
				{ { 0.3, -0.25, 0.1 }, { 0.62, -0.36, 0.2 }, { 0.8, -0.2, 0.1 }, { 0.98, -0.3, 0.2 } },
				0.12,
				{ sides = 4, smooth = 1, soft = 180, colour = 0xFFF1F6 }
			)
		)
		return { make.Craft.piece(out, "Fabric") }
	end,

	-- A cube of jelly with a bubble in it.
	["jelly/stuff_bit"] = function(make)
		local Shape = make.Shape
		local out = Shape.box(0.82, { round = 0.2, steps = 2, colour = 0xFF62AE }):Turn(14, 0, 9)
		local light = Shape.ball(Vector3.new(0.2, 0.13, 0.08), 1):Paint(0xFFFFFF)
		out:Add(light:Turn(0, 0, 30), -0.2, 0.27, 0.42)
		out:Add(Shape.ball(0.11, 1):Paint(0xFFFFFF), 0.2, -0.14, 0.43)
		return { make.Craft.piece(out, "SmoothPlastic", { shine = 0.4 }) }
	end,
}
