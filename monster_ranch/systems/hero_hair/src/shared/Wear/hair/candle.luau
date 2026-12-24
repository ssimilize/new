--!native
-- One big smooth candle flame that leans to her left and licks back over the crown, a curled wick on top.
local V = Vector3.new
local Shell = require(script.Parent.Parent.Parent.Build.Shell)
local Candle = require(script.Parent.Parent.Parent.Live.Candle)

-- The flame over the crown: places from the middle of the head, and how thick it is there. The first part grows out of the
-- head as one form, the last is a blade with a true point.
local FLAME = {
	{ -0.2, 0.36, -0.18, 0.8 },
	{ -0.36, 0.78, -0.32, 0.68 },
	{ -0.46, 1.12, -0.4, 0.49 },
	{ -0.45, 1.42, -0.38, 0.32 },
	{ -0.32, 1.68, -0.26, 0.17 },
	{ -0.1, 1.87, -0.06, 0.065 },
	{ 0.13, 1.93, 0.12, 0 },
}

-- The form, and how far a place is from the flame itself.
local function flame(w: any): (any, any)
	local near, rod, smin = w.Head.near, w.Field.rod, w.Field.smin
	-- Finely divided, or one would see where one piece ends and the next begins.
	local path, wide = {}, {}
	for i = 1, 5 do
		path[i], wide[i] = V(FLAME[i][1], FLAME[i][2], FLAME[i][3]), FLAME[i][4]
	end
	local curve = w.Lock.along(w.Lock.soft(path, 6), 11)
	local rods = {}
	for i = 1, 9 do
		local p, q = curve[i], curve[i + 1]
		-- Its end is slimmer than the blade that takes over there.
		local r, r2 = w.Lock.pick(wide, (i - 1) / 10), w.Lock.pick(wide, i / 10)
		rods[i] = rod(
			{ p.X, p.Y, p.Z },
			{ q.X, q.Y, q.Z },
			r * (if i > 7 then 0.86 else 1),
			r2 * (if i > 6 then 0.86 else 1)
		)
	end
	local function tongue(a: number, b: number, c: number): number
		local best = math.huge
		for i = 1, 9 do
			best = math.min(best, rods[i](a, b, c))
		end
		return best
	end
	return function(a: number, b: number, c: number): number
		-- Fuller behind than over the brow, close to the head around the ears.
		local lift = 0.14 + 0.08 * math.clamp((c + 0.6) / 1.2, 0, 1) + 0.12 * Shell.soft((b + 0.3) / 1.5)
		return smin(near(a, b, c) - lift, tongue(a, b, c), 0.4)
	end,
		tongue
end

-- Two bows over the brows that meet in a point, a sideburn, high over the ear, round in the neck.
local LINE = Shell.line({
	{ 0, 0.34 },
	{ 10, 0.43 },
	{ 26, 0.52 },
	{ 44, 0.43 },
	{ 57, 0.18 },
	{ 66, -0.08 },
	{ 78, -0.07 },
	{ 92, -0.04 },
	{ 106, -0.12 },
	{ 122, -0.42 },
	{ 150, -0.68 },
	{ 180, -0.72 },
})

-- What one paints on it: cream below, tongues of apricot that lick into it, one soft shade low behind.
local function look(w: any, form: any): any
	local c = w.colours
	local mix = w.Colour.mix
	-- Between cream and apricot lies a clear yellow, not their muddy middle.
	local hue, strong, light = w.Cut.toHsl(c.tip)
	local pale = w.Cut.fromHsl(hue + 9, strong, light + (1 - light) * 0.42)
	local function tongues(a: number, b: number, z: number): number
		local t = Shell.turn(a, z) / 360
		local lean = t * 7 + (b - 0.6) * 0.75 + 0.42
		local high = 0.56
			+ 0.1 * math.sin(t * 6.283 - 0.9)
			+ (0.5 + 0.18 * math.sin(math.floor(lean) % 7 * 2.4)) * Shell.wave(-lean)
		return (high - b) * 0.75
	end
	return {
		form = form,
		colour = function(a, b, z)
			-- Deep where the flame is highest and along its left side.
			local s = Shell.soft((b - 0.62 - 0.12 * (a + z)) / 1.15)
			return mix(pale, c.tip, s)
		end,
		shapes = { { field = tongues, colour = c.hair } },
		shade = function(a, b, z)
			-- A crescent along the lower edge, broadest behind, with one tooth beside each ear.
			local t = Shell.turn(a, z)
			local behind = math.clamp((math.abs(t) - 88) / 40, 0, 1)
			local tooth = math.max(0, 1 - math.abs(math.abs(t) - 116) / 22)
			local side = math.sin(math.rad(t)) * 0.27 -- it climbs on her left, away from the light
			return (-0.6 + 0.2 * behind - side * behind + 1.15 * tooth ^ 1.5 - b) * 0.9
		end,
	}
end

return {
	id = "candle",
	slot = "hair",
	name = "Candle Flame",
	set = "surge",
	tier = 2,
	live = Candle,
	channels = { "hair", "tip" },
	line = { front = 0.8, side = 0.05, shade = 0.05 },
	cap = { back = -0.45, lift = 0.05, cell = 0.3, ink = false },
	back = function(w, hair)
		hair.ring = false
		local form, tongue = flame(w)
		local own = look(w, form)
		local HEAD = w.M.head
		local path, wide = {}, {}
		for i, p in FLAME do
			path[i], wide[i] = HEAD + V(p[1], p[2], p[3]), p[4] * 2
		end
		local chain = hair:Chain({
			name = "flame",
			path = { path[3], path[4], path[5], path[6], path[7] },
			bones = 3,
			stiff = 0.95,
			damp = 0.35,
			heavy = 0.03,
			wind = 0.45,
		})
		-- It burns upwards already: when power lifts all hair it only stirs, or it would fold.
		chain.kind = "tail"
		-- Only the flame moves; the hair on the head stays.
		local bind = w.Bind.mix(w.Bind.bone(w.Figure.INDEX.neck), w.Bind.chain(chain, 0.2), function(x, y, z)
			local a, b, d = x - HEAD.X, y - HEAD.Y, z - HEAD.Z
			return Shell.soft((b - 0.95) / 0.3) * Shell.soft((0.3 - tongue(a, b, d)) / 0.25)
		end)
		own.bind, own.name = bind, "flame"
		w.candle = true
		-- With its own front it is one form down to the brows; behind another one it begins under the crown.
		local alone = w.piece == "candle"
		Shell.put(
			w,
			Shell.make(w, {
				form = form,
				line = if alone
					then LINE
					else function(t)
						local front = Shell.soft((84 - math.abs(t)) / 20)
						return LINE(t) + (0.78 - LINE(t)) * front
					end,
				step = 5,
				back = 9,
				rows = 15,
			}),
			own
		)
		-- The tip.
		local paint = own.colour
		local tip = w.Lock.make({
			path = { path[3], path[4], path[5], path[6], path[7] },
			wide = { wide[3] * 0.84, wide[4] * 1.09, wide[5] * 1.05, wide[6], 0 },
			thick = 1,
			flat = true,
			across = { -1, -0.86, -0.5, 0, 0.5, 0.86, 1 },
			rings = if w.far then 5 else 12,
			colour = w.colours.tip,
		})
		Shell.paint(w, tip, { colour = paint })
		w:Put(tip, {
			name = "tip",
			finish = hair.finish,
			bind = bind,
			home = "neck",
			tones = false,
			thin = if w.far then false else nil,
		})
		-- The wick: a dark hook that curls in at the end.
		local dark = w.Colour.mix(w.colours.tip, 0x1C0A12, 0.86)
		local foot = HEAD + V(0.42, 1.04, 0.0)
		local hook = { { 0, 0 }, { 0.05, 0.2 }, { 0.03, 0.42 }, { -0.08, 0.58 }, { -0.25, 0.6 } }
		for _, p in { { -0.35, 0.5 }, { -0.34, 0.38 }, { -0.24, 0.34 }, { -0.18, 0.42 } } do
			table.insert(hook, p)
		end
		local way = {}
		for i, p in hook do
			way[i] = foot + V(p[1] * 0.98, p[2] * 1.02, p[1] * 0.4)
		end
		w:Spot("wick", "neck", way[4] + V(0, 0.03, 0))
		w:Put(
			w.Lock.make({
				path = way,
				wide = { 0.19, 0.11, 0.092, 0.088, 0.082, 0.076, 0.07 },
				round = 0.05,
				thick = 1,
				flat = true,
				across = { -1, -0.7, 0, 0.7, 1 },
				rings = if w.far then 6 else 20,
				colour = dark,
				out = V(0.4, 0, -1),
			}),
			{
				name = "wick",
				finish = "matt",
				bind = "neck",
				home = "neck",
				sheet = false,
				tones = false,
				line = 0.02,
				thin = if w.far then false else nil,
			}
		)
	end,
	front = function(w, hair)
		hair.ring = false
		if not w.candle then
			-- Before another back: a smooth quiff that dives under the crown.
			local near = w.Head.near
			local function form(a, b, c)
				return near(a, b, c) - 0.19
			end
			local own = look(w, form)
			own.name = "brow"
			Shell.put(
				w,
				Shell.make(
					w,
					{ form = form, line = LINE, from = -88, to = 88, fade = 24, top = 72, step = 5, rows = 6 }
				),
				own
			)
		end
		-- A small lock before each ear.
		for side = -1, 1, 2 do
			hair:Lock({
				name = "side",
				path = {
					{ 56 * side, 24, 0.07 },
					{ 66 * side, 8, 0.07 },
					{ 71 * side, -7, 0.05 },
					{ 68 * side, -21, 0.03 },
				},
				wide = { 0.18, 0.25, 0.19, 0 },
				thick = 0.3,
				strands = false,
				tipMuch = 0,
				rings = 8,
				ring = false,
			})
		end
		Shell.shadow(w, LINE, 0.045)
	end,
}
