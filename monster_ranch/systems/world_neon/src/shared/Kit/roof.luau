--[[
	The roof of the stage, between this night and whatever world lies over it: twelve petals like those of a stadium, dark, with
	painted stars and a line of light around each (Roof.luau stands them up and opens one). Under it hang big signs, with words
	that need no translation, and the mark of the show. Letters are strokes of light, 10 high.
]]
local Lux = require(script.Parent.Parent.Lux)

local INNER, OUTER, PIVOT, HANG = 14, 300, 200, 12 -- studs; HANG: how much lower the outer edge is than the middle
local HALF = math.rad(14.6)

local function drop(r: number): number
	return -HANG * (r / OUTER) ^ 2
end
local FROM = drop(PIVOT)

-- { wide, strokes }; a stroke is a list of points, 0 to 10 high.
local LETTERS: { [string]: any } = {
	L = { 5.4, { { { 0, 10 }, { 0, 0 }, { 5.4, 0 } } } },
	A = { 7, { { { 0, 0 }, { 3.5, 10 }, { 7, 0 } }, { { 1.5, 3.6 }, { 5.5, 3.6 } } } },
	W = { 9, { { { 0, 10 }, { 2.4, 0 }, { 4.5, 7 }, { 6.6, 0 }, { 9, 10 } } } },
	O = {
		7.4,
		{
			{
				{ 3.7, 10 },
				{ 1.1, 8.8 },
				{ 0, 5 },
				{ 1.1, 1.2 },
				{ 3.7, 0 },
				{ 6.3, 1.2 },
				{ 7.4, 5 },
				{ 6.3, 8.8 },
				{ 3.7, 10 },
			},
		},
	},
	["!"] = { 1, { { { 0.5, 10 }, { 0.5, 3.4 } }, { { 0.5, 0.6 }, { 0.5, 0 } } } },
	[" "] = { 2.4, {} },
}

local function word(Shape: any, text: string, colour: number, thick: number): (any, number)
	local out, x = Shape.new(), 0
	for index = 1, #text do
		local letter = LETTERS[string.sub(text, index, index)]
		for _, stroke in letter[2] do
			local points = {}
			for i, p in stroke do
				points[i] = { x + p[1], p[2] - 5, 0 }
			end
			out:Add(
				Lux.neon(
					Shape,
					points,
					thick,
					{ colour = colour, sides = 5, smooth = 1, core = 0.75, cap = "flat" }
				)
			)
		end
		x += letter[1] + 2.4
	end
	x -= 2.4
	return out:Move(-x / 2, 0, 0), x
end

-- A board with round ends and two chains; what shines on it comes from `draw`, and it lights the board around itself.
local function sign(wide: number, high: number, frame: number, glow: number, draw: (any) -> any): any
	return {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local outline = Shape.Outline.rect(wide, high, high * 0.34, 5)
			local board = Shape.slab(outline, 2.4, { round = 0.8, steps = 1, colour = 0x24145F })
			board:Paint(function(x, y, _, _, _, nz)
				if nz < 0.5 then
					return 0x3A2AA8
				end
				local far = math.max(math.abs(x) / wide, math.abs(y) / high) * 2
				return Shape.Colour.mix(glow, 0x24145F, math.clamp(0.42 + far * 0.6, 0, 1))
			end)
			for side = -1, 1, 2 do
				board:Add(Shape.tube({
					{ side * wide * 0.32, high / 2 - 1, -0.6 },
					{ side * wide * 0.32, high / 2 + 26, -0.6 },
				}, 0.5, { sides = 5, colour = 0x4B36B8 }))
			end
			board:Calm(0.7)
			local rim = {}
			for i, p in Shape.Outline.rect(wide - 1.6, high - 1.6, high * 0.32, 5) do
				rim[i] = { p[1], p[2], 1.4 }
			end
			local light = Lux.neon(Shape, rim, 0.75, { colour = frame, closed = true, sides = 4 })
			light:Add(draw(Shape), 0, 0, 2.2)
			return Lux.with(make, board, light)
		end,
	}
end

return {
	["neon/roof"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local body = Shape.new()
			local RADII, SPLIT = { INNER, 60, 110, 160, 205, 250, 282, OUTER }, 5
			local under, over = {}, {}
			for i, r in RADII do
				under[i], over[i] = {}, {}
				for k = 0, SPLIT do
					local a = (k / SPLIT * 2 - 1) * HALF
					local x, z, y = math.sin(a) * r, math.cos(a) * r - PIVOT, drop(r) - FROM
					under[i][k] = body:Vertex(x, y, z)
					over[i][k] = body:Vertex(x, y + 3, z)
				end
			end
			local dark = Shape.Colour.of(0x1A1060)
			for i = 1, #RADII - 1 do
				for k = 0, SPLIT - 1 do
					body:Quad(
						under[i][k],
						under[i + 1][k],
						under[i + 1][k + 1],
						under[i][k + 1],
						dark,
						0.3,
						0
					)
					body:Quad(over[i][k + 1], over[i + 1][k + 1], over[i + 1][k], over[i][k], dark, 0.3, 0)
				end
				body:Quad(under[i][0], over[i][0], over[i + 1][0], under[i + 1][0], dark, 0.3, 0)
				body:Quad(
					under[i + 1][SPLIT],
					over[i + 1][SPLIT],
					over[i][SPLIT],
					under[i][SPLIT],
					dark,
					0.3,
					0
				)
			end
			for k = 0, SPLIT - 1 do
				local n = #RADII
				body:Quad(under[n][k], over[n][k], over[n][k + 1], under[n][k + 1], dark, 0.3, 0)
				body:Quad(under[1][k + 1], over[1][k + 1], over[1][k], under[1][k], dark, 0.3, 0)
			end
			body:Outward()
			-- Night over the middle, the glow of the city along its edges.
			body:Paint(function(x, _, z, _, ny)
				local r = math.sqrt(x * x + (z + PIVOT) ^ 2)
				local edge = math.abs(math.atan2(x, z + PIVOT)) / HALF
				local out = mix(0x0C0638, 0x35107A, math.clamp((r - 120) / 180, 0, 1) ^ 1.6)
				return if ny > 0.4 then mix(out, 0x5B3FE0, 0.35) else mix(out, 0x1F3FA8, edge ^ 5 * 0.35)
			end)
			body:Calm(0.8)
			body:Plain("box")
			local light = Shape.new()
			-- Stars with four points, laid under it.
			for index = 1, 15 do
				local share = (index * 0.618) % 1
				local r = 60 + 225 * math.sqrt(share)
				local a = ((index * 0.7549) % 1 * 2 - 1) * HALF * 0.84
				local big = 1.6 + (index * 5 % 7) * 0.45
				local points = {}
				for k = 0, 7 do
					local far = if k % 2 == 0 then big * (if k % 4 == 0 then 1.5 else 1) else big * 0.26
					points[k + 1] = { math.cos(k * math.pi / 4) * far, math.sin(k * math.pi / 4) * far }
				end
				light:Add(
					Lux.flat(
						Shape,
						points,
						if index % 4 == 0 then 0xFFD9F0 elseif index % 3 == 0 then 0x9DF6FF else 0xFFFFFF
					):Turn(90, 0, 0),
					math.sin(a) * r,
					drop(r) - FROM - 1,
					math.cos(a) * r - PIVOT
				)
			end
			-- Its rim of light, and a row of lamps down its middle.
			local rim = {}
			for _, r in { 60, 130, 200, 256, 294 } do
				table.insert(
					rim,
					{ -math.sin(HALF * 0.95) * r, drop(r) - FROM - 1.2, math.cos(HALF * 0.95) * r - PIVOT }
				)
			end
			table.insert(rim, { 0, drop(296) - FROM - 1.2, 296 - PIVOT })
			for _, r in { 294, 256, 200, 130, 60 } do
				table.insert(
					rim,
					{ math.sin(HALF * 0.95) * r, drop(r) - FROM - 1.2, math.cos(HALF * 0.95) * r - PIVOT }
				)
			end
			light:Add(Lux.neon(Shape, rim, 0.9, {
				colour = Lux.PURPLE,
				sides = 4,
				smooth = 1,
				core = 0.35,
				out = function()
					return 0, -1, 0
				end,
			}))
			for _, r in { 90, 130, 170, 210, 250, 286 } do
				light:Add(Shape.ball(5, 1):Paint(0xFFE4A8), 0, drop(r) - FROM - 1.6, r - PIVOT)
			end
			-- The night too is a piece of light: a dark body of plastic mirrors the sky and turns grey.
			body:Add(light)
			return { make.Craft.piece(body, "Neon", { light = true }) }
		end,
	},

	["neon/sign_la"] = sign(76, 26, Lux.CYAN, 0xD8248E, function(Shape)
		return (word(Shape, "LA LA LA", Lux.PINK, 0.95):Scale(1.24, 1.24, 1))
	end),
	["neon/sign_wow"] = sign(62, 30, Lux.PINK, 0xD98A1E, function(Shape)
		return (word(Shape, "WOW!", Lux.GOLD, 1):Scale(1.5, 1.5, 1))
	end),
	["neon/sign_mark"] = sign(40, 40, Lux.GOLD, 0x2A7FE8, function(Shape)
		return Lux.mark(Shape, 2.7, 0xFFFFFF, 0x6FEFFF)
	end),
}
