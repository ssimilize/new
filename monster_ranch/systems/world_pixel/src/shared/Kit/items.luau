-- What a flight through Pixel Land meets: star, ring, glow ring of the dive, a cactus in its pot, nest, weather. All face +z.
local Dot = require(script.Parent.Parent.Dot)

local STAR = {
	"......k......",
	".....kyk.....",
	".....kyk.....",
	"....khyyk....",
	"kkkkkhyykkkkk",
	"khhhhyyyyyyyk",
	".khyykyykyYk.",
	"..kyykyykYk..",
	"..kyyyyyyYk..",
	".khyyyyyyyYk.",
	".kyyyYkYyyYk.",
	"kyyYkk.kkYyYk",
	"kkkk.....kkkk",
}

local CACTUS = {
	"....kpk.....",
	"...kpypk....",
	"....kgk.....",
	"...kglgk....",
	"kk.kglggk...",
	"klkkglggkkk.",
	"kgkkglggklgk",
	"kggkkggkkggk",
	"kgggkkkkggGk",
	".kgggggggGk.",
	"..kkglgGkk..",
	"...kglgGk...",
	"..kkkkkkkk..",
	"..kooooooYk.",
	"...koooYYk..",
	"...koooYYk..",
	"....kkkkk...",
}

local NEST = {
	"yYb........bYy",
	"bYyyYbyyYbyyYb",
	"ybbYyybYybbYyy",
	".bYyybbYyyYbb.",
	"..BbYbBbbYbB..",
}

return {
	-- 3.7 studs across.
	["pixel/star"] = function(make)
		local Shape = make.Shape
		return Dot.with(make, Dot.lit(Dot.sprite(Shape, STAR, { size = 0.29, deep = 3 }):Move(0, -1.89, 0)))
	end,

	-- The ring one flies through, of gold with a shine that runs round it. 11 studs across.
	["pixel/ring"] = function(make)
		return Dot.with(
			make,
			Dot.lit(Dot.ring(make.Shape, 19, 4, 0.6, 4, function(angle, far, x, y)
				if far < 1 or far >= 3 then
					return "k"
				end
				return if (x + y * 2) % 9 < 2 then "h" elseif angle < -0.4 or far < 1.6 then "Y" else "y"
			end))
		)
	end,

	-- The glow ring of the dive: dots of light with air between them. 9 studs across.
	["pixel/glow"] = function(make)
		local Shape = make.Shape
		local frame, light = Shape.new(), Shape.new()
		for i = 0, 15 do
			local a = i / 16 * 2 * math.pi
			local x, y = math.round(math.cos(a) * 6) * 0.7, math.round(math.sin(a) * 6) * 0.7
			local hue = ({ 0x7CF6FF, 0xFFF08A, 0xFF9CCB, 0xB6FF8A })[i % 4 + 1]
			light:Add(Dot.block(Shape, 1.3, 1.3, 1.1, hue), x, y, 0)
			frame:Add(Dot.block(Shape, 1.75, 1.75, 0.6, 0x1A1433), x, y, 0)
		end
		return {
			make.Craft.piece(frame, "Plaster", { tile = false }),
			make.Craft.piece(light, "Neon", { light = true }),
		}
	end,

	-- In the way: a cactus who only wants to be held. Radius 3.
	["pixel/cactus"] = function(make)
		local Shape = make.Shape
		local out = Dot.sprite(Shape, CACTUS, { size = 0.38, deep = 6 }):Move(0, -3.2, 0)
		local face = Dot.sprite(
			Shape,
			{ "k..k", "k..k", "....", ".kk." },
			{ size = 0.38, deep = 1, back = false }
		)
		out:Add(face, -0.2, 0.05, 1.25)
		return Dot.with(make, Dot.lit(out))
	end,

	-- A nest of straw, dot by dot. 7 studs across, its hollow at 1.2.
	["pixel/nest"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for side = 0, 3 do
			out:Add(Dot.sprite(Shape, NEST, { size = 0.5, deep = 2 }):Move(0, 0, 2.6):Turn(0, side * 90, 0))
		end
		out:Add(Dot.block(Shape, 5.4, 0.8, 5.4, Dot.PAL.Y), 0, 0.8, 0)
		return Dot.with(make, Dot.lit(out))
	end,

	-- Weather: dots that nobody needs any more.
	["pixel/cell"] = function(make)
		local Shape = make.Shape
		local out = Shape.new()
		for i = 0, 8 do
			local a = i / 9 * 2 * math.pi
			local size = 0.7 + i % 3 * 0.35
			out:Add(
				Dot.block(
					Shape,
					size,
					size,
					size,
					({ 0xFFFFFF, 0xFFCC1A, 0x4FD8F2, 0xFF8FB4, 0xA6EE5A })[i % 5 + 1]
				),
				math.cos(a) * (3 + i % 3 * 0.5),
				math.sin(a) * (3 + i % 3 * 0.5),
				math.sin(a * 2) * 1.4
			)
		end
		return Dot.with(make, Dot.lit(out))
	end,
}
