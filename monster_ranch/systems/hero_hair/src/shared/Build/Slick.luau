--!native
--[[
	Slick: hair drawn smooth over the head to one or two knots (a ponytail, buns, puffs): one closed form down to a clean hair
	line, fine lines and strokes of light that run from the hair line to the knot.

		Slick.put(w, hair, {
			line = Slick.LINE | Slick.COVER | Shell.line(...)      over the ears | over them and down to the nape
			lift = 0.1                       studs above the skin
			knots = { { turn, height } ... }      a strand goes to the one that is nearest
			from = { { turn, height } ... }       where strands begin; both = true: also on her other side
			lit = 0x                         the ring of light around each knot and a few threads (Flow.pull); every = 3: also
			                                 every third strand of `from` is a stroke of light, 0.045 wide
			many = 28, ring = 42             how many lines go around a knot; how far from it the ring lies, degrees
			parting = true                   a straight line of skin (or of partingOf = 0x) from the forehead over the crown (or fn(a, b, c) -> above 0)
			wool = 0.115                     not hair but threads of wool, so thick; no ring of light
			more = fn(a, b, c) -> studs      waves: so much farther from the head there
			drawn = { { colour, field } }    painted instead of the lines that run to the knot (as `shapes` of Shell)
			ears = false                     the hair lies over her ears (with a line of its own)
			colour, step, back, rows, ink, thin, soft
		})
]]

local Flow = require(script.Parent.Flow)
local Shell = require(script.Parent.Shell)

local Slick = {}

Slick.LINE = Shell.line({
	{ 0, 0.5 },
	{ 26, 0.5 },
	{ 46, 0.36 },
	{ 58, 0.12 },
	{ 67, -0.26 },
	{ 74, -0.24 },
	{ 84, -0.06 },
	{ 97, -0.08 },
	{ 112, -0.36 },
	{ 135, -0.66 },
	{ 180, -0.74 },
})
Slick.COVER = Shell.line({
	{ 0, 0.5 },
	{ 26, 0.5 },
	{ 46, 0.36 },
	{ 58, 0.1 },
	{ 66, -0.32 },
	{ 77, -0.6 },
	{ 100, -0.7 },
	{ 180, -0.78 },
})

local function way(turn: number, high: number): Vector3
	local t, e = math.rad(turn), math.rad(high)
	return Vector3.new(math.sin(t) * math.cos(e), math.sin(e), -math.cos(t) * math.cos(e))
end

function Slick.put(w: any, hair: any, o: any)
	local near, lift = w.Head.near, (o.lift or 0.1) + (if w.far then 0.06 else 0) -- from afar the skin is coarse and came through
	local dome = Shell.DOME * 0.7
	local ears = o.ears ~= false and (o.line or Slick.LINE) ~= Slick.COVER
	local function form(a: number, b: number, z: number): number
		local much = lift
		if ears then
			-- Close to the head around the ears: they stand free.
			local far = math.sqrt((b + 0.06) ^ 2 + (z - 0.02) ^ 2 + (math.abs(a) - 1) ^ 2)
			much *= 0.2 + 0.8 * Shell.soft((far - 0.2) / 0.5)
		end
		if o.more then
			much += o.more(a, b, z)
		end
		return near(a, b, z) - much - dome * math.max(b, 0) ^ 2
	end
	local strands = {}
	local function strand(turn: number, high: number, i: number)
		local a = way(turn, high)
		local best, most = nil, -2
		for _, k in o.knots do
			local b = way(k[1], k[2])
			if a:Dot(b) > most then
				best, most = b, a:Dot(b)
			end
		end
		local path = {}
		for s = 0, 5 do
			local p = a:Lerp(best, s / 5 * 0.96).Unit
			path[s + 1] = {
				math.deg(math.atan2(p.X, -p.Z)),
				math.deg(math.asin(math.clamp(p.Y, -1, 1))),
				lift + dome * math.max(p.Y, 0) ^ 2,
			}
		end
		local bright = o.every and i % o.every == 0
		table.insert(strands, {
			path = path,
			wide = if bright then { 0, 0.045, 0.05, 0.02, 0 } else { 0, 0.014, 0.014, 0.008 },
			colour = if bright then (o.lit or w.Colour.mix(hair.base, 0xFFFFFF, 0.3)) else hair.line,
		})
	end
	for i, one in if o.wool or o.drawn then {} else o.from do
		strand(one[1], one[2], i)
		if o.both then
			strand(-one[1], one[2], i)
		end
	end
	local shapes = {
		{
			colour = hair.shadeOf,
			field = function(x: number, b: number, z: number, _, ny: number, nz: number): number
				-- Its edge goes up and down with the strands: a straight one looks like a cap.
				local cell = math.atan2(x, -z) * 5.4 + 0.6 * math.sin(math.atan2(x, -z) * 3)
				local n = math.floor(cell)
				local jag = (0.5 - 0.5 * math.cos((cell - n) * math.pi * 2))
					* (0.03 + 0.09 * ((n * 0.618034) % 1))
				return (-0.95 * ny + 0.2 * nz - 0.5 + jag - math.max(b, 0) * 0.5) * 0.7
			end,
		},
	}
	if o.drawn then
		shapes = o.drawn
	elseif o.wool and not w.far then
		local knots = {}
		for i, k in o.knots do
			knots[i] = way(k[1], k[2])
		end
		local groove, shade, twist, light = Flow.wool(knots, { thick = o.wool })
		local mix, lit, line = w.Colour.mix, o.lit or w.Colour.mix(hair.base, 0xFFFFFF, 0.3), hair.line
		for _, one in
			{ { shade, line, 0.2 }, { light, lit, 0.55 }, { twist, line, 0.5 }, { groove, line, 0.92 } }
		do
			table.insert(shapes, {
				field = one[1],
				colour = function(before)
					return mix(before, one[2], one[3])
				end,
			})
		end
	elseif not w.far then
		local knots = {}
		for i, k in o.knots do
			knots[i] = way(k[1], k[2])
		end
		local line, slip, thread, ring, heart =
			Flow.pull(knots, { many = o.many, ring = o.ring, wide = o.wide })
		local mix, lit = w.Colour.mix, o.lit or w.Colour.mix(hair.base, 0xFFFFFF, 0.3)
		local shade = hair.shadeOf
		local function soft(before: any): any
			return mix(before, if type(shade) == "function" then shade(before) else shade, 0.6)
		end
		table.insert(shapes, { colour = soft, field = slip })
		table.insert(shapes, {
			colour = function(before)
				return mix(before, lit, 0.5)
			end,
			field = ring,
		})
		table.insert(shapes, { colour = lit, field = heart })
		table.insert(shapes, {
			colour = function(before)
				return mix(before, lit, 0.3)
			end,
			field = thread,
		})
		table.insert(shapes, {
			colour = function(before)
				return mix(before, hair.line, 0.72)
			end,
			field = line,
		})
	end
	if o.parting then
		local field = if type(o.parting) == "function"
			then o.parting
			else function(a: number, b: number): number
				return if b < 0.1 then -0.1 else 0.02 - math.abs(a)
			end
		table.insert(shapes, { colour = o.partingOf or w.Cut.skin(w.colours.skin), field = field })
	end
	local shell = Shell.make(w, {
		form = form,
		line = o.line or Slick.LINE,
		edge = o.edge or 0.05,
		thin = o.thin or 0.3,
		soft = o.soft or 0.5,
		step = o.step or 8,
		back = o.back or 11,
		rows = o.rows or 8,
	})
	Shell.put(w, shell, {
		name = "smooth",
		colour = o.colour or hair.base,
		strands = strands,
		form = form,
		ink = o.ink,
		tones = false,
		shapes = shapes,
	})
end

return Slick
