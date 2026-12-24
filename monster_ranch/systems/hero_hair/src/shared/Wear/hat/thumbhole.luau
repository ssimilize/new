--!native
--[[
	Thumb Hole: a palette, worn aslant. Six fat dabs of paint lie on it, two have run over the edge, and a tuft of her own hair has
	found the hole for the thumb. When she lands, everything on it wobbles. Page: design/hero/lands/painted.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Small = require(Build.Small)
local Clay = require(Systems.HeroWear.Build.Clay)
local Paint = require(Systems.HeroWear.Build.Paint)
local V = Vector3.new
local rad, sin, cos, sqrt, abs, max = math.rad, math.sin, math.cos, math.sqrt, math.abs, math.max

-- It lies on the left half of her head and leans back, as a painter wears a cap: whoever rides behind her sees all that is on it, and
-- a tail of hair passes by its bay. (Laid the other way it was a hoop from everywhere.)
local UP = V(-0.5, 0.76, 0.42).Unit
local OUT = -UP:Cross(V(0, 0, 1)).Unit
local AT = UP * 1.26 + OUT * 0.14
-- In its own space: Y away from the head, X to her outside and down, -Z back and down.
local FRAME = CFrame.fromMatrix(AT, OUT, UP)

-- Its outline, seen from above: a bean, the bay at the inner side.
local OUTLINE = {
	{ 0.02, -0.97 },
	{ 0.51, -0.86 },
	{ 0.79, -0.39 },
	{ 0.81, 0.16 },
	{ 0.58, 0.67 },
	{ 0.12, 0.93 },
	{ -0.39, 0.81 },
	{ -0.58, 0.42 },
	{ -0.42, 0.07 },
	{ -0.58, -0.32 },
	{ -0.42, -0.79 },
}
local HOLE, WIDE = { -0.14, 0.5 }, 0.19 -- where the thumb goes, how large
local DABS = {
	-- x, z, how large, which: along the outer edge from the back to the front
	{ -0.18, -0.62, 0.2, 5 },
	{ 0.27, -0.6, 0.23, 1 },
	{ 0.55, -0.24, 0.25, 2 },
	{ 0.54, 0.26, 0.24, 3 },
	{ 0.24, 0.62, 0.2, 4 },
	{ 0.02, -0.16, 0.18, 6 },
}

return {
	id = "thumbhole",
	slot = "hat",
	name = "Thumb Hole",
	set = "nearlydone",
	tier = 4,
	channels = { "hair", "glow", "main", "second", "accent" },
	make = function(w)
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local act = Act.new(w, {
			{ "hat", AT, Act.loose({ much = 0.8 }) },
			{
				"wobble",
				AT,
				function(s, own)
					local y = Act.spring(own, "y", math.clamp(-s.jolt.Y * 0.0012, -0.05, 0.05), 15, 0.1, s.dt)
					return CFrame.new(UP * y)
				end,
				"hat",
			},
		})
		local wood = mix(c.hair, c.glow, 0.62)
		local function put(shape: any, name: string, place: CFrame, more: any?)
			local at = FRAME * place
			local own = Small.at(w, at.Position, at.Rotation)
			own.name, own.far, own.bind, own.thin, own.line = name, true, act.hat, false, 0.034
			for k, v in more or {} do
				own[k] = v
			end
			w:Put(shape, own)
		end

		-- ── The board ──
		local outline = Small.smooth(OUTLINE, if far then 1 else 3)
		local board = Small.slab(
			w,
			outline,
			{ thick = 0.1, rim = 0.1, side = mix(wood, w.ink, 0.3), border = wood, face = wood }
		)
		-- (A slab looks to -Z: laid down, its face up.)
		local LAID = CFrame.Angles(rad(-90), 0, 0)
		if not far then
			local function hole(grow: number): any
				return function(x: number, y: number): number
					return WIDE + grow - sqrt((x - HOLE[1]) ^ 2 + (y + HOLE[2]) ^ 2)
				end
			end
			-- The grain of the wood, and what older pictures have left on it.
			w.Cut.split(board, function(x, y)
				local d = (x * 0.35 + y + 0.05 * sin(x * 7 + y * 2)) / 0.16
				return 0.007 - abs(d - math.floor(d + 0.5)) * 0.16
			end, mix(wood, c.hair, 0.45))
			for _, one in
				{
					{ -0.12, 0.18, 0.13, c.accent },
					{ 0.3, 0.02, 0.12, c.main },
					{ -0.3, 0.42, 0.1, c.second },
				}
			do
				w.Cut.split(board, function(x, y)
					local u, v = (x - one[1]) + (y - one[2]) * 0.6, (y - one[2]) - (x - one[1]) * 0.6
					return one[3] * 0.45 - sqrt((u * 0.42) ^ 2 + v * v) + 0.012 * sin(u * 60)
				end, mix(wood, one[4], 0.55))
			end
			w.Cut.split(board, hole(0.028), mix(wood, w.ink, 0.55))
			w.Cut.split(board, hole(0), mix(c.hair, w.ink, 0.5))
		end
		put(board, "board", LAID, { finish = "satin" })

		-- ── The dabs: a round heap with a tip, as it falls from the tube ──
		local COLOURS = {
			0xFFFFFF,
			c.second,
			c.accent,
			c.main,
			Paint.mix(w, c.accent, c.main, 0.5),
			Paint.mix(w, c.second, c.accent, 0.5),
		}
		for i, one in DABS do
			local r, colour = one[3], COLOURS[one[4]]
			local turn = i * 1.9
			local lean = V(sin(turn), 0, cos(turn)) * r * 0.3
			local heap = w.Loft.make({
				{ 0.0, r * 0.92, nil, nil, 0, 0 },
				{ r * 0.26, r * 1.06, nil, nil, 0, 0 },
				{ r * 0.62, r * 0.8, nil, nil, lean.X * 0.2, lean.Z * 0.2 },
				{ r * 0.86, r * 0.42, nil, nil, lean.X * 0.7, lean.Z * 0.7 },
				{ r * 1.12, r * 0.12, nil, nil, lean.X * 1.6, lean.Z * 1.6 },
			}, { sides = if far then 6 else 11, crisp = 180, colour = colour, bottom = false })
			Paint.shine(w, heap, colour, FRAME.Rotation)
			put(heap, "dab", CFrame.new(one[1], 0.04, one[2]), {
				bind = act.wobble,
				line = 0.026,
				tones = false,
			})
		end

		-- ── Two of them were too much: they run over the edge and hang ──
		for _, one in
			{
				{ V(0.6, 0.1, 0.2), V(0.84, 0.03, 0.24), c.accent, 0.66 },
				{ V(0.56, 0.1, -0.34), V(0.76, 0.03, -0.5), c.second, 0.44 },
			}
		do
			local a, b, colour, long = one[1], one[2], one[3], one[4]
			local down = FRAME.Rotation:Inverse() * V(0, -1, 0)
			local path = {
				a,
				a:Lerp(b, 0.6) + V(0, 0.03, 0),
				b,
				b + down * long * 0.45,
				b + down * long * 0.85,
				b + down * long,
			}
			local tongue = Clay.roll(w, w.Lock.along(w.Lock.soft(path, 4), if far then 4 else 9), function(t)
				-- Broad on the board, thin where it falls, heavy at its end.
				return if t < 0.3 then 0.12 elseif t < 0.8 then 0.085 else 0.12 - 0.35 * max(t - 0.93, 0)
			end, { colour = colour, uneven = 0, sides = 8, ink = 6, ends = 0.8 })
			Paint.shine(w, tongue, colour, FRAME.Rotation)
			put(tongue, "run", CFrame.identity, { line = 0.026, tones = false })
		end

		-- ── Who has found the hole ──
		if far then
			return
		end
		local shade = mix(c.hair, w.ink, 0.35)
		for i, one in { { 0.0, 0.5, 0.02 }, { 0.14, 0.36, 0.06 }, { -0.12, 0.4, -0.05 } } do
			local x, high, z = one[1], one[2], one[3]
			local foot = V(HOLE[1], -0.04, HOLE[2])
			local lock = Clay.roll(w, {
				foot + V(x * 0.3, 0, z),
				foot + V(x * 0.6, high * 0.45, z * 1.4),
				foot + V(x * 1.2, high * 0.85, z * 2),
				foot + V(x * 2.2 + 0.05, high * 1.1, z * 2.6),
			}, function(t)
				return 0.09 * cos(t * 1.45) + 0.004
			end, {
				colour = if i == 1 then c.hair else mix(c.hair, shade, 0.4),
				uneven = 0,
				sides = 6,
				ink = 4,
				ends = 0.8,
			})
			put(lock, "tuft", CFrame.identity, { bind = act.wobble, line = 0.024 })
		end
	end,
}
