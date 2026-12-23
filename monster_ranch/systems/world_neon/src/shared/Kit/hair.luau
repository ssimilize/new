--[[
	The hair of the singer (idol.luau). Held like the head: origin at the neck. Ten curved locks from one whorl over a dark
	cap, a ring of light across them, their tips violet. The two tails are a thing of their own (origin at the bow), because
	they swing to the beat; a tail looks the same from both sides: turned round it is the other one.
]]
local Lux = require(script.Parent.Parent.Lux)
local Skin = require(script.Parent.Parent.Skin)

local HAIR, LIGHT, DARK, TIP, GLOSS = 0xF43F9C, 0xFF7CC2, 0x86106A, 0x8449F5, 0xFFE4F4
local CENTRE = { 0, 21, 0 }

local function soft(x: number): number
	x = math.clamp(x, 0, 1)
	return x * x * (3 - 2 * x)
end

return {
	["neon/idol_hair"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local skull = Skin.field(Lux.HEAD, 2.6)
			-- A spot over the skull: `down` degrees from the crown, `round` degrees from the front to her left.
			local function on(down: number, round: number, lift: number): { number }
				local a, b = math.rad(down), math.rad(round)
				local x, y, z = math.sin(a) * math.sin(b), math.cos(a), math.sin(a) * math.cos(b)
				local far = 40
				for _ = 1, 40 do
					far -= skull(CENTRE[1] + x * far, CENTRE[2] + y * far, CENTRE[3] + z * far) * 0.9
				end
				far += lift
				return { CENTRE[1] + x * far, CENTRE[2] + y * far, CENTRE[3] + z * far }
			end
			local function colour(t: number, s: number, x: number, y: number, z: number): any
				local edge = math.abs(s)
				local out = mix(mix(HAIR, LIGHT, (1 - edge) * 0.45), DARK, edge ^ 2.4 * 0.75)
				out = mix(out, TIP, soft((t - 0.6) / 0.4) * 0.75)
				-- The ring of light: at one height all around, a little lower in the middle of every lock.
				local dx, dy, dz = x - CENTRE[1], y - CENTRE[2], z - CENTRE[3]
				local down = math.deg(math.acos(dy / math.sqrt(dx * dx + dy * dy + dz * dz)))
				local ring = 1 - math.abs(down - 47 - (1 - edge) * 5) / 8
				return mix(out, GLOSS, soft(ring * 1.6) * (1 - edge * 0.55))
			end
			local hair = Skin.make(
				Shape,
				Skin.field({ { 0, 23.5, -3, 20.6 }, { -8, 14, -8, 13 }, { 8, 14, -8, 13 } }, 2.4),
				{ detail = 4, centre = { 0, 22, -4 }, reach = 44, colour = HAIR }
			)
			hair:Paint(function(_, y)
				return mix(DARK, HAIR, soft((y - 8) / 34) * 0.55)
			end)
			-- { round at the crown, round at the tip, how far down, half its width, lift at the tip }
			for _, row in
				{
					{ -100, -112, 128, 7, 2.6 },
					{ 100, 112, 128, 7, 2.6 },
					{ -74, -78, 132, 5, 3.4 },
					{ 74, 78, 132, 5, 3.4 },
					{ -58, -62, 92, 6.2, 2.4 },
					{ 58, 64, 90, 6.2, 2.4 },
					{ -30, -42, 80, 6.6, 2.4 },
					{ 34, 40, 79, 6.4, 2.4 },
					{ 16, -3, 70, 6.6, 2.4 },
					{ -4, -19, 74, 6.6, 3.4 },
				} :: { any }
			do
				local from, till, down, wide, lift = row[1], row[2], row[3], row[4], row[5]
				local bow = if math.abs(till) < 25 then 0 else math.sign(till) * 7 -- it swings out and comes back at its tip
				hair:Add(Lux.blade(Shape, {
					on(5, from, 4.4),
					on(down * 0.32, from + bow * 0.4, 4.6),
					on(down * 0.66, (from + till) / 2 + bow, 4),
					on(down, till - bow * 0.6, lift),
				}, wide, { rings = 10, centre = CENTRE, colour = colour }))
			end
			-- One that never lies flat.
			hair:Add(Lux.blade(
				Shape,
				{
					{ -1, 43, 2 },
					{ -3, 52, 4 },
					{ 4, 58, 6 },
					{ 10, 54, 8 },
				},
				2.6,
				{
					rings = 7,
					out = { 0, 0, 1 },
					both = true,
					colour = function(t, s)
						return mix(
							mix(HAIR, LIGHT, (1 - math.abs(s)) * 0.6),
							TIP,
							soft((t - 0.6) / 0.4) * 0.75
						)
					end,
				}
			))
			return { make.Craft.piece(hair:Calm(0.8), "SmoothPlastic") }
		end,
	},

	["neon/idol_tail"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local mix = Shape.Colour.mix
			local function colour(t: number, s: number): any
				local edge = math.abs(s)
				local out = mix(mix(HAIR, LIGHT, (1 - edge) * 0.45), DARK, edge ^ 2.4 * 0.7)
				out = mix(out, TIP, soft((t - 0.5) / 0.4) * 0.85)
				out = mix(out, Lux.CYAN, soft((t - 0.86) / 0.14) * 0.5)
				return mix(
					out,
					GLOSS,
					soft((1 - math.abs(t - 0.3 - (1 - edge) * 0.04) / 0.075) * 1.6) * (1 - edge * 0.5)
				)
			end
			local tail = Shape.new()
			for _, row in
				{
					{
						{
							{ 0, 1, -1 },
							{ 13, 6, -2 },
							{ 25, -4, -3 },
							{ 27, -24, -2 },
							{ 35, -42, 0 },
							{ 46, -45, 1 },
						},
						7,
					},
					{
						{
							{ 0, -1, 1 },
							{ 9, 0, 2 },
							{ 15, -12, 3 },
							{ 13, -32, 3 },
							{ 17, -50, 2 },
							{ 11, -60, 1 },
						},
						6.4,
					},
					{
						{
							{ 0, 0, 0 },
							{ 13, 4, 1 },
							{ 21, -8, 1 },
							{ 20, -30, 1 },
							{ 27, -52, 1 },
							{ 36, -62, 1 },
						},
						8.4,
					},
				} :: { any }
			do
				tail:Add(Lux.blade(Shape, row[1], row[2], {
					rings = 14,
					out = { 0, 0, 1 },
					both = true,
					bulge = 0.6,
					root = 0.45,
					colour = colour,
				}))
			end
			-- The bow, a knot of light in its middle.
			for up = -1, 1, 2 do
				tail:Add(Lux.blade(
					Shape,
					{
						{ 0, 0, 0 },
						{ -1.6, up * 6, 0 },
						{ 1, up * 12.4, 0 },
						{ 4.6, up * 13, 0 },
					},
					5,
					{
						rings = 6,
						out = { 0, 0, 1 },
						both = true,
						bulge = 0.85,
						root = 0.35,
						colour = function(t, s)
							return mix(Lux.GOLD, 0xE8841E, math.max(math.abs(s) ^ 3 * 0.7, (1 - t * 3) * 0.6))
						end,
					}
				))
			end
			tail:Calm(0.8)
			return Lux.with(make, tail, Shape.ball(6.6, 3):Paint(0x9DF6FF))
		end,
	},
}
