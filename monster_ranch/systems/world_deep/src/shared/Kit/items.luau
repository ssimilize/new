-- What a flight through the Midnight Sea meets: star, ring, glow ring of the dive, nest, weather. All face +z. The hazard is the puffer (folk).
local Glow = require(script.Parent.Parent.Glow)

local TAU = 2 * math.pi

local function circle(radius: number, count: number): { any }
	local points = {}
	for i = 0, count - 1 do
		local a = i / count * TAU
		points[i + 1] = { math.cos(a) * radius, math.sin(a) * radius, 0 }
	end
	return points
end

return {
	-- 3.7 studs across: a starfish, and it shines.
	["deep/star"] = function(make)
		local Shape = make.Shape
		local out = Shape.slab(
			Shape.Outline.star(5, 1.85, 0.95, 0.7),
			0.8,
			{ puff = 0.55, rings = 2, colour = 0xFFB04E }
		)
		out:Paint(function(x, y)
			local far = math.sqrt(x * x + y * y)
			return Shape.Colour.mix(0xFFE98A, 0xFF8A4E, math.clamp(far * 0.5 - 0.05, 0, 1))
		end)
		out:Calm(0.85)
		local more = Shape.new()
		Glow.face(Shape, out, more, {
			size = 0.52,
			apart = 0.4,
			y = 0.1,
			mouth = "smile",
			wide = 0.42,
			low = 0.5,
			iris = 0x2A8CD8,
			points = 12,
			cheek = 0xFF7A5E,
		})
		-- Suckers on its arms.
		for i = 0, 4 do
			local a = i / 5 * TAU + math.pi / 2
			for k = 0, 1 do
				local r = 1.05 + k * 0.36
				Glow.on(
					out,
					Glow.disc(Shape, 0.2, 0.2, 0xFFF6D0, 6),
					math.cos(a) * r,
					math.sin(a) * r,
					more,
					0.05
				)
			end
		end
		return Glow.with(make, out, more)
	end,

	-- The ring one flies through: a rope of pearls, five of them shells. 11 studs across.
	["deep/ring"] = function(make)
		local Shape = make.Shape
		local out =
			Shape.tube(circle(4.65, 30), 0.5, { sides = 6, smooth = 1, closed = true, colour = 0x2AA6BC })
		for i = 0, 19 do
			local a = i / 20 * TAU
			if i % 4 ~= 0 then
				out:Add(
					Shape.ball(1.15, 2):Paint(if i % 2 == 0 then 0xFFF4F8 else 0xFFC4DC),
					math.cos(a) * 4.65,
					math.sin(a) * 4.65,
					0
				)
			end
		end
		for i = 0, 4 do
			local a = i / 5 * TAU
			local shell = Shape.slab(
				Shape.Outline.smooth({
					{ 0, -0.8 },
					{ 1, 0.1 },
					{ 0.9, 0.8 },
					{ 0.3, 1.1 },
					{ -0.3, 1.1 },
					{ -0.9, 0.8 },
					{ -1, 0.1 },
				}, 2),
				1.3,
				{ puff = 0.5, rings = 1, colour = Glow.LAMP }
			)
			shell:Paint(function(x, y)
				return if math.floor(math.atan2(x, y + 1) * 6) % 2 == 0 then Glow.LAMP else 0xFFF0B4
			end)
			out:Add(shell:Turn(0, 0, math.deg(a) - 90), math.cos(a) * 4.75, math.sin(a) * 4.75, 0)
		end
		return Glow.with(make, Glow.lit(out, { deep = 0.45 }))
	end,

	-- The glow ring of the dive: small lamps on a rope. 9 studs across.
	["deep/glow"] = function(make)
		local Shape = make.Shape
		local wire =
			Shape.tube(circle(4, 28), 0.2, { sides = 6, closed = true, smooth = 1, colour = 0x2AA6BC })
		local light = Shape.new()
		for i = 0, 11 do
			local a = i / 12 * TAU
			light:Add(
				Shape.ball(if i % 2 == 0 then 1.05 else 0.7, 2)
					:Paint(if i % 4 == 0 then Glow.LAMP elseif i % 2 == 0 then Glow.PINK else Glow.AQUA),
				math.cos(a) * 4,
				math.sin(a) * 4,
				0
			)
		end
		return Glow.pieces(make, wire:Calm(0.9), light)
	end,

	-- A nest: an anemone, soft arms all around, a hollow in the middle. 7 studs across, its hollow at 1.2.
	["deep/nest"] = function(make)
		local Shape = make.Shape
		local out = Shape.lathe(
			{ { 0, -2.6 }, { 1.8, -2.4 }, { 1.7, -0.6 }, { 2.7, 1, true }, { 2.1, 1.2 }, { 0, 0.9 } },
			{ sides = 16, smooth = 2, colour = 0xB45CD0 }
		)
		for i = 0, 15 do
			local a = i / 16 * TAU
			local x, z = math.cos(a), math.sin(a)
			local far = 3.5 + i % 2 * 0.5
			local arm = Shape.tube({
				{ x * 2.3, 0.6, z * 2.3 },
				{ x * far, 1.6, z * far },
				{ x * (far - 0.2), 2.9 + i % 2 * 0.4, z * (far - 0.2) },
			}, 0.42, { sides = 5, smooth = 2, colour = 0xFF8AD2 })
			arm:Paint(function(_, y)
				return Shape.Colour.mix(0xE86AC0, Glow.AQUA, math.clamp(y * 0.55 - 0.7, 0, 1))
			end)
			out:Add(arm)
		end
		return Glow.with(make, Glow.lit(out, { deep = 0.45 }))
	end,

	-- Weather: bubbles.
	["deep/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 7 do
			local a = i / 8 * TAU
			local bubble = Shape.ball(0.6 + i % 3 * 0.45, 2):Soft(180)
			bubble:Paint(function(_, _, _, nx, ny)
				return Shape.Colour.mix(0x7FD8EC, 0xF2FFFF, math.clamp(0.5 - nx * 0.4 + ny * 0.5, 0, 1))
			end)
			out:Add(
				bubble,
				math.cos(a) * (3 + i % 3 * 0.5),
				math.sin(a) * (3 + i % 3 * 0.5),
				math.sin(a * 2) * 1.4
			)
		end
		return Glow.with(make, out)
	end,
}
