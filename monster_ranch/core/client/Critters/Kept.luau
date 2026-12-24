--!native
--!optimize 2
--[[
	Kept: the picture of a body, kept small in Luau so that a look can be laid over it at any time (Skins). The picture the engine
	has cannot be read back, and unpacking or sewing a body again takes a second.

		Kept.new(pixels, side, bare, most, rest) -> kept      bare = { { x, y, side } }: the squares no look touches (face, cloud)
		Kept.paint(kept, ramp, rest) -> pixels, side    ramp: what each brightness becomes; pixels as Shapes.paint wants them
		Kept.Most = { far, near }                       pixels: a picture is kept no wider than that (Critters, by quality)

		Kept.ramp(look, middle?) -> ramp                what each brightness becomes; middle = kept.middle: how bright most of this body
		                                                is. That is what gets the colour of the coat: a white one turns golden, too
		Kept.toned(ramp, colour) -> colour              the same for one colour

	How bright a pixel is stands there for each one, its hue once for four: a third of the room, and how bright it is is all a
	look asks for. 256 wide = 96 KB, 512 wide = 384 KB.
]]

local Kept = {}

Kept.Most = { far = 256, near = 512 }

export type Look = {
	stops: { { any } }, -- { brightness, colour }, from dark to light
	strength: number, -- 1 = nothing of the old colours is left
	eyes: number?, -- below this brightness a pixel stays what it is
	middle: number?, -- the brightness with the colour the coat is known by
}
export type Kept = { side: number, light: buffer, hue: buffer, bare: { any }, middle: number }

local DARK, LINE = 0.17, 0.16 -- darker than that is a black body; darker than that is an outline on any other
local floor = math.floor
local EVERY = 8 -- rows between two looks at the clock

-- The brightness half of the body is darker than, without its face and, if she is not black herself, without her outlines.
local function middleOf(light: buffer, side: number, bare: { any }): number
	local count = table.create(256, 0)
	for y = 0, side - 1, 3 do
		for x = 0, side - 1, 3 do
			local l = buffer.readu8(light, y * side + x)
			count[l + 1] += 1
		end
	end
	for _, one in bare do
		for y = math.ceil(one.y / 3) * 3, one.y + one.side - 1, 3 do
			for x = math.ceil(one.x / 3) * 3, one.x + one.side - 1, 3 do
				count[buffer.readu8(light, y * side + x) + 1] -= 1
			end
		end
	end
	local function half(from: number): number
		local all, sum = 0, 0
		for i = from, 256 do
			all += count[i]
		end
		for i = from, 256 do
			sum += count[i]
			if sum * 2 >= all then
				return (i - 1) / 255
			end
		end
		return 0.5
	end
	local all = half(1)
	return if all < DARK then all else half(floor(LINE * 255))
end

function Kept.new(pixels: buffer, side: number, bare: { any }, most: number, rest: () -> ()): Kept
	local step = 1
	while side // step > most do
		step *= 2
	end
	local small, half = side // step, step // 2
	local light, hue = buffer.create(small * small), buffer.create(small * small // 2)
	local read8, write8 = buffer.readu8, buffer.writeu8
	local row = side * 4
	for y = 0, small - 1, 2 do
		for x = 0, small - 1, 2 do
			local red, blue = 0, 0
			for corner = 0, 3 do
				local px, py = x + corner % 2, y + corner // 2
				local at = (py * step * side + px * step) * 4
				local r, g, b = read8(pixels, at), read8(pixels, at + 1), read8(pixels, at + 2)
				if half > 0 then -- the middle of four, or fine hair would turn into dots
					local a2, a3 = at + half * 4, at + half * row
					local a4 = a3 + half * 4
					r = (r + read8(pixels, a2) + read8(pixels, a3) + read8(pixels, a4)) // 4
					g = (g + read8(pixels, a2 + 1) + read8(pixels, a3 + 1) + read8(pixels, a4 + 1)) // 4
					b = (b + read8(pixels, a2 + 2) + read8(pixels, a3 + 2) + read8(pixels, a4 + 2)) // 4
				end
				local l = (r * 77 + g * 141 + b * 38) // 256
				write8(light, py * small + px, l)
				red += r - l
				blue += b - l
			end
			local at = (y // 2) * small + x
			write8(hue, at, (red + 4) // 8 + 128)
			write8(hue, at + 1, (blue + 4) // 8 + 128)
		end
		if y % EVERY == 0 then
			rest()
		end
	end
	local squares = {}
	for i, one in bare do
		squares[i] = { x = one.x // step, y = one.y // step, side = one.side // step }
	end
	return { side = small, light = light, hue = hue, bare = squares, middle = middleOf(light, small, squares) }
end

local function lay(kept: Kept, out: buffer, ramp: { number }?, square: any, rest: () -> ())
	local side, light, hue = kept.side, kept.light, kept.hue
	local read8, write32 = buffer.readu8, buffer.writeu32
	for y = square.y, square.y + square.side - 1 do
		local hues = (y // 2) * side
		for x = square.x, square.x + square.side - 1 do
			local l = read8(light, y * side + x)
			local at = hues + x // 2 * 2
			local cr, cb = (read8(hue, at) - 128) * 2, (read8(hue, at + 1) - 128) * 2
			local r, g, b = l + cr, l - (cr * 77 + cb * 38) / 141, l + cb
			if ramp then
				local i = l * 4
				local stay = ramp[i + 1]
				r, g, b = r * stay + ramp[i + 2], g * stay + ramp[i + 3], b * stay + ramp[i + 4]
			end
			r = if r < 0 then 0 elseif r > 255 then 255 else r // 1
			g = if g < 0 then 0 elseif g > 255 then 255 else g // 1
			b = if b < 0 then 0 elseif b > 255 then 255 else b // 1
			write32(out, (y * side + x) * 4, r + g * 256 + b * 65536 + 0xFF000000)
		end
		if y % EVERY == 0 then
			rest()
		end
	end
end

function Kept.paint(kept: Kept, ramp: { number }?, rest: () -> ()): (buffer, number)
	local side = kept.side
	local out = buffer.create(side * side * 4)
	lay(kept, out, ramp, { x = 0, y = 0, side = side }, rest)
	for _, square in kept.bare do
		lay(kept, out, nil, square, rest)
	end
	return out, side
end

-- What each brightness 0..255 becomes: how much of the old colour stays, and what is added to red, green and blue.
function Kept.ramp(look: Look, middle: number?): { number }
	local out = table.create(1024)
	local stops, strength, eyes = look.stops, look.strength, look.eyes or 0.13
	local shift = if middle then ((look.middle or 0.58) - middle) * 0.85 else 0
	if middle and middle < DARK then
		eyes = 0.03
	end
	for i = 0, 255 do
		local raw = i / 255
		local t = math.clamp(raw + shift, 0, 1)
		local colour = stops[#stops][2]
		for s = 2, #stops do
			if t <= stops[s][1] then
				local a, b = stops[s - 1], stops[s]
				colour = a[2]:Lerp(b[2], math.clamp((t - a[1]) / math.max(1e-6, b[1] - a[1]), 0, 1))
				break
			end
		end
		-- Softly from "leave it" to "all new", or the eyes would get a hard ring.
		local share = strength * math.clamp((raw - eyes) / 0.08, 0, 1)
		table.insert(out, 1 - share)
		table.insert(out, colour.R * 255 * share)
		table.insert(out, colour.G * 255 * share)
		table.insert(out, colour.B * 255 * share)
	end
	return out
end

function Kept.toned(ramp: { number }, colour: Color3): Color3
	local i = math.clamp((colour.R * 77 + colour.G * 141 + colour.B * 38) * 255 // 256, 0, 255) * 4
	local stay = ramp[i + 1]
	return Color3.new(
		math.clamp(colour.R * stay + ramp[i + 2] / 255, 0, 1),
		math.clamp(colour.G * stay + ramp[i + 3] / 255, 0, 1),
		math.clamp(colour.B * stay + ramp[i + 4] / 255, 0, 1)
	)
end

function Kept.bytes(kept: Kept): number
	return buffer.len(kept.light) + buffer.len(kept.hue)
end

return Kept
