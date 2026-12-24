--[[
	Traits: what one sees when one of the nine stuffs does what it does in the ring (shared/Tricks). The same words and the same
	test as Spells: a picture 200 pixels wide, and a stranger names the stuff. me = whose stuff it is.

		Traits.of[stuff] = { long, light, lit, still, use(m, s) }
		Traits.holds[name] = { hold(m, s) }             what stays on somebody in the next beat: wool, wet, drips
]]

local Track = require(script.Parent.Track)
local at, arc = Track.at, Track.arc

local V = Vector3.new
local sin, cos, abs, exp, floor, clamp, max, min, pi =
	math.sin, math.cos, math.abs, math.exp, math.floor, math.clamp, math.max, math.min, math.pi
local UP = Vector3.yAxis

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local WHITE, INK, SKY = Color3.new(1, 1, 1), rgb(0x1A1446), rgb(0x8FD6FF)
local PINK, WOOL = rgb(0xFF7FC4), rgb(0xCDA6FF)
local PAINTS = { rgb(0xFF4B4B), rgb(0x3FA2FF), rgb(0xFFD23B) }

local function eyes(f): Vector3
	return f:Mouth():Lerp(f:Head(), 0.5)
end

local function show(t: number, from: number, full: number, till: number, gone: number): number
	if t <= from or t >= gone then
		return 0
	end
	return at(t, { from, 0, "back", full, 1, "hold", till, 1, "in", gone, 0 })
end

local of: { [string]: any } = {}
local holds: { [string]: any } = {}

-- ─── Ink: out, and it has not noticed: it runs down, and gets up once more ──────────

of.ink = {
	long = 1.4,
	light = {
		wash = 0.7,
		top = rgb(0x4C5FC4),
		high = rgb(0x9FB4F0),
		low = rgb(0xF4ECD8),
		tint = rgb(0xF2F0FF),
		colour = -0.25,
	},
	lit = { 0.08, 0.6, 0.5 },
	still = { 0.62, 0.08 },
	use = function(m, s)
		local f, h, t = s.me, s.me.tall, s.t
		local u = h / 10
		m:Act(f, {
			press = at(
				t,
				{ 0, 1, "in", 0.2, 0.1, "hold", 0.42, 0.1, "back", 0.66, 1.38, 0.84, 0.86, 1, 1.06, 1.15, 1 }
			),
		})
		m:Tint(f, INK, at(t, { 0, 1, 0.08, 0.02, 0.8, 0.02, 1.35, 1 }), SKY)
		-- The puddle, and what jumps up when it falls in and when it gets up.
		m:Sign(s, "p", "splat", f.at, V(0, 0.015, 0.1) * h, V(1.5, 1, 1) * u * show(t, 0.05, 0.25, 1, 1.35), {
			flat = true,
			colour = INK,
		})
		m:Sign(
			s,
			"a",
			"ink",
			f.at,
			Vector3.zero,
			V(1.15, 1.25, 1) * u * show(t, 0.12, 0.24, 0.3, 0.46),
			{ near = 0.4 * h }
		)
		m:Sign(
			s,
			"b",
			"ink",
			f.at,
			V(0, at(t, { 0.72, 0, "in", 1.05, -0.5 }), 0) * h,
			V(1.05, 1.3, 1) * u * show(t, 0.42, 0.58, 1.05, 1.1),
			{ near = 0.45 * h }
		)
		if t > 0.52 and t < 1.2 then
			local blink = if abs(t - 1.04) < 0.05 then 0.12 else 1
			m:Sign(s, "eyes", "eyes", eyes(f), Vector3.zero, V(1, blink, 1) * u * 0.62, { near = 0.5 * h })
		end
		for i = 0, 4 do
			local v = (t - 0.5) / 0.8
			if v > 0 and v < 1 then
				local a = (i / 4 * 2 - 1) * 1.1
				m:Sign(
					s,
					"d" .. i,
					"drop",
					f.at,
					V(sin(a) * 1.05 * v, 1.25 * cos(a * 0.7) * arc(v * 0.9 + 0.05), 0) * h,
					u * 0.5,
					{
						near = 0.4 * h,
						turn = -a,
						colour = rgb(0x5A62C8),
					}
				)
			end
		end
		if m:Past(s, 0.12) or m:Past(s, 0.5) then
			m:Sound("splash", f.at, if t < 0.3 then 0.9 else 1.2, 0.7)
		end
		if m:Past(s, 0) then
			m:_hold("drips", f, f, 1)
		end
	end,
}
holds.drips = {
	hold = function(m, s)
		local f, h = s.me, s.me.tall
		m:Act(f, { press = 0.93 + 0.05 * sin(s.t * 13) })
		m:Tint(f, INK, 0.7, SKY)
		m:Sign(
			s,
			"p",
			"splat",
			f.at,
			V(0, 0.015, 0.1) * h,
			V(1.2, 1, 1) * h / 10,
			{ flat = true, colour = INK }
		)
		for i = 0, 2 do
			local v = (s.t * 1.2 + i * 0.37) % 1
			m:Sign(s, "d" .. i, "drop", f.at, V((i - 1) * 0.26, 0.7 - 0.7 * v * v, 0) * h, h / 10 * 0.36, {
				near = 0.45 * h,
				colour = rgb(0x5A62C8),
			})
		end
	end,
}

-- ─── Jelly: the whole body wobbles, and it is still there ───────────────────────────

of.jelly = {
	long = 1.45,
	light = {
		wash = 0.55,
		top = rgb(0xE84FA8),
		high = rgb(0xFF9FCB),
		low = rgb(0xFFE7B8),
		tint = rgb(0xFFEAF4),
	},
	lit = { 0.06, 0.6, 0.6 },
	still = { 0.07, 0.08 },
	use = function(m, s)
		local f, h, t = s.me, s.me.tall, s.t
		local u = h / 10
		local ring = exp(-t * 2.3)
		local swing = sin(t * 19 + 1.2)
		m:Act(f, {
			press = clamp(1 - 0.52 * swing * ring, 0.4, 1.7),
			lean = 0.24 * sin(t * 15) * ring,
			lift = 0.1 * max(0, -swing) * ring,
		})
		m:Tint(f, PINK, 0.52 + 0.48 * (1 - ring), rgb(0xFF3FA0))
		-- What it wobbles against: arcs on both sides, as one draws it.
		for i = 0, 1 do
			for _, way in { -1, 1 } do
				local out = 0.62 + 0.24 * i + 0.09 * swing * way
				m:Sign(
					s,
					"w" .. i .. way,
					"wave",
					f.at,
					V(way * out, 0.52, 0) * h,
					V(1, 1.15, 1) * u * (0.85 + 0.25 * i),
					{
						near = 0.3 * h,
						turn = if way < 0 then pi else 0,
						colour = PINK,
						see = clamp(1 - ring * 1.7, 0, 1),
					}
				)
			end
		end
		m:Sign(s, "sp", "splash", f.at, Vector3.zero, V(1.15, 1.2, 1) * u * show(t, 0, 0.1, 0.24, 0.44), {
			near = -0.35 * h,
			colour = PINK,
		})
		for i = 0, 5 do
			local v = (t - 0.02) / (0.7 + 0.06 * i)
			if v > 0 and v < 1 then
				local a = (i / 5 * 2 - 1) * 1.2
				m:Sign(
					s,
					"d" .. i,
					"drop",
					f.at,
					V(sin(a) * 1.15 * v, 0.3 + 1.1 * cos(a * 0.7) * arc(v * 0.85 + 0.1), 0) * h,
					u * 0.55,
					{
						near = 0.4 * h,
						turn = -a * (1 - 2 * v),
						colour = PINK,
					}
				)
			end
		end
		if m:Past(s, 0) or m:Past(s, 0.33) then
			m:Sound("bounce", f.at, 0.7 + t * 0.4, 1 - t)
		end
	end,
}

-- ─── Clay: rolled out flat, and it could not care less ──────────────────────────────

local LUMP = rgb(0xFFFFFF)
of.clay = {
	long = 1.4,
	light = {
		wash = 0.5,
		top = rgb(0x6FA7C9),
		high = rgb(0xF0B98A),
		low = rgb(0xFFE4C4),
		tint = rgb(0xFFF0E0),
	},
	lit = { 0.08, 0.6, 0.5 },
	still = { 0.24, 0.08 },
	use = function(m, s)
		local f, h, t = s.me, s.me.tall, s.t
		local u = h / 10
		local flat = at(t, {
			0.05,
			1,
			"in",
			0.2,
			0.16,
			"hold",
			0.74,
			0.16,
			"back",
			0.92,
			1.28,
			1.05,
			0.92,
			1.18,
			1.04,
			1.28,
			1,
		})
		m:Act(f, { press = flat })
		if t < 0.6 then
			-- From above, once to and fro, and away again.
			local x = at(t, { 0.12, 0, 0.26, -0.26, 0.42, 0.26, 0.5, 0.1 })
			local y = at(t, { 0, 1.2, "in", 0.14, 0.42, "hold", 0.42, 0.42, "out", 0.6, 1.7 })
			m:Sign(s, "pin", "pin", f.at, V(x, y, 0) * h, 0.98 * u, {
				near = 0.45 * h,
				turn = 0.05 * sin(t * 30),
				see = clamp((t - 0.5) * 10, 0, 1),
			})
		end
		for i = 0, 6 do
			local v = (t - 0.14) / (0.65 + 0.07 * (i % 3))
			if v > 0 and v < 1 then
				local a = (i / 6 * 2 - 1) * 1.3
				m:Sign(
					s,
					"l" .. i,
					"lump",
					f.at,
					V(sin(a) * 1.25 * v, 0.15 + 0.75 * cos(a * 0.8) * arc(v), 0) * h,
					u * (0.6 + 0.25 * (i % 2)),
					{
						near = 0.5 * h,
						turn = v * 5,
						colour = LUMP,
					}
				)
			end
		end
		if m:Past(s, 0.16) then
			m:Shake(0.3)
			m:Sound("thud", f.at, 1.3, 0.8)
		elseif m:Past(s, 0.76) then
			m:Sound("pop", f.at, 0.8)
		end
	end,
}

-- ─── Plush: whoever it hits is tangled in its wool ──────────────────────────────────

local function wound(m, s, f, rounds: number, tight: number)
	local h = f.tall
	for i = 0, rounds - 1 do
		m:Loop(
			s,
			"l" .. i,
			f.at + UP * h * (0.26 + 0.17 * i),
			h * (0.5 + 0.02 * (i % 2)) * tight,
			WOOL,
			0.2 * sin(i * 2.3),
			0.24 * cos(i * 1.7 + 0.5),
			s.t * 4 * (1 - tight) + i,
			1.35
		)
	end
end

of.plush = {
	long = 1.4,
	light = {
		wash = 0.5,
		top = rgb(0xB48AE0),
		high = rgb(0xFFCFE0),
		low = rgb(0xFFF3DC),
		tint = rgb(0xFFF4EC),
	},
	lit = { 0.08, 0.6, 0.6 },
	still = { 0.3, 0.08 },
	use = function(m, s)
		local me, f, t = s.me, s.it, s.t
		local h = f.tall
		local u = h / 10
		-- The ball runs round it, and it is wound up.
		local v = clamp(t / 0.55, 0, 1)
		local a = v * 4 * pi + pi
		local ball = V(cos(a) * 0.78, 0.2 + 0.5 * v, 0) * h
		if t > 0.55 then -- then it dangles
			local fall = clamp((t - 0.55) / 0.3, 0, 1)
			ball = V(
				0.78,
				0.7 - 0.52 * fall * fall + 0.05 * abs(sin((t - 0.85) * 9)) * exp(-(t - 0.55) * 3),
				0
			) * h
		end
		m:Sign(
			s,
			"ball",
			"yarn",
			f.at,
			ball,
			0.68 * u,
			{ colour = WOOL, near = (0.15 + 0.5 * -sin(a)) * h, turn = -a * 1.4 }
		)
		wound(m, s, f, min(4, floor(t / 0.13) + 1), at(t, { 0, 1.25, "out", 0.5, 0.96 }))
		local paw = me.at + V(0.2, 0.45, 0) * me.tall
		local belly = f.at + V(-0.42, 0.45, 0) * h
		m:Rope(
			s,
			"r",
			{ paw, m:As(belly, paw):Lerp(paw, 0.5) - UP * 0.12 * me.tall * (1 - v), belly },
			0.035 * h,
			WOOL
		)
		m:Act(f, {
			press = at(t, { 0, 1, 0.5, 0.9, "back", 0.62, 1.14, 1.4, 1.04 }) + 0.025 * sin(t * 37),
			lean = 0.12 * sin(t * 17) * (1 - 0.5 * v),
			spin = 0.3 * sin(t * 17),
		})
		if m:Past(s, 0) then
			m:_hold("wool", f, me, 1)
		elseif m:Past(s, 0.1) then
			m:Burst("feathers", f.at + UP * h * 0.6, h / 9, WOOL)
		end
	end,
}
holds.wool = {
	hold = function(m, s)
		local f, by = s.me, s.it
		wound(m, s, f, 3, 0.96)
		local h = f.tall
		m:Sign(
			s,
			"ball",
			"yarn",
			f.at,
			V(0.74, 0.18, 0) * h,
			0.6 * h / 10,
			{ colour = WOOL, near = 0.4 * h, turn = 0.2 * sin(s.t * 2) }
		)
		local a, b = by.at + UP * 0.45 * by.tall, f.at + V(-0.4, 0.45, 0) * h
		m:Rope(s, "r", { a, m:As(b, a):Lerp(a, 0.5) - UP * 0.14 * by.tall, b }, 0.03 * h, WOOL)
		m:Act(f, { lean = 0.05 * sin(s.t * 6) })
	end,
}

-- ─── Foil: a mirror. What came at it goes elsewhere ─────────────────────────────────

of.foil = {
	long = 1.1,
	light = {
		wash = 0.7,
		top = rgb(0x26459C),
		high = rgb(0x7FA6E8),
		low = rgb(0xEAF4FF),
		tint = rgb(0xECF4FF),
		bright = 1.4,
	},
	lit = { 0.05, 0.45, 0.45 },
	still = { 0.12, 0.1 },
	use = function(m, s)
		local f, h, t = s.me, s.me.tall, s.t
		local u = h / 10
		if t < 0.7 then
			m:Tint(f, WHITE, if t < 0.12 then 0.12 else at(t, { 0.12, 0.3, 0.7, 1 }), rgb(0xBFE0FF))
		end
		m:Sign(s, "rays", "rays", f.at, V(-0.1, 0.62, 0) * h, 0.95 * u, {
			near = -0.5 * h,
			see = at(t, { 0.03, 1, 0.08, 0.3, 0.3, 0.45, 0.55, 1 }),
			colour = rgb(0xDCEBFF),
		})
		m:Sign(
			s,
			"g",
			"glint",
			f.at,
			V(-0.24, 0.84, 0) * h,
			V(0.95, 1.1, 1) * u * show(t, 0.02, 0.13, 0.3, 0.55),
			{
				near = 0.5 * h,
				turn = t * 1.1,
			}
		)
		for i = 0, 3 do
			local glint = show(t, 0.16 + i * 0.09, 0.28 + i * 0.09, 0.45 + i * 0.09, 0.62 + i * 0.09)
			m:Sign(
				s,
				"s" .. i,
				"glint",
				f.at,
				V(0.5 * cos(i * 2.2 + 0.4), 0.5 + 0.42 * sin(i * 2.2 + 0.4), 0) * h,
				0.42 * u * glint,
				{
					near = 0.45 * h,
					turn = 0.3 * i,
				}
			)
		end
		-- Light runs over it, from one end to the other.
		for i = 0, 1 do
			local v = (t - 0.18 - i * 0.16) / 0.34
			if v > 0 and v < 1 then
				m:Sign(
					s,
					"b" .. i,
					"sheen",
					f.at,
					V(-0.55 + 1.1 * v, 0.5, 0) * h,
					0.8 * u,
					{ near = 0.4 * h, see = 0.25 + 0.7 * abs(v * 2 - 1) }
				)
			end
		end
		m:Act(
			f,
			{ press = at(t, { 0, 1, "out", 0.1, 1.18, 0.3, 0.92, 0.5, 1 }), lean = -0.12 * arc(t / 0.5) }
		)
		if m:Past(s, 0.02) then
			m:Sound("ring.star", f.at, 1.8, 0.8) -- ping
		end
	end,
}

-- ─── Paint: whoever it hits is full of it, and slips ────────────────────────────────

of.paint = {
	long = 1.45,
	light = {
		wash = 0.45,
		top = rgb(0x45A7F0),
		high = rgb(0xBDE6FF),
		low = rgb(0xFFF1C9),
		tint = rgb(0xFFFBF0),
		colour = 0.2,
	},
	lit = { 0.08, 0.5, 0.5 },
	still = { 0.18, 0.08 },
	use = function(m, s)
		local f, h, t = s.it, s.it.tall, s.t
		local u = h / 10
		local rows = { { -0.3, 0.5, 0.66, 0 }, { 0.26, 0.62, 0.72, 0.06 }, { 0.02, 0.24, 0.62, 0.12 } }
		local slide = at(t, { 0.7, 0, "in", 1.4, 0.3 })
		local skid = at(t, { 0.1, 0, "out", 0.5, 0.2, 1, 0.12, 1.4, 0 })
		for i, row in rows do
			m:Sign(
				s,
				"s" .. i,
				"splat",
				f.at,
				V(row[1] + skid, row[2] - slide, 0) * h,
				row[3] * u * at(t - row[4], { 0, 0, "back", 0.12, 1 }),
				{
					near = (0.42 + 0.03 * i) * h,
					turn = 0.25 * (i - 2),
					colour = PAINTS[i],
					see = clamp((t - 1) * 2.4, 0, 1),
				}
			)
		end
		for i = 0, 5 do
			local v = (t - 0.04 * i) / 0.75
			if v > 0 and v < 1 then
				local a = (i / 5 * 2 - 1) * 1.35
				m:Sign(
					s,
					"d" .. i,
					"drop",
					f.at,
					V(sin(a) * 1.3 * v, 0.45 + 0.85 * cos(a * 0.7) * arc(v * 0.8 + 0.1), 0) * h,
					u * 0.5,
					{
						near = 0.5 * h,
						turn = -a,
						colour = PAINTS[i % 3 + 1],
					}
				)
			end
		end
		m:Act(f, {
			x = skid,
			lean = at(t, { 0.1, 0, "out", 0.4, 0.42, 0.62, -0.22, 0.84, 0.14, 1.05, 0 }),
			press = at(t, { 0, 1, "out", 0.08, 0.8, 0.3, 1.08, 0.5, 1 }),
		})
		if m:Past(s, 0) then
			m:_hold("wet", f, s.me, 1)
			f:Act("fall", 0.8)
		end
		for i = 1, 3 do
			if m:Past(s, rows[i][4] + 0.02) then
				m:Sound("splat", f.at, 0.9 + 0.2 * i, 0.7)
			end
		end
	end,
}
-- Whatever it becomes, one sees the prints.
holds.wet = {
	hold = function(m, s)
		local f, h = s.me, s.me.tall
		for i = 0, 4 do
			local a = i * 1.3 + 0.4
			m:Sign(
				s,
				"p" .. i,
				"splat",
				f.at,
				V(cos(a) * (0.42 + 0.09 * i), 0.015 + 0.002 * i, 0.12 + sin(a) * 0.3) * h,
				h / 10 * 0.3 * min(1, s.t * 6 - i * 0.5),
				{
					flat = true,
					turn = a,
					colour = PAINTS[i % 3 + 1],
				}
			)
		end
		m:Act(f, { lean = 0.07 * sin(s.t * 9) })
	end,
}

-- ─── Film: grey, whirr, all of it backwards ─────────────────────────────────────────

of.film = {
	long = 1.35,
	light = {
		wash = 0.75,
		top = rgb(0x55504A),
		high = rgb(0xA79F90),
		low = rgb(0xE9DFC8),
		tint = rgb(0xFFF1D6),
		colour = -1,
		contrast = 0.22,
		grain = 0.5,
		vignette = 0.6,
	},
	lit = { 0.03, 0.85, 0.3 },
	still = { 0.1, 0.06 },
	use = function(m, s)
		local f, h, t = s.me, s.me.tall, s.t
		local u = h / 10
		local see = max(at(t, { 0, 1, 0.08, 0 }), clamp((t - 1.05) * 4, 0, 1))
		-- The film runs through behind it, to the left: back.
		m:Sign(s, "a", "film", f.at, V(0.35 - (t * 1.6) % 1.52, 0.55, 0) * h, V(1.25, 1.35, 1) * u, {
			near = -0.45 * h,
			see = see,
			turn = 0.07,
		})
		if t % 0.36 < 0.25 then
			m:Sign(s, "b", "back", f.at, V(0.02, 1.32, 0) * h, 0.72 * u, { near = 0.3 * h, see = see })
		end
		-- It goes back to where it came from, picture by picture.
		local step = floor(t * 12) / 12
		m:Act(f, {
			x = at(step, { 0, 0.18, 0.7, -0.14, 1.1, 0 }),
			lean = 0.12 * sin(step * 21) * (1 - min(1, t)),
			press = 1 + 0.07 * sin(step * 40) * (1 - min(1, t)),
		})
		if m:Past(s, 0) then
			m:Sound("whoosh", f.at, 1.9)
		end
	end,
}

-- ─── Fluff: a puff, and suddenly it is there ────────────────────────────────────────

of.fluff = {
	long = 1.6,
	light = {
		wash = 0.5,
		top = rgb(0x6FA8F0),
		high = rgb(0xC9DEFF),
		low = rgb(0xFFF6E6),
		tint = rgb(0xF8FAFF),
	},
	lit = { 0.08, 0.6, 0.7 },
	still = { 0.09, 0.07 },
	use = function(m, s)
		local f, h, t = s.me, s.me.tall, s.t
		local u = h / 10
		if t < 0.34 then
			m:Sign(
				s,
				"f",
				"fluff",
				f.at,
				V(0, 0.52, 0) * h,
				u * at(t, { 0, 0.5, "back", 0.12, 1.12, 0.34, 1.3 }),
				{
					near = 0.5 * h,
					see = clamp((t - 0.16) * 6, 0, 1),
					turn = t,
				}
			)
		end
		for i = 0, 6 do -- it comes apart into smaller ones ...
			local v = clamp((t - 0.12) / 0.75, 0, 1)
			if v > 0 and v < 1 then
				local a = i / 7 * 2 * pi + 0.3
				m:Sign(
					s,
					"p" .. i,
					"fluff",
					f.at,
					V(cos(a) * (0.35 + 0.7 * v), 0.52 + sin(a) * (0.35 + 0.5 * v), 0) * h,
					u * 0.42 * (1 - 0.6 * v),
					{
						near = 0.45 * h,
						see = v * v,
					}
				)
			end
		end
		for i = 0, 7 do -- ... and into seeds, and the wind has them
			local v = clamp((t - 0.14 - 0.03 * i) / 1.3, 0, 1)
			if v > 0 and v < 1 then
				local a = i / 8 * 2 * pi
				m:Sign(
					s,
					"s" .. i,
					"seed",
					f.at,
					V(
						cos(a) * (0.4 + 0.65 * v) + 0.35 * v * v,
						0.6 + sin(a) * 0.45 + 0.65 * v + 0.05 * sin(t * 5 + i),
						0
					) * h,
					u * (0.6 + 0.12 * (i % 3)),
					{
						near = (0.1 + 0.4 * (i % 2)) * h,
						turn = 0.3 * sin(t * 3 + i * 2) - 0.2,
						see = clamp(v * 3 - 2, 0, 1),
					}
				)
			end
		end
		m:Act(f, {
			press = at(t, { 0, 0.4, 0.12, 0.6, "back", 0.36, 1.24, 0.54, 0.92, 0.7, 1 }),
			lift = 0.12 * arc((t - 0.12) / 0.5),
		})
		if m:Past(s, 0.1) then
			m:Burst("poof", f.at + UP * h * 0.5, h / 7, WHITE)
		end
	end,
}

-- ─── Moon: the moon comes up behind it, everything is light, and a star falls off ───

of.moon = {
	long = 1.45,
	light = {
		wash = 1,
		top = rgb(0x0C1240),
		high = rgb(0x27348C),
		low = rgb(0x7F8DE0),
		ground = rgb(0x2C3678),
		tint = rgb(0xE2E8FF),
		air = rgb(0x5461B8),
		bright = 0.8,
		shade = rgb(0x8C96D8),
		sunGlow = 0,
		sunSize = 0,
		stars = 1,
	},
	lit = { 0.1, 0.75, 0.5 },
	still = { 0.3, 0.08 },
	use = function(m, s)
		local f, h, t = s.me, s.me.tall, s.t
		local u = h / 10
		m:Sign(
			s,
			"m",
			"moon",
			f.at,
			V(0.1, at(t, { 0, 0.1, "out", 0.4, 0.78, 1.2, 0.86, "in", 1.65, 0.3 }), 0) * h,
			1.02 * u,
			{
				near = -0.55 * h,
				see = max(at(t, { 0, 1, 0.12, 0 }), clamp((t - 1.1) * 3, 0, 1)),
				turn = -0.12,
			}
		)
		m:Act(f, {
			lift = at(t, { 0, 0, "out", 0.6, 0.4, 1, 0.42, 1.4, 0 }),
			lean = at(t, { 0, 0, 0.7, 0.3, 1.4, 0 }),
			press = 1 + 0.05 * sin(t * 4),
		})
		for i = 0, 6 do
			local a = i / 7 * 2 * pi + 0.35 + 0.12 * t
			local r = 1.18 + 0.12 * sin(i * 2.6)
			m:Sign(
				s,
				"s" .. i,
				"star",
				f.at,
				V(0.1 + cos(a) * r, 0.78 + sin(a) * r * 0.85, 0) * h,
				u * 0.34 * (1 + 0.25 * sin(t * 9 + i * 2)) * show(t, 0.06 * i, 0.06 * i + 0.16, 1.2, 1.5),
				{
					near = -0.4 * h,
					turn = 0.3 * i,
					colour = rgb(0xDDE6FF),
				}
			)
		end
		local v = clamp((t - 0.35) / 0.95, 0, 1)
		if v > 0 and v < 1 then -- the one that falls off, very slowly
			m:Sign(
				s,
				"off",
				"star",
				f.at,
				V(-0.25 - 0.55 * v, 1.25 - 0.1 * v - 0.95 * v * v, 0) * h,
				u * 0.6,
				{
					near = 0.45 * h,
					turn = -v * 3,
					see = clamp(v * 4 - 3, 0, 1),
					colour = rgb(0xFF6FA8),
				}
			)
		end
		if m:Past(s, 0.02) then
			m:Sound("ring.star", f.at, 0.7, 0.6)
			f:Act("fly", 1.4)
		end
	end,
}

return { of = of, holds = holds }
