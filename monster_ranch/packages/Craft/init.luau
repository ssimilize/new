--!native
--!optimize 2
--[[
	Craft: nine ways to dress a shape, one per world. How to use them: core/client/World/README.md.

		Craft.toon(shape, options) -> pieces       also Craft[worldId]; the shape is used up
		Craft.pieces(a, b, ...)                    pieces of several calls as one list, equal ones joined
		Craft.as(world) -> Craft                   the same table with one hand for everything: whatever craft a recipe asks
		                                           for, it gets this one (a barn made of jelly)
		Craft.lamp(shape, { depth, spot })          a glowing piece whose roundness is painted on it: stars, lamps
		Craft.Details                              stitches, buttons, bulbs, locks of wool, crystals ...
		Craft.Faces                                eyes with lids, mouths, brows, cheeks: whoever is alive. Someone large gets
		                                           a carved one: the option face = { ... } of every craft (Carve.luau)

	The shape comes painted with its own flat colours and nothing else: a craft paints the light, adds what is typical
	for it and picks the material. A piece is what becomes one MeshPart:
		{ shape, material = "SmoothPlastic", transparency = 0, reflectance = 0, light = nil or true, blink = nil or 1..3,
		  tile = the picture that lies on it (Tiles.luau), unit = the size its scale follows, grain = 1 }
	Plaster, Snow, Foil and Limestone get their picture by themselves; tile = false keeps a piece bare (glass), and
	what is Shape:Bare() stays bare within its piece (eyes, threads, buttons).
	light = it glows (Neon); blink = its place in a running row of lamps (World.Life). Neon is dimmed by itself so that it
	keeps its colour (Glow.luau): paint it in the colour it shall have, and give shapes that must be read a solid body.

	Options every craft knows: round = true (or what Shape:Round takes) makes low-sided bodies truly round, for what
	is seen near. unit = how big "big" is for this thing, in studs (default: the mean of its three
	sizes): lines, threads and strokes follow it. seed. grain = 2 makes the prints, pile and creases twice as big. Each craft's own options stand at its function.
]]

local Packages = script.Parent
local Shape = require(Packages.Shape)

local Details = require(script.Details)(Shape)
local Colour = Shape.Colour

type Any = any
export type Piece = {
	shape: Any,
	material: string,
	transparency: number,
	reflectance: number,
	light: boolean?,
	blink: number?,
	tile: (string | false)?,
	unit: number?,
	grain: number?,
}

local Craft = {
	Details = Details,
	Faces = require(script.Faces)(Shape),
	Glow = require(script.Glow),
	Tiles = require(script.Tiles),
}

Craft.Faces.carve = require(script.Carve)(Shape)

local PICTURE = { Plaster = "clay", Snow = "plush", Foil = "foil", Limestone = "moon" }

local function piece(shape: Any, material: string, more: any?): Piece
	local out: Any =
		{ shape = shape, material = material, transparency = 0, reflectance = 0, tile = PICTURE[material] }
	for key, value in more or {} do
		out[key] = value
	end
	return out
end
Craft.piece = piece

local function sizes(shape: Any, options: any): (number, number, number, number, number, number, number)
	local ax, ay, az, bx, by, bz = shape:Bounds()
	local unit = options.unit or (bx - ax + by - ay + bz - az) / 3
	if options.round then
		shape:Round(
			if type(options.round) == "table" then options.round else { close = unit * 0.006, most = 1200 }
		)
	end
	return unit, (ax + bx) / 2, (ay + by) / 2, (az + bz) / 2, bx - ax, by - ay, bz - az
end

local LX, LY, LZ = Shape.LIGHT[1], Shape.LIGHT[2], Shape.LIGHT[3]

-- A glowing body whose shape can be read. The engine gives Neon no shading at all, so its roundness is painted: warm and
-- deep where it turns away from the viewer (+z or -z), at the tips and towards the foot, a light spot at the upper left.
--   depth 0.52 how deep the rim gets    spot 0.55 how light the spot
function Craft.lamp(shape: Any, options: Any?): Piece
	local o = options or {}
	local _, cx, cy, _, wide, tall = sizes(shape, {})
	local half = math.max(wide, tall) / 2
	local depth, spot = o.depth or 0.52, o.spot or 0.55
	shape:Paint(function(x, y, _, nx, ny, nz, colour)
		local away = 1 - math.abs(nz)
		local foot = math.clamp(0.35 - (y - cy) / half, 0, 1)
		local out = math.clamp(math.sqrt((x - cx) ^ 2 + (y - cy) ^ 2) / half * 1.6 - 0.6, 0, 1)
		local deep = math.clamp(away ^ 1.3 * 0.65 + foot * 0.3 + out * 0.25, 0, 1)
		local shine = math.clamp((nx * LX + ny * LY + math.abs(nz) * LZ - 0.62) / 0.38, 0, 1)
		return Colour.light(Colour.dark(colour, deep * depth, 1), shine ^ 1.5 * spot)
	end)
	return piece(shape, "Neon", { light = true, transparency = o.transparency or 0 })
end

-- Everything with the same look goes into one piece: one draw call.
function Craft.pieces(...: { Piece }): { Piece }
	local out: { Piece } = {}
	local known = {}
	for _, list in { ... } do
		for _, one in list :: any do
			local key = string.format(
				"%s %s %.3f %.3f %s %s",
				one.material,
				tostring(one.tile or nil),
				one.transparency,
				one.reflectance,
				tostring(one.light),
				tostring(one.blink)
			)
			local same = known[key]
			if same then
				same.shape:Add(one.shape)
				same.unit = math.max(same.unit or 0, one.unit or 0) -- the same hands made all of it
			else
				known[key] = one
				table.insert(out, one)
			end
		end
	end
	return out
end

-- Is a point close to one of these places? For Fine: more triangles only where something small happens.
local function near(places: { { number } }, reach: number): (number, number, number) -> boolean
	return function(x, y, z)
		for _, at in places do
			local far = reach * (at[4] or 1)
			if (x - at[1]) ^ 2 + (y - at[2]) ^ 2 + (z - at[3]) ^ 2 < far * far then
				return true
			end
		end
		return false
	end
end

-- Fine by a share of unit. Without a wish of the recipe it gets coarser until the shape has at most `most` triangles:
-- a flat house has far more skin than a ball of the same unit.
local function even(shape: Any, unit: number, wish: number?, usual: number, most: number): Any
	if wish then
		return shape:Fine(unit * wish)
	end
	local start = shape:Stats().triangles
	local share = usual
	for _ = 1, 4 do
		local try = shape:Clone():Fine(unit * share)
		local count = try:Stats().triangles
		if count <= most or count <= start * 1.2 then
			break
		end
		share *= 1.3
	end
	return shape:Fine(unit * share)
end

-- Takes the corners out of a line of points: each goes a little towards the middle of its neighbours, a few times.
local function calm(points: any, closed: boolean?): any
	local count = #points
	for _ = 1, 5 do
		local new = table.create(count)
		for i, at in points do
			local a, b = points[i - 1], points[i + 1]
			if closed then
				a, b = a or points[count], b or points[1]
			end
			new[i] = if a and b
				then {
					(a[1] + 2 * at[1] + b[1]) / 4,
					(a[2] + 2 * at[2] + b[2]) / 4,
					(a[3] + 2 * at[3] + b[3]) / 4,
				}
				else at
		end
		points = new
	end
	return points
end

-- May something `long` lie here in this direction? The middle and both ends must be outside of eyes and mouths.
local function clear(where: any, at: any, dx: number, dy: number, dz: number, long: number): boolean
	if not where then
		return true
	end
	for _, share in { -0.5, -0.25, 0, 0.25, 0.5 } do
		local off = long * share
		if not where(at[1] + dx * off, at[2] + dy * off, at[3] + dz * off, at[4], at[5], at[6]) then
			return false
		end
	end
	return true
end

-- White window light: an oval and a dot beside it, where the light comes from. How things look wet or blown up.
local function gloss(shape: Any, into: Any, unit: number, count: number, seed: number, keep: any)
	if count <= 0 then
		return
	end
	local spots = shape:Spots(count, seed + 1, {
		apart = unit * 0.3,
		where = function(x, y, z, nx, ny, nz)
			-- It lies to the right of its place, its dot to the left.
			return nx * -0.5 + ny * 0.72 + nz * 0.48 > 0.86
				and clear(keep, { x, y, z, nx, ny, nz }, 0.95, 0.21, 0, unit * 0.4)
		end,
	})
	for i, at in spots do
		local long = unit * (if i == 1 then 0.2 else 0.12)
		local function oval(share: number): number
			return long * 0.52 * math.sqrt(math.max(0.004, 1 - (share * 2 - 1) ^ 2))
		end
		into:Add(
			shape
				:Strip(
					at,
					{ 0.9, 0.2, 0.3 },
					long,
					oval,
					{ cells = { 2, 9 }, height = unit * 0.01, colour = 0xFFFFFF }
				)
				:Bare()
		)
		local beside = { at[1] - long * 0.85, at[2] - long * 0.35, at[3] - long * 0.1 }
		into:Add(shape
			:Strip(beside, { 0.9, 0.2, 0.3 }, long * 0.28, function(share)
				return oval(share) * 0.5
			end, { cells = { 2, 6 }, height = unit * 0.01, colour = 0xFFFFFF })
			:Bare())
	end
end

-- ─── Toon ───────────────────────────────────────────────────────────────────────

--[[
	Two flat tones with a hard edge, an ink line around everything and a few strokes inside.
	  line      thickness of the ink in studs            strokes  how many short lines (default 4, 0 = none)
	  shade     how dark the dark tone is (0.36)          level    where it starts: higher = more shade (0.1)
	  shine     false = no light spot                    ink      its colour
	  fine      a share of unit (0.12): more triangles for what is seen near, so that the shade has a clean edge. The ink
	            line stays as coarse as the body was
	  treads    0.6 = no line where the skin looks up more than that: for what is so large that one walks on it
]]
function Craft.toon(shape: Any, options: any): { Piece }
	options = options or {}
	local unit = sizes(shape, options)
	local seed = (options.seed or 1) * 1.7
	local line = options.line or math.clamp(unit * 0.017, 0.06, 0.6)
	local ink = options.ink or 0x1B1B2F
	shape:Shade({ top = 0, bottom = 0, hollow = 0, contact = 0, edge = 0, fall = 0.08, under = 0.9 })
	local plain = shape:Clone()
	if options.fine then
		shape:Fine(unit * options.fine)
	end
	local level, wave = options.level or 0.1, 2.2 / unit
	local shade = options.shade or 0.36
	-- Creases and touching bodies push the edge of the shade, so there is one tone boundary and no smudge.
	local dark = shape:Dark({ top = 0, bottom = 0, hollow = 0.9, contact = 0.5, edge = 0, fall = 0 })
	shape:Split(
		function(x, y, z, nx, ny, nz, corner)
			return nx * LX
				+ ny * LY
				+ nz * LZ
				- level
				- dark[corner] * 1.7
				+ 0.16 * math.noise(x * wave + seed, y * wave, z * wave)
		end,
		nil,
		function(_, _, _, _, _, _, colour)
			-- Pale things have pale shade, warm ones a warm one.
			local r, _, b = Colour.split(colour)
			return Colour.dark(
				colour,
				shade * (1.2 - 0.55 * Colour.bright(colour)),
				math.clamp((r - b) / 170, 0, 0.9)
			)
		end
	)
	if options.shine ~= false then
		shape:Split(function(x, y, z, nx, ny, nz)
			return nx * -0.5
				+ ny * 0.72
				+ nz * 0.48
				- 0.955
				+ 0.03 * math.noise(x * wave * 2, y * wave * 2 + seed, z * wave)
		end, function(_, _, _, _, _, _, colour)
			return Colour.mix(colour, 0xFFFFF2, 0.62)
		end)
	end
	local strokes = options.strokes or 4
	if strokes > 0 then
		-- Short curved lines where light turns to shade, as if drawn around the form.
		local spots = plain:Spots(strokes, options.seed or 1, {
			where = function(_, _, _, nx, ny, nz)
				local light = nx * LX + ny * LY + nz * LZ
				return light > -0.35 and light < 0.35
			end,
		})
		for i, at in spots do
			local long = unit * (0.09 + 0.06 * (i % 3))
			local stroke = plain:Strip(at, { -LX, -LY * 0.6, -LZ }, long, function(share)
				return line * 1.9 * math.sin((share * 0.94 + 0.03) * math.pi) ^ 0.7
			end, { cells = { 1, 4 }, height = 0, lift = line * 0.4, colour = ink, turn = 0.8 })
			shape:Add(stroke)
		end
	end
	shape:Calm(0.8)
	-- Around a carved face the line follows the body as it was before: only its rim is ever seen, not a thousand small faces.
	shape:Hull(
		line,
		ink,
		{ of = options.body or plain, uneven = 0.45, below = 0.45, treads = options.treads }
	)
	return { piece(shape, "SmoothPlastic") }
end

-- ─── Jelly ──────────────────────────────────────────────────────────────────────

--[[
	A clear shell with light collecting at its foot, a brighter core, white gloss and bubbles.
	  clear    transparency of the shell (0.35)       core     share of the thinnest part between skin and core (0.24),
	                                                           false = no core (for thin things)
	  gloss    number of white spots (3)              bubbles  number of bubbles (6)
	  glow     colour that collects below             wobble   unevenness of the skin (0.012)
]]
function Craft.jelly(shape: Any, options: any): { Piece }
	options = options or {}
	local unit, _, cy, _, _, tall = sizes(shape, options)
	local seed = options.seed or 1
	shape:Lumps(unit * (options.wobble or 0.012), unit * 0.5, seed)
	local glow = options.glow
	local thin = unit
	for _, part in shape:Fit() do
		thin = math.min(thin, part.sx, part.sy, part.sz)
	end
	local inside = Shape.new()
	local gap = thin * (if type(options.core) == "number" then options.core else 0.24)
	if options.core ~= false then
		local core = shape:Clone():Inflate(-gap)
		core:Paint(function(_, y, _, _, _, _, colour)
			local share = math.clamp((y - cy) / tall + 0.5, 0, 1)
			return Colour.mix(
				Colour.light(colour, 0.35),
				glow or Colour.light(colour, 0.1),
				0.6 * (1 - share)
			)
		end)
		core:Shade({ top = 0.25, bottom = 0, hollow = 0.2, contact = 0.12, fall = 0 }):Calm(0.6)
		inside:Add(core)
	end
	local random = Shape.stream(seed * 13 + 3)
	local bubbles = options.bubbles or 6
	if bubbles > 0 then
		local bubble = Shape.ball(1, 2):Paint(0xFFFFFF)
		for _, at in shape:Spots(bubbles, seed + 5) do
			local size = unit * (0.02 + 0.035 * random())
			local deep = size * 0.5 + gap * 0.5 * random()
			inside:Place(
				bubble,
				size,
				at[1] - at[4] * deep,
				at[2] - at[5] * deep,
				at[3] - at[6] * deep,
				1,
				0,
				0,
				0,
				1,
				0,
				0,
				0,
				1
			)
		end
	end
	gloss(shape, inside, unit, options.gloss or 3, seed, options.where)
	-- Light gathers at the bottom of clear things, and their rim is the deepest colour.
	shape:Paint(function(_, y, _, _, ny, _, colour)
		local share = math.clamp((y - cy) / tall + 0.5, 0, 1)
		local low = Colour.mix(Colour.light(colour, 0.25), glow or colour, 0.6)
		return Colour.mix(low, Colour.dark(colour, 0.08 * (1 - math.abs(ny))), math.min(1, share * 1.5))
	end)
	shape:Shade({ top = 0.3, bottom = 0, hollow = 0.35, contact = 0.15, fall = 0, edge = 0.12 })
	return {
		piece(shape, "SmoothPlastic", {
			transparency = options.clear or 0.35,
			reflectance = 0.06,
			tile = "jelly",
			unit = unit,
			grain = options.grain,
		}),
		piece(inside:Minor(), "SmoothPlastic"),
	}
end

-- ─── Clay ───────────────────────────────────────────────────────────────────────

--[[
	Low lumps, thumbprints with a rim, a second colour not fully kneaded in.
	  lumps    how uneven (0.016)      dents   number of thumbprints (5)      print   their size as a share of unit (0.13)
	  fine     longest edge as a share of unit (0.15); bigger = fewer triangles, coarser prints
	  second   the colour in the streaks (default a neighbour of its own)     streaks  how much of it (0.3), 0 = none
]]
function Craft.clay(shape: Any, options: any): { Piece }
	options = options or {}
	local unit = sizes(shape, options)
	local seed = options.seed or 1
	even(shape:Soft(75), unit, options.fine, 0.15, 1100)
	shape:Lumps(unit * (options.lumps or 0.016), unit * 0.24, seed)
	local prints: any = options.dents or 5
	if prints > 0 then
		local size = unit * (options.print or 0.13)
		local spots = shape:Spots(prints, seed + 2, { apart = size * 1.7, where = options.where })
		local places = {}
		for i, at in spots do
			places[i] = { at[1], at[2], at[3], 0.8 + 0.4 * ((i * 0.618) % 1) }
		end
		shape:Fine(size * 0.8, near(places, size * 1.5))
		shape:Dents(places, size, size * 0.34, seed, 0.22)
		prints = places
	end
	local streaks = options.streaks or 0.3
	if streaks > 0 then
		local wave, s = 1.5 / unit, seed * 3.1
		local second = options.second
		shape:Split(function(x, y, z)
			local warp = math.noise(x * wave + s, y * wave, z * wave) * 4.5
			return math.sin((y * 1.5 + x * 0.7 + z * 0.5) * wave * 4.6 + warp) - (1 - streaks * 0.7)
		end, function(_, _, _, _, _, _, colour)
			return if second then Colour.mix(colour, second, 0.42) else Colour.vary(colour, 1, 0.13)
		end)
	end
	if type(prints) == "table" then
		-- The light in a thumbprint: a dim floor, a bright rim.
		local size = unit * (options.print or 0.13)
		shape:Paint(function(x, y, z, _, _, _, colour)
			for _, at in prints do
				local far = math.sqrt((x - at[1]) ^ 2 + (y - at[2]) ^ 2 + (z - at[3]) ^ 2) / (size * at[4])
				if far < 0.8 then
					return Colour.dark(colour, 0.13, 0.8)
				elseif far < 1.35 then
					return Colour.light(colour, 0.08 * (1 - math.abs(far - 1.05) / 0.3))
				end
			end
			return colour
		end)
	end
	shape:Shade({
		top = 0.12,
		bottom = 0.1,
		hollow = 0.6,
		contact = 0.26,
		edge = 0.18,
		fall = 0.06,
		warm = 0.75,
	})
	return { piece(shape, "Plaster", { unit = unit, grain = options.grain }) }
end

-- ─── Plush ──────────────────────────────────────────────────────────────────────

--[[
	A stuffed toy: a seam that pulls the skin in, big stitches across it, a patch, a button.
	  seams    list of fields (see Shape.Split); default two upright cuts through the middle; false = none
	  depth    how deep a seam lies (0.045)            thread   its colour
	  patch    colour of a sewn-on patch, or false     button   colour of a button, or false
	  stitch   length of a stitch as a share of unit (0.055)      fine     longest edge as a share of unit (0.17)
]]
function Craft.plush(shape: Any, options: any): { Piece }
	options = options or {}
	local unit, cx, cy, cz = sizes(shape, options)
	local seed = options.seed or 1
	local thread = Colour.of(options.thread or 0xFFF6E0)
	local seams = options.seams
	if seams == nil and options.face then
		-- Whoever has a face is sewn together from ear to ear and not across the nose.
		seams = {
			function(_, y, z)
				return z - cz + unit * 0.03 * math.sin((y - cy) * 5 / unit)
			end,
		}
	elseif seams == nil then
		local a = seed * 1.3
		local c, s = math.cos(a), math.sin(a)
		seams = {
			function(x, y, z)
				return (x - cx) * c + (z - cz) * s + unit * 0.03 * math.sin((y - cy) * 5 / unit)
			end,
			function(x, y, z)
				return (z - cz) * c - (x - cx) * s + unit * 0.03 * math.cos((y - cy) * 5 / unit)
			end,
		}
	end
	even(shape, unit, options.fine, 0.17, 700)
	local depth, wide = unit * (options.depth or 0.045), unit * 0.085
	for _, field in seams or {} do
		shape:Split(field) -- vertices on the line, so the valley is sharp
		local nx, ny, nz = shape:Smooth()
		local x, y, z = shape.x, shape.y, shape.z
		for n = 1, #x do
			if options.where and not options.where(x[n], y[n], z[n], nx[n], ny[n], nz[n]) then
				continue -- the filling would press a mouth shut
			end
			local far = field(x[n], y[n], z[n], nx[n], ny[n], nz[n]) / wide
			local pull = depth * math.exp(-math.abs(far) * 1.3) - depth * 0.22
			x[n] -= nx[n] * pull
			y[n] -= ny[n] * pull
			z[n] -= nz[n] * pull
		end
		shape:Touch()
	end
	local long = unit * (options.stitch or 0.055)
	local sewn = Shape.new()
	for _, field in seams or {} do
		sewn:Add(
			Details.stitches(
				shape,
				field,
				{ spacing = long * 2.4, length = long * 1.9, width = long * 0.36, colour = thread }
			)
		)
	end
	local function sunny(_, _, _, nx, ny, nz)
		return nx * -0.35 + ny * 0.25 + nz * 0.9 > 0.72
	end
	if options.patch then
		local spot = shape:Spots(1, seed + 7, { where = sunny })[1]
		if spot then
			local size = unit * 0.13
			local px, py, pz = spot[1], spot[2], spot[3]
			-- A square cut by hand, lying on the skin.
			local function square(grow: number)
				return function(x: number, y: number, z: number): number
					local a, b = (x - px) * 0.94 + (y - py) * 0.34, (y - py) * 0.94 - (x - px) * 0.34
					local far = (math.abs(a) ^ 5 + math.abs(b) ^ 5) ^ 0.2 + math.abs(z - pz) * 0.2
					return size * grow - far
				end
			end
			shape:Raise(square(1), unit * 0.014, { colour = options.patch })
			sewn:Add(
				Details.stitches(
					shape,
					square(0.97),
					{ spacing = long * 1.8, length = long * 1.2, width = long * 0.3, colour = thread }
				)
			)
		end
	end
	-- Dyed cloth: full colours, and light that never bleaches them.
	shape
		:Paint(function(_, _, _, _, _, _, colour)
			return Colour.strong(Colour.rich(colour, 0.24), 0.12)
		end)
		:Shade({
			top = 0.05,
			bottom = 0.05,
			hollow = 0.55,
			contact = 0.22,
			edge = 0,
			fall = 0.03,
			warm = 0.75,
		})
		:Calm(0.3)
	if options.button then
		local spot = shape:Spots(1, seed + 11, { where = sunny })[1]
		if spot then
			Details.stand(
				sewn,
				Details.button(unit * 0.12, options.button, thread),
				spot,
				1,
				1,
				0.3,
				0,
				-unit * 0.012
			)
		end
	end
	shape:Add(sewn)
	return { piece(shape, "Snow", { unit = unit, grain = options.grain }) }
end

-- ─── Foil ───────────────────────────────────────────────────────────────────────

--[[
	A foil balloon: two sheets welded along a crimped seam, wrinkles running into it, a mirrored horizon.
	  seam      a field; default the plane that faces the viewer (z); false = none
	  rim       width of the welded edge (0.045)          wrinkles   how many (22)
	  bulbs     size of a row of running lamps on the seam, as a share of unit, or nil
	  fine      longest edge as a share of unit (0.17)    gloss  number of white spots (2)
	  sky, deep colours that are mirrored above and at the horizon
]]
function Craft.foil(shape: Any, options: any): { Piece }
	options = options or {}
	local unit, _, _, cz = sizes(shape, options)
	local seed = options.seed or 1
	local seam = options.seam
	if seam == nil then
		seam = function(_, _, z)
			return z - cz
		end
	end
	local rim = unit * (options.rim or 0.045)
	local sky, deep = options.sky or 0xFFF3FF, options.deep or 0x3A1466
	local loops = if seam then shape:Trace(seam) else {}
	local extra = Shape.new()
	local lamps = {}

	-- What a mirror shows, by where the skin looks: sky, a horizon, the ground.
	local wave, s = 2.6 / unit, seed * 2.3
	local function look(x: number, y: number, z: number, nx: number, ny: number): number
		return ny + 0.22 * nx + 0.3 * math.noise(x * wave * 0.6 + s, y * wave * 0.6, z * wave * 0.6)
	end
	local function mirror(target: Any)
		even(target, unit, options.fine, 0.17, 700)
		-- Soft and bent, as on a balloon: light from above, a deep band where the horizon is, its own colour from below.
		target:Paint(function(x, y, z, nx, ny, _, colour)
			local up = look(x, y, z, nx, ny)
			local full = Colour.rich(colour, 0.2)
			local band = math.exp(-((up + 0.16) / 0.2) ^ 2)
			local r, g, b = Colour.split(full)
			local gild = math.clamp((math.min(r, g) - b) / 140, 0, 1)
			local under = Colour.mix(Colour.dark(full, 0.5, math.clamp((r - b) / 170, 0, 1)), deep, 0.15)
			if up > -0.16 then
				full = Colour.mix(full, sky, 0.62 * math.clamp((up - 0.25) / 0.75, 0, 1) ^ 1.6)
			else
				full = Colour.strong(full, 0.18 * math.clamp(-up, 0, 1))
				-- Gold from below is orange: in the blue light of the shade yellow turns green.
				full = Colour.mix(full, 0xFF7A1E, 0.4 * gild * math.clamp((-0.1 - up) / 0.4, 0, 1))
			end
			return Colour.mix(full, under, 0.42 * band)
		end)
	end

	for _, loop in loops do
		local steps = Shape.along(loop, rim * 1.15)
		local count = #steps
		if count < 6 then
			continue
		end
		-- The welded edge: a flat hem with a front and a back, crimped a little. Both sides are lit softly: as a ribbon
		-- with hard folds every second triangle of it turned from the light and looked brown.
		local before, first
		local function band(a: any, b: any)
			extra:Quad(a[1], a[3], b[3], b[1], 0xFFFFFF, -1, 0)
			extra:Quad(a[2], b[2], b[3], a[3], 0xF1ECFA, -1, 0)
		end
		for i, at in steps do
			local bx, by, bz =
				at[5] * at[9] - at[6] * at[8], at[6] * at[7] - at[4] * at[9], at[4] * at[8] - at[5] * at[7]
			local function corner(out: number, across: number): number
				return extra:Vertex(
					at[1] + (at[4] * out + bx * across) * rim,
					at[2] + (at[5] * out + by * across) * rim,
					at[3] + (at[6] * out + bz * across) * rim
				)
			end
			local crimp = if i % 2 == 0 then 0.07 else -0.07
			local here = { corner(-0.4, 0.34), corner(-0.4, -0.34), corner(1, crimp) }
			if before then
				band(before, here)
			end
			first = first or here
			before = here
		end
		if loop.closed and before then
			band(before, first)
		end
		if options.bulbs then
			for _, at in Shape.along(loop, unit * options.bulbs * 2.6) do
				table.insert(
					lamps,
					{ at[1] + at[4] * rim, at[2] + at[5] * rim, at[3] + at[6] * rim, at[4], at[5], at[6] }
				)
			end
		end
	end
	local wrinkles = options.wrinkles or 22
	if #loops > 0 and wrinkles > 0 then
		local whole = 0
		for _, loop in loops do
			for i = 2, #loop.points do
				local a, b = loop.points[i - 1], loop.points[i]
				whole += math.sqrt((a[1] - b[1]) ^ 2 + (a[2] - b[2]) ^ 2 + (a[3] - b[3]) ^ 2)
			end
		end
		local random = Shape.stream(seed * 5 + 1)
		for _, loop in loops do
			for i, at in Shape.along(loop, whole / wrinkles * 2) do
				-- From the seam inwards, on both faces: a thin ridge of light with its shadow beside it.
				local bx, by, bz =
					at[5] * at[9] - at[6] * at[8],
					at[6] * at[7] - at[4] * at[9],
					at[4] * at[8] - at[5] * at[7]
				for _, side in { -1, 1 } do
					local skew = (random() - 0.5) * 0.7
					local dx, dy, dz =
						bx * side + at[7] * skew, by * side + at[8] * skew, bz * side + at[9] * skew
					local long, wide = unit * (0.09 + 0.11 * random()), unit * (0.014 + 0.012 * random())
					for half, colour in { 0xFFFFFF, deep } do
						local off = (half - 1.5) * wide
						local from = { at[1] + at[7] * off, at[2] + at[8] * off, at[3] + at[9] * off }
						extra:Add(
							shape:Strip(
								from,
								{ dx, dy, dz },
								long * (if half == 1 then 1 else 0.8),
								function(share)
									return wide * (1 - share) ^ 0.8 + math.max(0.002, unit * 0.0003)
								end,
								{
									cells = { 1, 3 },
									height = unit * 0.004,
									lift = unit * 0.003,
									colour = colour,
								}
							)
						)
					end
				end
				if i > 200 then
					break
				end
			end
		end
	end
	-- The edge takes the colour of what it holds together.
	local base = shape:Fit()[1]
	local tone = if base then base.colour else 0xFFFFFF
	for i = 1, #extra.c do
		extra.c[i] = Colour.mix(tone, extra.c[i], if extra.c[i] == deep then 0.24 else 0.55)
	end
	mirror(shape)
	shape:Shade({ top = 0.1, bottom = 0.05, hollow = 0.4, contact = 0.35, fall = 0 })
	gloss(shape, extra, unit, options.gloss or 2, seed, options.where)
	shape:Add(extra:Minor())
	local out = { piece(shape, "Foil", { reflectance = 0.12, unit = unit, grain = options.grain }) }
	if #lamps > 0 then
		local colours = { 0xFFF1B8, 0xFF8AD0, 0x9DF1FF }
		for i, lamp in Details.bulbs(lamps, unit * options.bulbs) do
			table.insert(out, piece(lamp:Paint(colours[i]), "Neon", { light = true, blink = i }))
		end
	end
	return out
end

-- ─── Painted ────────────────────────────────────────────────────────────────────

--[[
	Brush strokes that stand out, each a slightly different hue, ragged at the ends; paint runs down below.
	  strokes  how many (34)         size   length of a stroke as a share of unit (0.3)
	  flow     function(x, y, z, nx, ny, nz) -> dx, dy, dz: which way the brush went (default around and down)
	  drips    how many (4)          accents  colours of a few odd strokes, a list
	  	  where    function(x, y, z, nx, ny, nz) -> boolean: strokes only there (not across a window)
	  thin     width of a stroke against the usual one (1): 0.55 for fur, 1.3 for a wall         cells  of a stroke ({ 4, 4 })
	  tones    { shadow, low, middle, light }: what has the colour `base` is painted in these four, by where the light falls,
	           and every stroke takes the one beside it: that is what makes a painting of it. Muzzles and paws stay as they are
	  under    how dark an underside is (0.6); 0.2 for what is mostly seen from below
]]
function Craft.painted(shape: Any, options: any): { Piece }
	options = options or {}
	local unit = sizes(shape, options)
	local seed = options.seed or 1
	shape:Lumps(unit * 0.012, unit * 0.3, seed)
	local tones, plain = options.tones, nil
	local function level(x: number, y: number, z: number, nx: number, ny: number, nz: number): number
		return 0.56
			+ 0.26 * ny
			- 0.12 * nx
			+ 0.12 * nz
			+ 0.5 * math.noise(x * 4 / unit, y * 4 / unit + seed, z * 4 / unit)
	end
	local function tone(share: number): number
		return tones[math.clamp(math.ceil(share * #tones), 1, #tones)]
	end
	if tones then
		local base = Colour.of(options.base)
		plain = shape:Clone():Paint(function(_, _, _, _, _, _, colour)
			return if colour == base then 0xFFFFFF else 0
		end)
		shape:Paint(function(x, y, z, nx, ny, nz, colour)
			return if colour == base then Colour.mix(base, tone(level(x, y, z, nx, ny, nz)), 0.8) else colour
		end)
	end
	shape:Shade({
		top = 0.16,
		bottom = 0.1,
		hollow = 0.5,
		contact = 0.3,
		edge = 0.05,
		fall = 0.08,
		under = options.under or 0.6,
	})
	local canvas = shape:Clone()
	local size = unit * (options.size or 0.3)
	local random = Shape.stream(seed * 11 + 2)
	local accents = options.accents
	local wave = 1.4 / unit
	local flow = options.flow
		or function(x, y, z, nx, _, nz)
			local turn = math.noise(x * wave, y * wave + seed, z * wave) * 2.4 + 0.5
			return -nz * math.cos(turn), -math.sin(turn), nx * math.cos(turn)
		end
	local thin, cells = options.thin or 1, options.cells or { 4, 4 }
	-- The same places once more, to know which of them lie on the base colour.
	local own = if plain then plain:Spots(options.strokes or 34, seed, { where = options.where }) else nil
	for i, at in canvas:Spots(options.strokes or 34, seed, { where = options.where }) do
		local ink = at[7]
		if accents and i % 7 == 3 then
			ink = Colour.mix(ink, accents[(i // 7) % #accents + 1], 0.6)
		elseif own and own[i][7] > 0x7F7F7F then
			local share = level(at[1], at[2], at[3], at[4], at[5], at[6])
			ink = Colour.mix(ink, tone(share + (random() - 0.35) * 0.55), 0.85)
		else
			ink = Colour.vary(ink, random() * 2 - 0.8, 0.22)
		end
		local dx, dy, dz = flow(at[1], at[2], at[3], at[4], at[5], at[6])
		local size1 = math.max(math.sqrt(dx * dx + dy * dy + dz * dz), 1e-6)
		dx, dy, dz = dx / size1, dy / size1, dz / size1
		local long, wide = size * (0.7 + 0.6 * random()), size * (0.3 + 0.16 * random()) * thin
		if not clear(options.where, at, dx, dy, dz, long * 1.1) then
			continue
		end
		-- The brush starts half a stroke before the place it was meant for.
		local from = { at[1] - dx * long / 2, at[2] - dy * long / 2, at[3] - dz * long / 2 }
		shape:Add(canvas:Strip(from, { dx, dy, dz }, long, function(share)
			return wide
				* (0.72 + 0.28 * math.sin(math.min(share * 2.2, 1) * math.pi / 2))
				* (1 - 0.25 * share)
		end, {
			cells = cells,
			height = size * 0.075,
			ragged = 0.55,
			bristles = 0.16,
			colour = ink,
			turn = (random() - 0.5) * (options.turn or 1.2),
			seed = i + seed * 100,
		}))
	end
	local drips = options.drips or 4
	if drips > 0 then
		for i, at in
			canvas:Spots(drips, seed + 3, {
				where = function(_, _, _, _, ny)
					return ny < -0.35
				end,
			})
		do
			local drop =
				Details.drip(unit * (0.12 + 0.16 * random()), unit * 0.017, Colour.vary(at[7], 0.6, 0.2), i)
			shape:Add(drop, at[1], at[2] + unit * 0.01, at[3])
		end
	end
	return {
		piece(
			shape,
			"SmoothPlastic",
			{ reflectance = 0.03, tile = "painted", unit = unit, grain = options.grain }
		),
	}
end

-- ─── Film ───────────────────────────────────────────────────────────────────────

--[[
	A cartoon of 1930: greys, black forms with white rims, everything has a face. Only the exact colour `gold`
	(default the accent of Film City) keeps its colour.
	  rim      thickness of the rim in studs         ink, paper   the two ends of the greys
	  face     { x, y, z, size }: eyes and a smile there, facing +z; more in Craft.Details
	  contrast how far greys are pushed apart (1.25)         shine   false = no curved light (floors, islands)
]]
function Craft.film(shape: Any, options: any): { Piece }
	options = options or {}
	local unit = sizes(shape, options)
	local ink, paper = options.ink or 0x0B0B0C, options.paper or 0xF4EFE2
	local gold = Colour.of(options.gold or 0xE0B84C)
	local rim = options.rim or math.clamp(unit * 0.02, 0.07, 0.6)
	local contrast = options.contrast or 1.25
	local bright, area = 0, 0
	shape:Paint(function(_, _, _, _, _, _, colour)
		if colour == gold then
			return colour
		end
		local level = math.clamp((Colour.bright(colour) - 0.5) * contrast + 0.46, 0.03, 0.97)
		bright += level
		area += 1
		return Colour.mix(ink, paper, level)
	end)
	shape:Shade({ top = 0, bottom = 0, hollow = 0, contact = 0, edge = 0, fall = 0.12, under = 0 })
	local plain = shape:Clone()
	local wave = 2 / unit
	local dark = shape:Dark({ top = 0, bottom = 0, hollow = 0.9, contact = 0.7, edge = 0, fall = 0 })
	shape:Split(
		function(x, y, z, nx, ny, nz, corner)
			return nx * LX
				+ ny * LY
				+ nz * LZ
				+ 0.12
				- dark[corner] * 1.7
				+ 0.1 * math.noise(x * wave, y * wave, z * wave)
		end,
		nil,
		function(_, _, _, _, _, _, colour)
			return Colour.mix(colour, ink, 0.55)
		end
	)
	if options.shine ~= false then
		-- The curved light of a wet black ball.
		shape:Split(function(x, y, z, nx, ny, nz)
			local a = nx * -0.62 + ny * 0.62 + nz * 0.48
			return 0.06
				- math.abs(a - 0.86)
				- 0.02 * math.noise(x * wave, y * wave, z * wave)
				- math.max(0, 0.1 - ny) * 0.8
		end, function(_, _, _, _, _, _, colour)
			return Colour.mix(colour, paper, 0.88)
		end)
	end
	shape:Calm(0.85)
	local light = area > 0 and bright / area > 0.55
	shape:Hull(rim, if light then ink else paper, { of = plain, uneven = 0.2, below = 0.15 })
	if options.face then
		local face = options.face
		local size = face[4]
		local on = Shape.new()
		on:Add(Details.eye(size, { look = -35, ink = ink, white = paper }), -size * 0.48, 0, 0)
		on:Add(Details.eye(size, { look = -35, ink = ink, white = paper }), size * 0.48, 0, 0)
		on:Add(
			Details.smile(size * 1.5, { ink = if light then ink else paper, open = false }),
			0,
			-size * 0.75,
			0
		)
		shape:Add(on:Minor(), face[1], face[2], face[3])
	end
	return { piece(shape, "SmoothPlastic") }
end

-- ─── Fluff ──────────────────────────────────────────────────────────────────────

--[[
	Slim tufts all over, combed one way with slow swirls, lit as one soft body. Two kinds: locks of long fur, or short
	wool (puffs), which is calmer on big things and clouds.
	  locks    how many (340)         length  as a share of unit (0.13)       width  as a share of the length (0.62)
	  puffs    wool instead of locks: how many places; each has 13 triangles, a lock 5       length  their size
	  comb     { x, y, z }: which way they lie (default down)                 where  field-like function: only there
	  tufts    { count =, length = 0.2, width = 0.75, pale = 0.3, lean = 2.9 }: thick curls of wool, 21 triangles each, that break
	           the outline and hang over each other. For giants; locks = 0 beside them
]]
-- Thick curls on `body`, laid into `into`, each lit half like the body and half like something round.
local function tufts(into: any, body: any, unit: number, o: any, options: any)
	local long = unit * (o.length or 0.2)
	local comb, where, seed =
		o.comb or options.comb or { 0.2, -1, 0.35 }, o.where or options.where, options.seed or 1
	local random = Shape.stream(seed * 13 + 5)
	local spots = body:Spots(o.count or 60, seed + 3, { where = where, apart = o.apart })
	-- From the tips to the roots: what hangs above lies over what hangs below.
	local wave = 1.4 / unit
	for _, at in spots do
		local x, y, z, nx, ny, nz = table.unpack(at, 1, 6)
		local dx = comb[1] + 0.9 * math.noise(x * wave + seed, y * wave, z * wave) + (random() - 0.5) * 0.4
		local dy = comb[2] + 0.4 * math.noise(x * wave, y * wave + seed, z * wave) + (random() - 0.5) * 0.3
		local dz = comb[3] + 0.9 * math.noise(x * wave, y * wave, z * wave + seed) + (random() - 0.5) * 0.4
		local d = dx * nx + dy * ny + dz * nz
		dx, dy, dz = dx - nx * d, dy - ny * d, dz - nz * d
		local size = math.max(math.sqrt(dx * dx + dy * dy + dz * dz), 1e-3)
		dx, dy, dz = dx / size, dy / size, dz / size
		local lean = o.lean or 2.9
		local lx, ly, lz = nx + dx * lean, ny + dy * lean, nz + dz * lean
		size = math.sqrt(lx * lx + ly * ly + lz * lz)
		local tall = long * (0.8 + 0.45 * random())
		local place = { x, y, z, lx / size, ly / size, lz / size }
		if where and not where(x + place[4] * tall, y + place[5] * tall, z + place[6] * tall, nx, ny, nz) then
			continue
		end
		local root = Colour.vary(Colour.dark(at[7], 0.07), random() * 2 - 1, 0.03)
		local curl = Details.tuft(
			(o.width or 0.75) * (0.85 + 0.3 * random()),
			root,
			Colour.light(at[7], o.pale or 0.3),
			(random() - 0.5) * 0.3
		)
		local first = #into.x
		Details.stand(into, curl, place, tall, dx, dy, dz, -long * 0.12)
		for n = first + 1, #into.x do
			local u, v, w =
				into.u[n] * 0.62 + nx * 0.6, into.v[n] * 0.62 + ny * 0.6, into.w[n] * 0.62 + nz * 0.6
			local much = math.max(math.sqrt(u * u + v * v + w * w), 1e-3)
			into.u[n], into.v[n], into.w[n] = u / much, v / much, w / much
		end
	end
end
function Craft.fluff(shape: Any, options: any): { Piece }
	options = options or {}
	local unit = sizes(shape, options)
	local seed = options.seed or 1
	-- A lock has one colour, so what darkens only a few of them reads as a patch: a puff does not shade itself.
	shape:Shade({ top = 0.1, bottom = 0.1, hollow = 0.2, contact = 0.22, edge = 0, fall = 0.05, whole = true })
	shape:Paint(function(_, _, _, _, _, _, colour)
		return Colour.strong(Colour.rich(colour, 0.2), 0.05)
	end)
	local body = shape:Clone()
	local many, long = options.locks or (if options.tufts then 0 else 340), unit * (options.length or 0.13)
	local wide = long * (options.width or 0.62)
	local comb = options.comb or { 0.35, -1, 0.5 }
	local random = Shape.stream(seed * 7 + 4)
	local fur = Shape.new()
	fur.u, fur.v, fur.w = {}, {}, {}
	-- Which way the hair lies: along the comb, with slow swirls, so that neighbours lie side by side.
	local wave, s = 1.7 / unit, seed * 2.7
	if options.puffs then
		-- Short and dense: a woolly blanket of flat tufts.
		many, long, wide = math.floor(options.puffs * 2.6), long * 0.72, long * 0.5
	end
	for _, at in
		body:Spots(many, seed, { where = options.where, apart = if options.puffs then long * 0.3 else nil })
	do
		local tone = Colour.vary(at[7], random() * 2 - 1, 0.025)
		local lock =
			Details.lock(1, wide / long, at[7], Colour.light(tone, if options.puffs then 0.07 else 0.12))
		local nx, ny, nz = at[4], at[5], at[6]
		local px, py, pz = at[1] * wave, at[2] * wave, at[3] * wave
		local dx, dy, dz =
			comb[1] + 1.5 * math.noise(px + s, py, pz) + (random() - 0.5) * 0.7,
			comb[2] + 1.1 * math.noise(px, py + s, pz) + (random() - 0.5) * 0.5,
			comb[3] + 1.5 * math.noise(px, py, pz + s) + (random() - 0.5) * 0.7
		local d = dx * nx + dy * ny + dz * nz
		dx, dy, dz = dx - nx * d, dy - ny * d, dz - nz * d
		local size = math.max(math.sqrt(dx * dx + dy * dy + dz * dz), 1e-3)
		dx, dy, dz = dx / size, dy / size, dz / size
		-- Nearly flat: only the tips stand off, that is what one sees against the sky.
		local lean = (if options.puffs then 3.4 else 2.2) + 1.6 * random() + 3 * math.max(ny, 0) ^ 3
		local lx, ly, lz = nx + dx * lean, ny + dy * lean, nz + dz * lean
		size = math.sqrt(lx * lx + ly * ly + lz * lz)
		local place = { at[1], at[2], at[3], lx / size, ly / size, lz / size }
		local first, tall = #fur.x, long * (0.8 + 0.5 * random())
		-- What must stay free (a door, a window) stays free of the tips of its neighbours too.
		local where = options.where
		if
			where
			and not where(
				at[1] + place[4] * tall,
				at[2] + place[5] * tall,
				at[3] + place[6] * tall,
				nx,
				ny,
				nz
			)
		then
			continue
		end
		Details.stand(fur, lock, place, tall, dx, dy, dz, -long * 0.1)
		-- The light of the body, not of the lock: soft, no flicker of tiny faces.
		for n = first + 1, #fur.x do
			fur.u[n], fur.v[n], fur.w[n] = nx, ny, nz
		end
	end
	if options.tufts then
		tufts(fur, body, unit, options.tufts, options)
	end
	shape:Add(fur:Minor())
	shape:Calm(0.35)
	return { piece(shape, "Snow", { tile = "fluff", unit = unit, grain = options.grain }) }
end

-- ─── Moon ───────────────────────────────────────────────────────────────────────

--[[
	Cut stone: hard facets, craters, pale dust on what looks up, thin lines that glow, crystals.
	  craters  how many (5)          crater   their size as a share of unit (0.13)
	  veins    a field whose line glows, or false (default one crack around)     glow  its colour
	  crystals how many (3)          dust     colour of the dust, or false       facet  hard from this angle on (18)
	  fine     longest edge as a share of unit (0.17)
]]
function Craft.moon(shape: Any, options: any): { Piece }
	options = options or {}
	local unit, cx, cy = sizes(shape, options)
	local seed = options.seed or 1
	local glow = Colour.of(options.glow or 0x4DA3FF)
	even(shape, unit, options.fine, 0.17, 550)
	shape:Lumps(unit * 0.02, unit * 0.22, seed)
	local craters = options.craters or 5
	if craters > 0 then
		local size = unit * (options.crater or 0.13)
		local spots = shape:Spots(craters, seed + 1, {
			apart = size * 1.9,
			where = function(x, y, z, nx, ny, nz)
				local at = { x, y, z, nx, ny, nz }
				if
					not (
						clear(options.where, at, 1, 0, 0, size * 3.2)
						and clear(options.where, at, 0, 1, 0, size * 3.2)
					)
				then
					return 0 -- not even its rim in a face
				end
				return 0.35 + 0.65 * math.max(ny, 0) -- most of them where they are seen
			end,
		})
		local places = {}
		for i, at in spots do
			places[i] = { at[1], at[2], at[3], if i % 3 == 1 then 1.35 elseif i % 3 == 2 then 0.8 else 0.6 }
		end
		shape:Fine(size * 0.75, near(places, size * 1.5))
		shape:Dents(places, size, size * 0.4, seed + 1, 0.6)
		-- A dark floor and a pale rim, cut clean.
		for ring, reach in { 1.12, 0.74 } do
			shape:Split(function(x, y, z)
				local near = math.huge
				for _, at in places do
					near = math.min(
						near,
						math.sqrt((x - at[1]) ^ 2 + (y - at[2]) ^ 2 + (z - at[3]) ^ 2) / (size * at[4])
					)
				end
				return reach - near
			end, function(_, _, _, _, _, _, colour)
				return if ring == 1 then Colour.light(colour, 0.28) else Colour.dark(colour, 0.42)
			end)
		end
	end
	shape:Soft(options.facet or 18)
	local dust = if options.dust == nil then 0xE9ECF5 else options.dust
	local wave, s = 2.2 / unit, seed * 1.9
	if dust then
		shape:Split(function(x, y, z, _, ny)
			return ny - 0.62 + 0.4 * math.noise(x * wave + s, y * wave, z * wave)
		end, function(x, y, z, nx, ny, nz, colour)
			if options.where and not options.where(x, y, z, nx, ny, nz) then
				return colour
			end
			return Colour.mix(colour, dust, 0.62)
		end)
	end
	shape:Shade({
		top = 0.12,
		bottom = 0.1,
		hollow = 0.6,
		contact = 0.3,
		edge = 0.16,
		fall = 0.08,
		under = 1.1,
	})
	local light = Shape.new()
	local veins = options.veins
	if veins == nil then
		veins = function(x, y, z)
			return (y - cy) * 0.9
				+ (x - cx) * 0.45
				+ unit * 0.3 * math.noise(x * wave * 1.3 + s, y * wave, z * wave * 1.3)
		end
	end
	if veins then
		for _, loop in shape:Trace(veins) do
			local points, whole = {}, loop.closed
			local function lay()
				if #points > 3 then
					light:Add(
						Shape.tube(
							points,
							unit * 0.006,
							{ sides = 3, smooth = 1, closed = whole, colour = glow }
						)
					)
				end
				points = {}
			end
			for _, at in calm(Shape.along(loop, unit * 0.055), loop.closed) do
				local x, y, z, nx, ny, nz = shape:Near(at[1], at[2], at[3])
				if options.where and not options.where(x, y, z, nx, ny, nz) then
					whole = false -- the crack stops at a face and goes on behind it
					lay()
					continue
				end
				local off = unit * 0.005
				table.insert(points, { x + nx * off, y + ny * off, z + nz * off })
			end
			lay()
		end
	end
	local crystals = options.crystals or 3
	if crystals > 0 then
		for i, at in
			shape:Spots(crystals, seed + 6, {
				where = function(x, y, z, nx, ny, nz)
					return ny > 0.1 and clear(options.where, { x, y, z, nx, ny, nz }, 0, 1, 0, unit * 0.44) -- it stands up
				end,
			})
		do
			for k = 0, 2 do
				local size = unit * (0.17 - 0.045 * k)
				local stone = Details.crystal(size, size * 0.36, Colour.mix(glow, 0xFFFFFF, 0.25), i * 3 + k)
				local a = k * 2.1 + i
				local place = {
					at[1] + math.cos(a) * size * 0.2 * k,
					at[2],
					at[3] + math.sin(a) * size * 0.2 * k,
					at[4] + math.cos(a) * 0.35 * k,
					at[5] + 0.4,
					at[6] + math.sin(a) * 0.35 * k,
				}
				local long = math.sqrt(place[4] ^ 2 + place[5] ^ 2 + place[6] ^ 2)
				place[4], place[5], place[6] = place[4] / long, place[5] / long, place[6] / long
				Details.stand(shape, stone, place, 1, 1, 0, 0.3, -size * 0.12)
			end
		end
	end
	local out = { piece(shape, "Limestone", { unit = unit, grain = options.grain }) }
	if #light.x > 0 then
		table.insert(out, piece(light:Minor(), "Neon", { light = true }))
	end
	return out
end

-- face = { ... } in the options of any craft: it is carved into the body first, and gets its eyeballs, teeth and tongue last.
-- Film draws its own faces.
for _, world in { "toon", "jelly", "clay", "plush", "foil", "painted", "fluff", "moon" } do
	local craft = (Craft :: any)[world]
	Craft[world] = function(shape: Any, options: any): { Piece }
		if not (options and options.face) then
			return craft(shape, options)
		end
		local with = table.clone(options)
		with.unit = sizes(shape, with) -- rounds the body too, which must not happen to a face
		with.round = nil
		with.body = if world == "toon" then shape:Clone() else nil
		local face = Craft.Faces.carve(shape, with.face)
		local where = with.where
		with.where = function(x, y, z, nx, ny, nz)
			return face.free(x, y, z, nx, ny, nz) and (not where or where(x, y, z, nx, ny, nz))
		end
		local pieces = craft(shape, with)
		face.finish(pieces[1].shape)
		return pieces
	end
end

local HANDS = { "toon", "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }
local forced: { [string]: any } = {}

function Craft.as(world: string): any
	local hand = forced[world]
	if not hand then
		local own = (Craft :: any)[world]
		assert(table.find(HANDS, world) and own, "there is no craft called " .. tostring(world))
		hand = table.clone(Craft :: any)
		for _, name in HANDS do
			hand[name] = own
		end
		forced[world] = hand
	end
	return hand
end

return Craft
