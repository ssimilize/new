--!native
--[[
	Lay: one colour drawn over another as a cartoonist does it: an ink line around it, its own soft shade at its lower left
	edge, the shade it throws on what lies below. For wax, icing, patches, borders, bandages: a drawn edge is crisp, costs no
	triangle, and the form only has to swell a little where something thick lies.

		Lay.on(w, shape, field, colour, line?)    paints it: field above 0 inside, a distance in studs
		Lay.shade(field, more?) -> drawn          for `tones`: the shade of the layer and under it; more = the shade of the rest
		Lay.tinted(w) -> tint                     for `tones`: light colours get a lighter shade than the kit gives them
		Lay.tone(colour) -> colour                for `tones.tint`: the shade as the set sheets paint it: warm for cream, cool for white and mint
		Lay.night(w, colour) -> colour, done      black cloth: ink lines show on it, they are darker till done() is called, and it
		                                          must be called at the end of the piece. On any other cloth nothing changes
		Lay.bare(w) -> tint                       Lay.tone, and skin that is painted on a piece gets the shade her own skin has
		Lay.seam(w, { at, wide, front, back, x, z, high }, options)   a thin ring of ink where cloth ends on her skin
		Lay.own(w, "arm" | "leg", drawn)          shade is asked in the space of the hero, cuts in that of the limb: this turns
		                                          a function of the limb into one the shade understands
		Lay.part(a, b, ...) -> rule               above 0 where the form a is the outermost of these Fields: which of the joined forms a
		                                          place on the skin belongs to (a tongue, a shoe, a sock); its line is Cut.line of it
		Lay.arc(x, y, wide, high, thick, thin?) -> stroke      for Cut.strokes: a round bow, hanging below y (high < 0: above it)
		Lay.join(k, a, b, ...)                    several fields above 0 inside, with a fillet where they meet
		Lay.drops(w, form, { { { x, y, z } or { a, b, c }, long, r } }) -> field, shine      drops that run down a form, and the light on them
		Lay.dots({ { x, y, z, radius } }) -> field   round buttons. Paint lies on the rounded skin, a little outside a coarse net:
		                                          on a cuff of 22 sides a button needs 0.04 more than it shall show
		Lay.trim(w, shape, field, wide, colour)   a border between two ink lines, its outer edge where the field is 0
		Lay.swell(w, form, field, thick) -> Field the form, thicker where the layer lies
]]
type Any = any
type Rule = (number, number, number, number?, number?, number?) -> number

local V = Vector3.new
local sqrt, abs, max = math.sqrt, math.abs, math.max

local Lay = {}

function Lay.on(w: Any, shape: Any, field: Rule, colour: number, line: number?)
	local half = (line or 0.028) / 2
	if not w.far and half > 0 then
		w.Cut.split(shape, function(x, y, z, a, b, c)
			return field(x, y, z, a, b, c) + half
		end, w.ink)
		w.Cut.split(shape, function(x, y, z, a, b, c)
			return field(x, y, z, a, b, c) - half
		end, colour)
	else
		w.Cut.split(shape, field, colour)
	end
end

-- The light comes from above and from her right.
local DX, DY = 0.024, 0.036
function Lay.shade(field: Rule, more: Rule?): Rule
	return function(x, y, z, a, b, c)
		if field(x, y, z, a, b, c) > 0 then
			return -field(x - DX, y - DY, z, a, b, c)
		end
		local thrown = field(x + 0.01, y + 0.036, z, a, b, c)
		return if more then max(thrown, more(x, y, z, a, b, c)) else thrown
	end
end

function Lay.tinted(w: Any): (number) -> number
	local Cut, bright = w.Cut, w.Colour.bright
	return function(colour)
		return Cut.shade(colour, if bright(colour) > 0.78 then 0.55 else 1)
	end
end

-- Measured on the sheets: { of pale cloth }, { of deep cloth }, each red, green, blue: what is left of them in the shade.
local WARM = { { 0.925, 0.875, 0.835 }, { 0.8, 0.745, 0.84 } } -- cream to sand, wine to deeper wine
local PLAIN = { { 0.905, 0.9, 0.95 }, { 0.78, 0.76, 0.84 } } -- white to a cool grey
local COLD = { { 0.78, 0.885, 0.87 }, { 0.73, 0.79, 0.84 } } -- mint, pine, sky
local VIOLET = { { 0.79, 0.6, 0.86 }, { 0.74, 0.62, 0.8 } } -- lilac to a deep lilac
function Lay.tone(value: number): number
	local rgb = { value // 65536, value // 256 % 256, value % 256 }
	local pale = math.clamp(((0.3 * rgb[1] + 0.59 * rgb[2] + 0.11 * rgb[3]) / 255 - 0.35) / 0.3, 0, 1)
	pale = pale * pale * (3 - 2 * pale)
	local warm = math.clamp((rgb[1] - rgb[3]) / 255 / 0.13, -1, 1)
	local way, much = if warm > 0 then WARM else COLD, abs(warm)
	-- Lilac: as much red as blue, and little green.
	local violet = math.clamp(((rgb[1] + rgb[3]) / 2 - rgb[2]) / 255 / 0.2 - 0.1, 0, 1)
		* math.clamp(1 - (rgb[1] - rgb[3]) / 255 / 0.2, 0, 1)
	local out = 0
	for i = 1, 3 do
		local plain = PLAIN[2][i] + (PLAIN[1][i] - PLAIN[2][i]) * pale
		local own = way[2][i] + (way[1][i] - way[2][i]) * pale
		local keep = plain + (own - plain) * much
		keep += (VIOLET[2][i] + (VIOLET[1][i] - VIOLET[2][i]) * pale - keep) * violet
		out = out * 256 + math.floor(rgb[i] * keep + 0.5)
	end
	return out
end

function Lay.bare(w: Any): (number) -> number
	local skin = w.colours.skin
	return function(colour)
		return if colour == skin then w.Cut.skin(colour) else Lay.tone(colour)
	end
end

-- On black cloth the ink of the kit is as light as the cloth. The sheets draw it nearly black there, on cloth a little lighter.
function Lay.night(w: Any, colour: number): (number, () -> ())
	local ink, bright = w.ink, w.Colour.bright(colour)
	local dark = math.clamp((0.2 - bright) / 0.05, 0, 1)
	w.ink = w.Colour.mix(ink, 0x08060D, 0.8 * dark)
	return w.Colour.mix(colour, 0x8478AE, 0.24 * math.clamp((0.13 - bright) / 0.13, 0, 1)),
		function()
			w.ink = ink
		end
end

function Lay.seam(w: Any, row: { number }, options: Any)
	if w.far then
		return
	end
	local y, wide, front, back, x, z, high = unpack(row)
	local ring = w.Loft.make(
		{ { y, wide, front, back, x, z }, { y + (high or 0.036), wide, front, back, x, z } },
		{
			sides = options.sides or 20,
			bottom = false,
			top = false,
			colour = w.ink,
		}
	)
	options.sides = nil
	options.line = false
	options.name = options.name or "seam"
	options.tones = false
	w:Put(ring, options)
end

function Lay.own(w: Any, limb: string, drawn: Rule): Rule
	local back = w.Figure.bind(if limb == "arm" then "rightshoulder" else "righthip"):Inverse()
	local bx, by, bz, r1, r2, r3, r4, r5, r6, r7, r8, r9 = back:GetComponents()
	return function(x, y, z, a, b, c)
		local p = r1 * x + r2 * y + r3 * z + bx
		local q = r4 * x + r5 * y + r6 * z + by
		local r = r7 * x + r8 * y + r9 * z + bz
		return drawn(p, q, r, a, b, c)
	end
end

local function meet(k: number, a: number, b: number): number
	local h = max(k - abs(a - b), 0) / k
	return max(a, b) + h * h * k / 4
end

function Lay.join(k: number, ...: Rule): Rule
	local list = { ... }
	return function(x, y, z, a, b, c)
		local out = list[1](x, y, z, a, b, c)
		for i = 2, #list do
			out = meet(k, out, list[i](x, y, z, a, b, c))
		end
		return out
	end
end

function Lay.drops(w: Any, form: Any, list: { Any }): (Rule, Rule)
	local Patch = w.Patch
	local rows = {}
	local function row(a: Vector3, b: Vector3, r: number, r2: number)
		local d = b - a
		table.insert(rows, { a.X, a.Y, a.Z, d.X, d.Y, d.Z, max(d:Dot(d), 1e-9), r, r2 - r })
	end
	local lights = {}
	for _, one in list do
		local at, long, r = one[1], one[2], one[3]
		local a, b, c
		if type(at[1]) == "table" then -- its way is given: three places
			a, b, c =
				Patch.onto(form, V(unpack(at[1]))),
				Patch.onto(form, V(unpack(at[2]))),
				Patch.onto(form, V(unpack(at[3])))
		else
			a = Patch.onto(form, V(at[1], at[2], at[3]))
			b = Patch.onto(form, a - V(0, long * 0.5, 0))
			c = Patch.onto(form, b - V(0, long * 0.5, 0))
		end
		row(a, b, r * 0.92, r * 0.84)
		row(b, c, r * 0.84, r * 1.06)
		local s = if c.Z < 0 then 1 else -1
		local side = V(-c.Z, 0, c.X).Unit * s
		table.insert(lights, { c + side * (r * 0.34) + V(0, r * 0.3, 0), r * 0.26 })
	end
	local function field(x: number, y: number, z: number): number
		local best = -0.4
		for _, o in rows do
			local px, py, pz = x - o[1], y - o[2], z - o[3]
			if abs(px) > 0.6 or abs(pz) > 0.6 then
				continue
			end
			local t = math.clamp((px * o[4] + py * o[5] + pz * o[6]) / o[7], 0, 1)
			px, py, pz = px - o[4] * t, py - o[5] * t, pz - o[6] * t
			best = max(best, o[8] + o[9] * t - sqrt(px * px + py * py + pz * pz))
		end
		return best
	end
	local function shine(x: number, y: number, z: number): number
		local best = -0.4
		for _, o in lights do
			local p = o[1]
			best = max(best, o[2] - sqrt((x - p.X) ^ 2 + ((y - p.Y) * 0.62) ^ 2 + (z - p.Z) ^ 2))
		end
		return best
	end
	return field, shine
end

function Lay.part(mine: Rule, ...: Rule): Rule
	local others = { ... }
	return function(x, y, z)
		local own, best = mine(x, y, z), 0.4
		for _, other in others do
			best = math.min(best, other(x, y, z) - own)
		end
		return best
	end
end

function Lay.arc(x: number, y: number, wide: number, high: number, thick: number, thin: number?): Any
	local way, sizes = {}, {}
	for i = 0, 6 do
		-- Half an egg: a round bow stays round however small it is.
		local u = -math.cos(i / 6 * math.pi)
		way[i + 1] = V(x + u * wide / 2, y - high * math.sin(i / 6 * math.pi), 0)
		sizes[i + 1] = thick + ((thin or thick * 0.6) - thick) * u * u
	end
	return { way, sizes, true }
end

-- A round button: above 0 inside. flip = also on her left.
function Lay.dots(list: { { number } }, flip: boolean?): Rule
	return function(x, y, z)
		local best = -0.4
		for _, o in list do
			local u = if flip then abs(x) else x
			best = max(best, o[4] - sqrt((u - o[1]) ^ 2 + (y - o[2]) ^ 2 + (z - o[3]) ^ 2))
		end
		return best
	end
end

-- A border: a band of `wide` between two ink lines, its outer edge where the field is 0, itself on the side above 0.
function Lay.trim(w: Any, shape: Any, field: Rule, wide: number, colour: number, line: number?)
	Lay.on(w, shape, function(x, y, z, a, b, c)
		return wide / 2 - abs(field(x, y, z, a, b, c) - wide / 2)
	end, colour, line)
end

function Lay.swell(w: Any, form: Any, field: Rule, thick: number): Any
	return w.Field.grow(form, function(x: number, y: number, z: number): number
		return thick * math.clamp(0.5 + field(x, y, z) / 0.09, 0, 1)
	end)
end

return Lay
