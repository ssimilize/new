--!native
--!optimize 2
--[[
	Kept: the picture of a body, kept small in Luau so that a look can be laid over it at any time (Skins). The picture the engine
	has cannot be read back, and unpacking or sewing a body again takes a second.

		Kept.new(pixels, side, bare, most, rest) -> kept      bare = { { x, y, side } }: the squares no look touches (face, cloud)
		                                                a square may have a `skin`, then a look touches what lies in that
		Kept.skin(face, body, isDrawn, rest) -> skin?   some bodies have half their head in the part "face", ears and all: where in its
		                                                picture that skin lies, without eyes, brows and mouths. nil: too little to matter
		Kept.paint(kept, ramp, rest) -> pixels, side    ramp: what each brightness becomes; pixels as Shapes.paint wants them
		Kept.Most = { far, near }                       pixels: a picture is kept no wider than that (Critters, by quality)

		Kept.ramp(look, middle?) -> ramp                what each brightness becomes; middle = kept.middle: how bright most of this body
		                                                is. That is what gets the colour of the coat: a white one turns golden, too
		Kept.toned(ramp, colour) -> colour              the same for one colour
		    A look with `hue` asks for more than brightness: red and violet count as darker, yellow and green as lighter, and what
		    lies between the darkest and the lightest of this body is stretched (kept.spread). A pink bud on a lime belly is as
		    bright as it is, and would be one flat gold; so its pattern stays, in three tones.

	How bright a pixel is stands there for each one, its hue once for four: a third of the room, and how bright it is is all a
	look asks for. 256 wide = 96 KB, 512 wide = 384 KB, and both lie packed (zstd, nothing is lost): a quarter of that, 30 bodies
	6.7 MB before and 1.7 after. They are unpacked while a coat is painted and thrown away after it; most bodies never get one.
]]

local EncodingService = game:GetService("EncodingService") :: any

local Kept = {}

Kept.Most = { far = 256, near = 512 }

export type Look = {
	stops: { { any } }, -- { brightness, colour }, from dark to light
	strength: number, -- 1 = nothing of the old colours is left
	eyes: number?, -- below this brightness a pixel stays what it is
	middle: number?, -- the brightness with the colour the coat is known by
	hue: boolean?, -- the pattern stays readable: by hue, too, and stretched
}
export type Kept = {
	side: number,
	light: buffer, -- packed
	hue: buffer, -- packed
	bare: { any }, -- a `skin` is packed, too
	middle: number,
	spread: { number }, -- of `hue`: the tone half of the body is darker than, and how far its tones lie apart
}

local DARK, LINE = 0.17, 0.16 -- darker than that is a black body; darker than that is an outline on any other
local WARM, COLD = -0.34, -0.15 -- how much red and blue, over their brightness, count for a look with `hue`
local APART, STRETCH = 0.62, 1.9 -- so far apart the tones of a body shall lie, but nothing is stretched more than that
local HUE = 1025 -- where a ramp says that it wants the hue
local floor, clamp = math.floor, math.clamp
local EVERY = 8 -- rows between two looks at the clock
local CELLS, MATTERS = 256, 0.04 -- the skin of a face is known in so many cells a side; it matters from this share of the body on

local function inSkin(one: any, x: number, y: number): boolean
	local skin = one.skin
	if not skin then
		return false
	end
	local cx, cy = (x - one.x) * CELLS // one.side, (y - one.y) * CELLS // one.side
	return buffer.readu8(skin, cy * CELLS + cx) == 1
end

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
				if not inSkin(one, x, y) then
					count[buffer.readu8(light, y * side + x) + 1] -= 1
				end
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

-- The same for looks with `hue`: { middle, spread }, without face and outlines.
local function spreadOf(light: buffer, hue: buffer, side: number, bare: { any }): { number }
	local count, all = table.create(256, 0), 0
	for y = 0, side - 1, 4 do
		for x = 0, side - 1, 4 do
			local l = buffer.readu8(light, y * side + x)
			local free = l > LINE * 255
			for _, one in bare do
				free = free
					and (
						not (x >= one.x and x < one.x + one.side and y >= one.y and y < one.y + one.side)
						or inSkin(one, x, y)
					)
			end
			if free then
				local at = (y // 2) * side + x
				local cr, cb = (buffer.readu8(hue, at) - 128) * 2, (buffer.readu8(hue, at + 1) - 128) * 2
				local key = clamp(floor(l + cr * WARM + cb * COLD), 0, 255)
				count[key + 1] += 1
				all += 1
			end
		end
	end
	if all == 0 then
		return { 0.5, 0.5 }
	end
	local function share(of: number): number
		local sum = 0
		for i = 1, 256 do
			sum += count[i]
			if sum >= all * of then
				return (i - 1) / 255
			end
		end
		return 1
	end
	return { share(0.5), share(0.92) - share(0.08) }
end

local function area(part: any, rest: () -> (), counts: ((number) -> boolean)?): number
	local places, sum = part.places, 0
	for i, f in part.faces do
		if not counts or counts(i) then
			local a = places[f[1]]
			local u, v = places[f[2]] - a, places[f[3]] - a
			local x, y, z = u.Y * v.Z - u.Z * v.Y, u.Z * v.X - u.X * v.Z, u.X * v.Y - u.Y * v.X
			sum += math.sqrt(x * x + y * y + z * z)
		end
		if i % 400 == 0 then
			rest()
		end
	end
	return sum
end

function Kept.skin(face: any, body: any, isDrawn: (number) -> boolean, rest: () -> ()): buffer?
	local faces, uvs, bones = face.faces, face.uvs, face.bones
	if not uvs or not bones or not body or not body.places then
		return nil
	end
	local drawn = table.create(#faces)
	for i, f in faces do
		drawn[i] = isDrawn(bones[f[1]][1])
	end
	if area(face, rest, function(i)
		return not drawn[i]
	end) < MATTERS * area(body, rest) then
		return nil
	end
	rest()
	local out = buffer.create(CELLS * CELLS)
	for pass = 1, 2 do -- first the skin, then the drawings: where both touch a cell it is theirs
		for i, f in faces do
			if drawn[i] == (pass == 2) then
				local a, b, c = uvs[f[1]] * CELLS, uvs[f[2]] * CELLS, uvs[f[3]] * CELLS
				local turn = (b.X - a.X) * (c.Y - a.Y) - (b.Y - a.Y) * (c.X - a.X)
				if turn < 0 then
					b, c = c, b
				end
				local function edge(p: any, q: any): (number, number, number)
					local dx, dy = q.X - p.X, q.Y - p.Y
					local long = math.max(1e-6, math.sqrt(dx * dx + dy * dy))
					dx, dy = dx / long, dy / long
					return -dy, dx, dy * p.X - dx * p.Y + 0.71 -- half a cell beyond the edge
				end
				local ax, ay, a0 = edge(a, b)
				local bx, by, b0 = edge(b, c)
				local cx, cy, c0 = edge(c, a)
				local value = 2 - pass
				for y = math.max(0, floor(math.min(a.Y, b.Y, c.Y))), math.min(CELLS - 1, floor(math.max(a.Y, b.Y, c.Y))) do
					for x = math.max(0, floor(math.min(a.X, b.X, c.X))), math.min(CELLS - 1, floor(math.max(a.X, b.X, c.X))) do
						local px, py = x + 0.5, y + 0.5
						if
							ax * px + ay * py + a0 >= 0
							and bx * px + by * py + b0 >= 0
							and cx * px + cy * py + c0 >= 0
						then
							buffer.writeu8(out, y * CELLS + x, value)
						end
					end
				end
			end
			if i % 40 == 0 then
				rest()
			end
		end
	end
	return out
end

local function pack(plain: buffer): buffer
	return EncodingService:CompressBuffer(plain, (Enum :: any).CompressionAlgorithm.Zstd)
end
local function open(packed: buffer): buffer
	return EncodingService:DecompressBuffer(packed, (Enum :: any).CompressionAlgorithm.Zstd)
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
		squares[i] = { x = one.x // step, y = one.y // step, side = one.side // step, skin = one.skin }
	end
	local middle, spread = middleOf(light, small, squares), spreadOf(light, hue, small, squares)
	rest()
	for _, one in squares do
		one.skin = one.skin and pack(one.skin)
	end
	local first = pack(light)
	rest()
	return { side = small, light = first, hue = pack(hue), bare = squares, middle = middle, spread = spread }
end

local function lay(kept: any, out: buffer, ramp: { number }?, square: any, rest: () -> ())
	local side, light, hue = kept.side, kept.light, kept.hue
	local read8, write32 = buffer.readu8, buffer.writeu32
	local hued = ramp and ramp[HUE] ~= nil
	local masked = not ramp and square.skin ~= nil
	for y = square.y, square.y + square.side - 1 do
		local hues = (y // 2) * side
		for x = square.x, square.x + square.side - 1 do
			if masked and inSkin(square, x, y) then
				continue
			end
			local l = read8(light, y * side + x)
			local at = hues + x // 2 * 2
			local cr, cb = (read8(hue, at) - 128) * 2, (read8(hue, at + 1) - 128) * 2
			local r, g, b = l + cr, l - (cr * 77 + cb * 38) / 141, l + cb
			if ramp then
				local i = l * 4
				local stay = ramp[i + 1]
				if hued then
					i = clamp(floor(l + cr * WARM + cb * COLD), 0, 255) * 4
					local new = 1 - stay
					r, g, b =
						r * stay + ramp[i + 2] * new,
						g * stay + ramp[i + 3] * new,
						b * stay + ramp[i + 4] * new
				else
					r, g, b = r * stay + ramp[i + 2], g * stay + ramp[i + 3], b * stay + ramp[i + 4]
				end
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
	local plain: any = { side = side, light = open(kept.light), hue = open(kept.hue) }
	lay(plain, out, ramp, { x = 0, y = 0, side = side }, rest)
	for _, square in kept.bare do
		if square.skin then
			square = table.clone(square)
			square.skin = open(square.skin)
		end
		lay(plain, out, nil, square, rest)
	end
	return out, side
end

-- What each brightness 0..255 becomes: how much of the old colour stays, and what is added to red, green and blue. With `hue` the
-- first is asked by brightness and the colour by tone, so there the colour stands in full.
function Kept.ramp(look: Look, middle: number?, spread: { number }?): { number }
	local out = table.create(1024)
	local stops, strength, eyes = look.stops, look.strength, look.eyes or 0.13
	local shift = if middle then ((look.middle or 0.58) - middle) * 0.85 else 0
	local from, gain = 0, 1
	if look.hue and spread then
		from = spread[1]
		gain = clamp(APART / math.max(spread[2], 0.01), 0.8, STRETCH)
		shift = (look.middle or 0.58) - from
	end
	if middle and middle < DARK then
		eyes = 0.03
	end
	for i = 0, 255 do
		local raw = i / 255
		local t = clamp(from + (raw - from) * gain + shift, 0, 1)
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
		share = if look.hue then 1 else share
		table.insert(out, colour.R * 255 * share)
		table.insert(out, colour.G * 255 * share)
		table.insert(out, colour.B * 255 * share)
	end
	if look.hue then
		out[HUE] = 1
	end
	return out
end

function Kept.toned(ramp: { number }, colour: Color3): Color3
	local l = (colour.R * 77 + colour.G * 141 + colour.B * 38) / 256
	local i = clamp(floor(l * 255), 0, 255) * 4
	local stay, new = ramp[i + 1], 1 / 255
	if ramp[HUE] then
		i = clamp(floor((l + (colour.R - l) * WARM + (colour.B - l) * COLD) * 255), 0, 255) * 4
		new *= 1 - stay
	end
	return Color3.new(
		clamp(colour.R * stay + ramp[i + 2] * new, 0, 1),
		clamp(colour.G * stay + ramp[i + 3] * new, 0, 1),
		clamp(colour.B * stay + ramp[i + 4] * new, 0, 1)
	)
end

function Kept.bytes(kept: Kept): number
	return buffer.len(kept.light) + buffer.len(kept.hue)
end

return Kept
