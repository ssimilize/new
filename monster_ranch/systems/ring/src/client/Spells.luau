--[[
	Spells: how each of the twelve powers looks in the ring, one row each. Magic plays them and has the words they are written in:

		m:Sign(s, key, "bolt", base, offset, size, { near, turn, flat, see, colour })
		                a drawing of shared/Kit/Signs. base = a place in the picture, offset = from there, in studs; size 1 = its
		                ten studs are ten studs (number or Vector3); near = so many studs nearer to the lens, and it looks just
		                as large and stands where it stood; turn = radians in the picture; flat = it lies on the ground
		m:Act(fighter, { lift, x, lean, spin, press })      its body does this now: shares of its height, radians
		m:Tint(fighter, colour, see, line?)                 its whole body has this colour now; see = 1 is not at all
		m:Up(fighter, lift) -> lift                         so high it goes without leaving the picture (Act does it by itself)
		m:Room(fighter)                                     how much of its height is free above it: 0 for a hill
		m:As(point, like)                                   looks as if it were at point, and is as near as `like`
		m:Double(s, fighter) -> model                       it stands there twice; m:PutDouble places it
		m:Past(s, t)                                        true in the one frame in which it is that old

	A row: long = seconds after the hit; light = what the light of the world becomes, lit = { in, stays, out } in seconds;
	still = { when, how long } the picture holds its breath; on = "it" who is held in the next beat; beats = how long;
	ready(m, s)  round its body from the tap until the clash      use(m, s)  from the hit on      hold(m, s)  who is held
	s = { me, it, t, won, slid, pulls }.

	The test for a row: a picture 200 pixels wide, and a stranger says its name. So each has ONE drawing as large as a third of
	the picture, both bodies do something no other power does to them, and no two have the same light.
]]

local Track = require(script.Parent.Track)
local at, arc = Track.at, Track.arc

local V = Vector3.new
local sin, cos, abs, exp, floor, clamp, min, max, pi =
	math.sin, math.cos, math.abs, math.exp, math.floor, math.clamp, math.min, math.max, math.pi
local UP = Vector3.yAxis

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

local WHITE, INK, CREAM = Color3.new(1, 1, 1), rgb(0x140B28), rgb(0xFFF2D0)

-- Where the eyes are, more or less, whatever it has become.
local function eyes(f): Vector3
	return f:Mouth():Lerp(f:Head(), 0.5)
end

-- Something comes with a little too much, stays, and goes.
local function show(t: number, from: number, full: number, till: number, gone: number): number
	if t <= from or t >= gone then
		return 0
	end
	return at(t, { from, 0, "back", full, 1, "hold", till, 1, "in", gone, 0 })
end

local Spells: { [string]: any } = {}

-- ─── Bolt: night falls, a bolt as thick as a leg, and somebody is black ─────────────

Spells.bolt = {
	on = "it",
	long = 1.45,
	light = {
		wash = 1,
		top = rgb(0x0B0828),
		high = rgb(0x1E1656),
		low = rgb(0x44339A),
		ground = rgb(0x2A2458),
		air = rgb(0x3B2F86),
		bright = 0.5,
		shade = rgb(0x5D5AA6),
		indoor = rgb(0x4A4788),
		exposure = -0.3,
		sunGlow = 0,
		sunSize = 0,
	},
	lit = { 0.04, 0.55, 0.5 },
	still = { 0.09, 0.1 },
	-- Its own small storm: it crackles from all sides.
	ready = function(m, s)
		local f, h = s.me, s.me.tall
		local n = floor(s.t / 0.13)
		for i = 0, 2 do
			local a = n * 2.4 + i * 2.1
			local side = if i == 2 then 0.12 * sin(n * 5) else (i * 2 - 1) * (0.42 + 0.1 * sin(a))
			m:Sign(
				s,
				"a" .. i,
				"bolt",
				f.at,
				V(side, 0.45 + 0.3 * sin(a * 1.7), 0) * h,
				0.0022 * h * (8 + 2 * sin(a)),
				{
					near = (if i == 2 then 0.5 else 0.2) * h,
					turn = sin(a * 3) * 0.7,
				}
			)
		end
		m:Act(f, { press = 1.04 + 0.03 * sin(s.t * 47) })
		m:Tint(f, rgb(0xFFF27A), 0.72 + 0.2 * sin(s.t * 23), rgb(0xFFD21F))
	end,
	use = function(m, s)
		local f, h, t = s.it, s.it.tall, s.t
		local u = h / 10
		-- From the upper edge of the picture into its belly, before all of it: one must see where it hits.
		if t < 0.42 then
			local jump = floor(t / 0.075) % 2 * 2 - 1
			local wide = at(t, { 0, 0.5, "out", 0.05, 1.3, 0.24, 1.05, "in", 0.42, 0.05 })
			m:Sign(s, "bolt", "bolt", f.at, V(0.16, 0.42, 0) * h, V(wide, 1.12, 1) * u, {
				near = 0.5 * h,
				turn = -0.2 + 0.045 * jump,
			})
		end
		m:Sign(s, "burst", "burst", f.at, V(0.16, 0.4, 0) * h, 0.5 * u * show(t, 0.04, 0.12, 0.22, 0.38), {
			near = 0.42 * h,
			turn = t * 1.5,
			colour = rgb(0xFFE64A),
		})
		-- For a moment it is white, then there is only its shadow, and two eyes in it that blink.
		if t > 0.03 and t < 0.12 then
			m:Tint(f, WHITE, 0.05, rgb(0xFFE64A))
		elseif t >= 0.12 then
			m:Tint(f, INK, at(t, { 0.12, 0.04, 0.8, 0.12, 1.4, 1 }), rgb(0xFFD21F))
			if t < 1.05 then
				local blink = if abs(t - 0.5) < 0.04
						or abs(t - 0.66) < 0.04
						or abs(t - 0.95) < 0.05
					then 0.12
					else 1
				m:Sign(
					s,
					"eyes",
					"eyes",
					eyes(f),
					Vector3.zero,
					V(1, blink, 1) * u * 0.62,
					{ near = 0.45 * h }
				)
			end
		end
		m:Act(f, {
			press = at(t, { 0.02, 1, "out", 0.07, 1.3, 0.68, 1.2, 0.82, 0.76, 0.98, 1.1, 1.12, 1 })
				+ (if t < 0.68 then 0.03 * sin(t * 71) else 0),
			x = if t < 0.68 then 0.012 * sin(t * 97) else 0,
		})
		for i = 0, 2 do -- it still smokes
			local v = (t - 0.3 - i * 0.2) / 0.62
			if v > 0 and v < 1 then
				m:Sign(
					s,
					"smoke" .. i,
					"smoke",
					f.at,
					V(0.12 * sin(i * 2.5 + v * 3) + (i - 1) * 0.24, 0.9 + 0.34 * v, 0) * h,
					u * (0.5 + 0.55 * v),
					{ near = 0.3 * h, see = v * v, turn = v }
				)
			end
		end
		if m:Past(s, 0.05) then
			m:Shake(0.5)
			m:Burst("sparks", f.at + UP * h * 0.9, h / 6, rgb(0xFFE64A))
		end
	end,
	-- Stiff, singed, and it crackles.
	hold = function(m, s)
		local f, h = s.me, s.me.tall
		m:Act(f, { press = 1.09 + 0.025 * sin(s.t * 51) })
		m:Tint(f, INK, 0.58, rgb(0xFFD21F))
		local n = floor(s.t / 0.4)
		if s.t % 0.4 < 0.17 then
			local a = n * 2.4
			m:Sign(s, "c", "bolt", f.at, V(cos(a) * 0.36, 0.4 + 0.2 * sin(a * 2), 0) * h, 0.02 * h, {
				near = 0.45 * h,
				turn = sin(a * 3) * 0.8,
			})
		end
		local v = s.t % 0.9 / 0.9
		m:Sign(s, "p", "smoke", f.at, V(0.05 * sin(n), 1.06 + 0.35 * v, 0) * h, h / 10 * (0.35 + 0.4 * v), {
			see = v * v,
			near = 0.2 * h,
		})
	end,
}

-- ─── Updraft: a whirlwind from below, and four legs that find no ground ─────────────

local GREENS = { rgb(0x7DDC45), rgb(0xB8F05A), rgb(0x3FB53A), rgb(0xFFD36B) }

local function whirl(m, s, f, h: number, rows: number, tall: number, grow: (number) -> number, fast: number)
	local u = h / 10
	for i = 0, rows - 1 do
		local v = i / max(1, rows - 1)
		local g = grow(i)
		if g > 0.02 then
			local wide = (0.52 + 0.62 * v) * (1 + 0.07 * sin(s.t * 23 + i * 2.1)) * g
			local place = V(0.07 * sin(s.t * fast - i * 1.15) * (0.4 + v), 0.05 + tall * v, 0) * h
			local size = V(wide, (0.75 + 0.35 * v) * g, 1) * u
			m:Sign(s, "w" .. i, "whirl", f.at, place, size, {
				near = 0.5 * h,
				turn = 0.1 * sin(s.t * 13 + i * 1.9),
			})
			m:Sign(s, "v" .. i, "whirl_back", f.at, place + V(0, 0.07 * h, 0), size, {
				near = -0.35 * h,
				turn = 0.1 * sin(s.t * 13 + i * 1.9),
			})
		end
	end
end

Spells.updraft = {
	on = "it",
	beats = 2,
	long = 1.45,
	light = {
		wash = 0.75,
		top = rgb(0x1C8F92),
		high = rgb(0x55CDB4),
		low = rgb(0xC9FFE0),
		tint = rgb(0xE2FFF1),
		air = rgb(0x9FF5CF),
	},
	lit = { 0.08, 0.6, 0.6 },
	still = { 0.16, 0.08 },
	ready = function(m, s)
		local f, h = s.me, s.me.tall
		whirl(m, s, f, h, 2, 0.3, function()
			return min(1, s.t / 0.25) * 0.95
		end, 9)
		for i = 0, 1 do
			local a = s.t * 5 + i * pi
			m:Sign(
				s,
				"l" .. i,
				"leaf",
				f.at,
				V(cos(a) * 0.6, 0.3 + 0.5 * ((s.t * 0.6 + i / 2) % 1), 0) * h,
				0.036 * h,
				{
					near = sin(a) * 0.5 * h,
					turn = a,
					colour = GREENS[i + 1],
				}
			)
		end
	end,
	use = function(m, s)
		local f, h, t = s.it, s.it.tall, s.t
		local lift = at(t, { 0, 0, "out", 0.3, 0.72, 0.6, 0.62, 0.95, 0.7, "in", 1.4, 0 })
			+ 0.03 * sin(t * 13)
		-- As tall as it reaches its belly: the head stays free, and the legs hang into it.
		whirl(m, s, f, h, 4, 0.34 + m:Up(f, lift), function(i)
			return show(t - i * 0.035, 0, 0.2, 1.05, 1.3)
		end, 11)
		for i = 0, 4 do
			local a = t * 9 + i * 1.3
			local v = (t * 1.05 + i / 5) % 1
			m:Sign(s, "l" .. i, "leaf", f.at, V(cos(a) * (0.5 + 0.4 * v), 1.75 * v, 0) * h, 0.042 * h, {
				near = sin(a) * 0.6 * h,
				turn = a * 1.4,
				see = max(0, t - 1.05) * 3,
				colour = GREENS[i % 4 + 1],
			})
		end
		m:Act(f, {
			lift = lift,
			spin = at(t, { 0.05, 0, 1.3, 4 * pi }),
			lean = 0.34 * sin(t * 6.5),
			press = 1.1,
		})
		if m:Past(s, 0.02) then
			f:Act("fall", 1.3) -- legs that run in the air
		elseif m:Past(s, 1.38) then
			m:Burst("dust", f.at, h / 8)
		end
	end,
	hold = function(m, s)
		local f, h = s.me, s.me.tall
		f.lift = m:Up(f, 0.26 * min(1, s.t / 0.3) + 0.04 * sin(s.t * 5)) * h
		m:Act(f, { lean = 0.12 * sin(s.t * 3.1) })
		whirl(m, s, f, h, 2, 0.26, function()
			return 0.8
		end, 8)
	end,
}

-- ─── Copycat: it stands there twice, and both of them jump ──────────────────────────

local PINK = rgb(0xFF4FC4)
Spells.copy = {
	long = 1.25,
	light = {
		wash = 0.7,
		top = rgb(0x6A1E9A),
		high = rgb(0xD84FC0),
		low = rgb(0xFFC2EC),
		tint = rgb(0xFFEAF8),
		air = rgb(0xFF9FDD),
	},
	lit = { 0.06, 0.5, 0.5 },
	still = { 0.25, 0.08 },
	ready = function(m, s)
		-- A second one slides out of it, and back in.
		local f, h = s.me, s.me.tall
		s.two = s.two or m:Double(s, f)
		if s.two then
			local out = 0.62 * min(1, s.t / 0.25) * (0.82 + 0.18 * cos(s.t * 5))
			m:PutDouble(s.two, f, f.at + V(out, 0, -0.12) * h, 0, 1)
			m:Tint(s.two, PINK, 0.78, PINK)
		end
	end,
	use = function(m, s)
		-- One on its left and one on its right, just as large, and both do the same. It does not know where to look.
		local me, it, t = s.me, s.it, s.t
		local h, g = me.tall, it.tall
		if m:Past(s, 0) then
			s.two = m:Double(s, me)
		end
		local gone = clamp((t - 0.95) / 0.25, 0, 1)
		local hop = 0.26 * arc((t - 0.34) / 0.26) + 0.26 * arc((t - 0.64) / 0.26)
		local there = V(-me.home.X * 1.22, me.home.Y, me.home.Z)
		if s.two then
			local v = clamp(t / 0.24, 0, 1)
			local place = me.home:Lerp(there, v) + UP * h * m:Up(me, 0.7 * arc(v) + hop)
			m:PutDouble(s.two, me, place, if v < 1 then -v * 2 * pi else 0, 1 - gone, v > 0.5)
			m:Tint(s.two, PINK, 0.86, PINK)
		end
		if t > 0.24 then
			m:Act(me, { lift = hop, press = 1 + 0.12 * sin(t * 24) * (1 - gone) })
			m:Tint(me, PINK, 0.86 + 0.14 * gone, PINK)
		end
		for i, way in { -1, 1 } do
			local v = t - (i - 1) * 0.04
			m:Sign(
				s,
				"b" .. i,
				"burst",
				it.at,
				V(way * 0.5, 0.42, 0) * g,
				g / 10 * 0.42 * show(v, 0.22, 0.3, 0.38, 0.56),
				{
					near = 0.45 * g,
					turn = t * 2 * way,
					colour = rgb(0xFF86D6),
				}
			)
		end
		m:Act(it, {
			lean = 0.12 * sin(t * 13) * (1 - gone),
			press = at(t, { 0.22, 1, "out", 0.28, 1.2, 0.44, 1.1, 0.95, 1.06, 1.2, 1 }),
		})
		if m:Past(s, 0.24) then
			m:Shake(0.3)
			m:Sound("bounce", it.at, 1.5, 0.7)
		elseif m:Past(s, 0.98) then
			m:Burst("poof", there + UP * h * 0.5, h / 9, PINK)
		end
	end,
}

-- ─── Comet: across the whole sky and onto a head ────────────────────────────────────

local EMBER, HOT = rgb(0xFF7A2B), rgb(0xFFC9A0)
Spells.comet = {
	long = 1.5,
	light = {
		wash = 1,
		top = rgb(0x1B1250),
		high = rgb(0x6B2A8C),
		low = rgb(0xFF7E45),
		ground = rgb(0x8C3B5C),
		tint = rgb(0xFFE3CC),
		air = rgb(0xC65A66),
		bright = 1,
		shade = rgb(0x9A6FA8),
		sunGlow = 0,
		stars = 1,
	},
	lit = { 0.05, 0.6, 0.55 },
	still = { 0.23, 0.12 },
	-- It turns round its head already, small, like a dog on a lead.
	ready = function(m, s)
		local f, h = s.me, s.me.tall
		local a = s.t * 5
		local v = V(-sin(a), 0.32 * cos(a), 0)
		m:Sign(
			s,
			"a",
			"comet",
			f.at,
			V(cos(a) * 0.52, min(1.02, 0.72 + m:Room(f)) + 0.16 * sin(a), 0) * h,
			0.038 * h * min(1, s.t / 0.2),
			{
				near = sin(a) * -0.5 * h,
				turn = math.atan2(v.X, -v.Y),
			}
		)
		m:Tint(f, EMBER, 0.88, EMBER)
	end,
	use = function(m, s)
		local t = s.t
		local f = if s.won then s.it else s.me
		local h = f.tall
		local u = h / 10
		local spot = V(0, min(0.82, 0.6 + m:Room(f)), 0) * h
		local far = V(-2.2, 1.5, 0) * h
		if t < 0.24 then
			local v = at(t, { 0, 1, "in", 0.22, 0 })
			m:Sign(s, "a", "comet", f.at, spot + far * v, V(1.45, 1.6, 1) * u, {
				near = 0.5 * h,
				turn = math.atan2(-far.X, far.Y) + 0.06 * sin(t * 60),
			})
			for i = 0, 3 do -- it loses stars on the way
				local w = v + 0.16 + i * 0.2
				m:Sign(
					s,
					"t" .. i,
					"star",
					f.at,
					spot + far * w + V(0, 0.16 * sin(i * 2.6), 0) * h,
					0.4 * u,
					{
						near = 0.4 * h,
						turn = t * 9 + i,
						colour = HOT,
					}
				)
			end
		end
		if not s.won then -- nobody was there to be hit: it goes up in smoke
			for i = 0, 3 do
				local v = clamp((t - 0.22 - i * 0.05) / 0.8, 0, 1)
				if v > 0 then
					m:Sign(
						s,
						"s" .. i,
						"smoke",
						f.at,
						spot + V((i - 1.5) * 0.3 * v, 0.3 * v + 0.1 * (i % 2), 0) * h,
						u * (0.7 + 0.8 * v),
						{
							near = 0.4 * h,
							see = v * v,
							turn = v * (i - 1.5),
						}
					)
				end
			end
			if m:Past(s, 0.22) then
				m:Sound("deflate", f.at, 1.4)
			end
			return
		end
		m:Sign(s, "rays", "rays", f.at, V(0, 0.6, 0) * h, 0.9 * u, {
			near = -0.5 * h,
			see = at(t, { 0.21, 1, 0.24, 0.35, 0.42, 0.45, 0.62, 1 }),
			colour = rgb(0xFFB26B),
			turn = 0.1,
		})
		m:Sign(s, "b", "burst", f.at, spot, 1.05 * u * show(t, 0.2, 0.28, 0.32, 0.46), {
			near = 0.46 * h,
			turn = 0.3 + t,
			colour = EMBER,
		})
		m:Sign(s, "c", "burst", f.at, spot, 0.62 * u * show(t, 0.22, 0.29, 0.31, 0.42), {
			near = 0.5 * h,
			turn = 0.1 - t,
			colour = CREAM,
		})
		local v = clamp((t - 0.24) / 0.95, 0, 1)
		if v > 0 then
			local wide = 1 - (1 - v) ^ 2.4
			for i = 0, 8 do -- a ring of stars that runs out
				local a = i / 9 * 2 * pi + 0.3
				m:Sign(
					s,
					"r" .. i,
					"star",
					f.at,
					V(cos(a) * 1.25 * wide, 0.55 + sin(a) * 0.95 * wide, 0) * h,
					u * 0.62 * (1 - 0.4 * v),
					{
						near = 0.4 * h,
						turn = a + t * 6,
						see = clamp(v * 3 - 2, 0, 1),
						colour = if i % 2 == 0 then EMBER else CREAM,
					}
				)
			end
			m:Sign(s, "d", "dust", f.at, V(0, 0, 0), V(0.7 + 0.35 * wide, 0.62 * (1 - v * 0.5), 1) * u, {
				near = 0.5 * h,
				see = clamp(v * 2 - 1, 0, 1),
			})
		end
		m:Act(f, {
			press = at(t, { 0.19, 1, "out", 0.24, 0.3, 0.52, 0.36, "back", 0.74, 1.22, 0.92, 0.92, 1.08, 1 }),
		})
		if t > 0.2 and t < 0.75 then
			m:Tint(f, EMBER, at(t, { 0.2, 0.25, 0.75, 1 }), EMBER)
		end
		if m:Past(s, 0.21) then
			m:Shake(0.8)
			m:Buzz("heavy")
			m:Sound("thud", f.at, 0.8)
		end
	end,
}

-- ─── Bubble: one round thing carries it off, and whoever pokes it flies back ────────

local LITTLE = { V(-0.8, 0.2, 0), V(0.75, 0.55, 0), V(-0.45, 1.05, 0), V(0.5, 1.15, 0) }

local function bubble(m, s, f, middle: Vector3, size: Vector3)
	local h = f.tall
	m:Sign(s, "skin", "bubble_skin", f.at, middle, size, { near = -0.55 * h, see = 0.5 })
	m:Sign(s, "ring", "bubble", f.at, middle, size, { near = 0.55 * h, turn = 0.12 * sin(s.t * 2) })
end

Spells.bubble = {
	long = 1.6,
	light = {
		wash = 0.6,
		top = rgb(0x4FA6F2),
		high = rgb(0xA9D8FF),
		low = rgb(0xFFD9F2),
		tint = rgb(0xEAF8FF),
		air = rgb(0xD6ECFF),
	},
	lit = { 0.08, 0.6, 0.6 },
	still = { 0.07, 0.08 },
	ready = function(m, s)
		local f, h = s.me, s.me.tall
		local u = h / 10 * at(s.t, { 0, 0.2, "back", 0.3, 1 })
		local breath = 0.03 * sin(s.t * 5)
		f.lift = 0.1 * h * min(1, s.t / 0.4) * (1 + 0.4 * sin(s.t * 2.4))
		bubble(m, s, f, V(0, 0.5 + f.lift / h, 0) * h, V(0.98 + breath, 0.98 - breath, 1) * u)
	end,
	use = function(m, s)
		local f, it, h, t = s.me, s.it, s.me.tall, s.t
		local u, g = h / 10, it.tall
		local lift = m:Up(f, at(t, { 0, 0.1, "out", 0.5, 0.42, 1.14, 0.5, "in", 1.36, 0 }))
		local drift = at(t, { 0, 0, "out", 0.6, -0.08, 1.14, -0.05, 1.36, 0 })
		m:Act(f, {
			lift = at(t, { 0, 0.1, "out", 0.5, 0.42, 1.14, 0.5, "in", 1.36, 0 }),
			x = drift,
			lean = at(t, { 0, 0, 0.5, -0.5, 1.14, -0.85, 1.36, 0 }),
			press = at(t, { 0, 0.92, 0.2, 1, "hold", 1.34, 1, "out", 1.4, 0.7, 1.52, 1.1, 1.6, 1 }),
		})
		if t < 1.14 then
			local w = 0.24 * sin(t * 24) * exp(-t * 4.2)
			bubble(m, s, f, V(drift, 0.5 + lift, 0) * h, V(1.04 + w, 1.04 - w, 1) * u)
		else
			m:Sign(s, "pop", "pop", f.at, V(drift, 1, 0) * h, u * at(t, { 1.14, 0.9, "out", 1.4, 1.35 }), {
				near = 0.5 * h,
				see = clamp((t - 1.24) * 5, 0, 1),
				colour = rgb(0xBDF0FF),
			})
		end
		for i, way in LITTLE do -- its children
			local v = clamp((t - 0.1 * i) / 1.3, 0, 1)
			m:Sign(
				s,
				"l" .. i,
				"bubble",
				f.at,
				(V(drift, 0.4 + lift, 0) + way * (0.6 + 0.6 * v) + V(0, 0.3 * v, 0)) * h,
				u * (0.1 + 0.05 * (i % 2)) * min(1, v * 9),
				{
					near = 0.3 * h,
					see = clamp(v * 4 - 3, 0, 1),
				}
			)
		end
		-- Boing.
		m:Sign(
			s,
			"hit",
			"burst",
			it.at,
			V(-0.42, 0.45, 0) * g,
			0.036 * min(g, 1.4 * h * m:Away(it.at) / m:Away(f.at)) * show(t, 0, 0.08, 0.18, 0.34),
			{
				near = 0.5 * g + max(0, m:Away(it.at) - m:Away(f.at)),
				turn = t * 3,
				colour = rgb(0x8FE6FF),
			}
		)
		local back = (t - 0.04) / 0.6
		m:Act(it, {
			x = 0.34 * arc(back),
			lift = 0.2 * arc(back),
			lean = 0.4 * arc(back),
			press = at(t, { 0, 1, "out", 0.06, 0.72, 0.2, 1.16, 0.64, 1 }),
		})
		if m:Past(s, 0.02) then
			m:Sound("bounce", f.at, 0.8)
		elseif m:Past(s, 1.14) then
			m:Burst("bubbles", f.at + UP * h * 0.9, g / 9, rgb(0x9BE4FF))
			m:Sound("pop", f.at, 1.3)
		end
	end,
}

-- ─── Float: it hangs on balloons and comes down last ────────────────────────────────

local BALLOONS = {
	{ -0.3, 0.42, rgb(0xB98CFF), 0.95 },
	{ 0.3, -0.42, rgb(0x7FC4FF), 0.9 },
	{ 0, 0, rgb(0xFF8FC8), 1.08 },
}
-- lift: where it hangs; away: 0 to 1, they are let go and fly off.
local function balloons(m, s, f, lift: number, away: number)
	local h = f.tall
	-- No room above a hill: they are tied to its middle and stand beside it.
	local free = clamp(m:Room(f) / 0.35, 0, 1)
	local low, spread, aside = 0.2 + 0.4 * free, 1.1 - 0.7 * free, 0.12 * (1 - free)
	for i, row in BALLOONS do
		local sway = 0.07 * sin(s.t * 2.7 + i * 2)
		m:Sign(
			s,
			"b" .. i,
			"balloon",
			f.at,
			V(row[1] * (spread + 2 * away) + aside, low + lift + away * (0.9 + 0.16 * i), 0) * h,
			0.062 * h * row[4],
			{
				near = (if i == 3 then -0.24 else -0.32) * h * (if free < 0.5 then -1.4 else 1),
				turn = row[2] + sway,
				colour = row[3],
				see = clamp(away * 3 - 2, 0, 1),
			}
		)
	end
end

Spells.float = {
	long = 1.5,
	light = {
		wash = 0.65,
		top = rgb(0x7A6CE8),
		high = rgb(0xB9A8FF),
		low = rgb(0xFFE3F6),
		tint = rgb(0xF6EEFF),
		air = rgb(0xDCCBFF),
	},
	lit = { 0.08, 0.7, 0.6 },
	still = { 0.22, 0.09 },
	ready = function(m, s)
		local f, h = s.me, s.me.tall
		local lift = m:Up(f, 0.24 * min(1, s.t / 0.4) + 0.05 * sin(s.t * 3))
		f.lift = lift * h
		m:Act(f, { lean = 0.12 * sin(s.t * 2.2) })
		balloons(m, s, f, lift, 0)
		if m:Past(s, 0.02) then
			f:Act("fly", 20)
		end
	end,
	-- The other one hits the air under it. Then it lets go.
	use = function(m, s)
		local f, it, h, t = s.me, s.it, s.me.tall, s.t
		local wish = at(t, { 0, 0.3, "out", 0.16, 0.6, 0.5, 0.56, "in", 0.68, 0 })
		balloons(
			m,
			s,
			f,
			max(m:Up(f, wish), if t < 0.5 then 0 else m:Up(f, 0.56)),
			at(t, { 0.5, 0, "in", 1.5, 1 })
		)
		m:Act(f, {
			lift = wish,
			lean = if t < 0.5 then 0.2 * sin(t * 9) else 0,
			press = at(t, { 0, 1.08, 0.5, 1.04, "in", 0.67, 1.2, "out", 0.73, 0.45, 0.9, 1.16, 1.06, 1 }),
		})
		-- It runs into nothing, and jumps when the other one lands.
		m:Act(it, {
			x = -0.24 * arc((t - 0.04) / 0.62),
			lean = -0.36 * arc((t - 0.04) / 0.62),
			lift = 0.2 * arc((t - 0.7) / 0.4),
			press = at(t, { 0, 1, 0.2, 0.86, 0.62, 1, "out", 0.74, 0.8, 0.96, 1.1, 1.14, 1 }),
		})
		local v = clamp((t - 0.68) / 0.65, 0, 1)
		if v > 0 then
			m:Sign(
				s,
				"d",
				"dust",
				f.at,
				Vector3.zero,
				V(0.6 + 0.45 * (1 - (1 - v) ^ 2), 0.6 * (1 - 0.5 * v), 1) * h / 10,
				{
					near = 0.45 * h,
					see = clamp(v * 2 - 1, 0, 1),
				}
			)
		end
		if m:Past(s, 0.5) then
			f:Act("fall", 0.3)
		elseif m:Past(s, 0.68) then
			m:Shake(0.4)
			m:Sound("bounce", f.at, 0.7)
		end
	end,
}

-- ─── Black hole: everything bends towards it, and somebody gets long and thin ───────

Spells.blackhole = {
	on = "it",
	long = 1.6,
	light = {
		wash = 1,
		top = rgb(0x0A0420),
		high = rgb(0x32106E),
		low = rgb(0x8A3BD8),
		ground = rgb(0x3A1666),
		tint = rgb(0xEBD9FF),
		air = rgb(0x5A22A8),
		bright = 0.8,
		shade = rgb(0x7A5FB8),
		sunGlow = 0,
		sunSize = 0,
		stars = 1,
	},
	lit = { 0.06, 0.85, 0.5 },
	still = { 0.3, 0.1 },
	ready = function(m, s)
		local f, h = s.me, s.me.tall
		m:Sign(
			s,
			"a",
			"hole",
			f.at,
			V(0.45 * (1 - min(1, m:Room(f))), min(1.3, 0.8 + m:Room(f)), 0) * h,
			0.03 * h * at(s.t, { 0, 0, "back", 0.3, 1 }),
			{ near = 0.3 * h, turn = -s.t * 4 }
		)
		m:Act(f, { press = 1.06 + 0.03 * sin(s.t * 6) })
	end,
	use = function(m, s)
		local f, h, t = s.it, s.it.tall, s.t
		local u = h / 10
		local hole = V(0.5 + 0.34 * min(1, m:Room(f) * 5), min(1.05, 0.58 + m:Room(f)), 0) * h
		local grow = show(t, 0, 0.2, 1.05, 1.22)
		m:Sign(
			s,
			"h",
			"hole",
			f.at,
			hole,
			0.7 * u * grow * (1 + 0.03 * sin(t * 17)),
			{ near = -0.2 * h, turn = -t * 7 }
		)
		local pull = at(t, { 0.05, 0, "out", 0.32, 1, 0.95, 1.08, "in", 1.12, 1.15, "out", 1.2, 0 })
		m:Act(f, {
			press = 1 + 0.7 * pull + (if t > 1.2
				then -0.45 * exp(-(t - 1.2) * 7) * cos((t - 1.2) * 20)
				else 0),
			lean = 0.62 * pull + 0.03 * sin(t * 31) * pull,
			lift = 0.1 * pull,
			x = 0.1 * pull,
		})
		-- What was loose goes in, round and round.
		for i = 0, 8 do
			local v = (t * 1.25 + i / 9) % 1
			if t > 0.08 and t < 1.08 then
				local a = i * 2.3 - v * 5
				local r = 1.7 * (1 - v) ^ 1.3
				local place = hole + V(cos(a) * r, sin(a) * r * 0.8, 0) * h
				local key, small = "o" .. i, u * (0.35 + 0.65 * (1 - v)) * min(1, v * 8)
				if i % 3 == 0 then
					m:Sign(s, key, "tuft", f.at, place, small * 0.85, { near = 0.2 * h, turn = a + 1.2 })
				elseif i % 3 == 1 then
					m:Sign(s, key, "streak", f.at, place, V(1, 0.9, 1) * small * 0.9, {
						near = 0.1 * h,
						turn = a - pi / 2 - 0.5,
						colour = rgb(0xE7C9FF),
					})
				else
					m:Sign(s, key, "star", f.at, place, small * 0.55, {
						near = 0.2 * h,
						turn = v * 9,
						colour = rgb(0xD9A8FF),
					})
				end
			end
		end
		-- And it burps.
		m:Sign(
			s,
			"b",
			"pop",
			f.at,
			hole,
			u * at(t, { 1.18, 0.3, "out", 1.45, 0.9 }) * (if t > 1.18 then 1 else 0),
			{
				see = clamp((t - 1.3) * 5, 0, 1),
				colour = rgb(0xD9A8FF),
			}
		)
		if m:Past(s, 0.05) then
			f:Act("fall", 1.1)
		elseif m:Past(s, 1.2) then
			m:Sound("squeak", f.at + hole, 0.5, 0.7)
			m:Shake(0.3)
		end
	end,
	-- A small one stays above its head: it cannot grow.
	hold = function(m, s)
		local f, h = s.me, s.me.tall
		m:Sign(
			s,
			"h",
			"hole",
			f.at,
			V(0.3, min(1.25, 0.94 + m:Room(f)), 0) * h,
			0.03 * h * min(1, s.t / 0.2),
			{ turn = -s.t * 5 }
		)
		m:Act(f, { press = 0.88 + 0.02 * sin(s.t * 8) })
	end,
}

-- ─── Slam: the ground breaks ────────────────────────────────────────────────────────

Spells.slam = {
	long = 1.35,
	light = {
		wash = 0.7,
		top = rgb(0xC2562B),
		high = rgb(0xF2A03D),
		low = rgb(0xFFE9B0),
		tint = rgb(0xFFF0D2),
		air = rgb(0xF2C88A),
	},
	lit = { 0.03, 0.4, 0.5 },
	still = { 0.05, 0.12 },
	-- It stamps already, and the grass jumps.
	ready = function(m, s)
		local f, h = s.me, s.me.tall
		local v = s.t % 0.34 / 0.34
		m:Act(f, { press = at(v, { 0, 0.78, "out", 0.45, 1.12, "in", 1, 0.8 }), lift = 0.1 * arc(v) })
		m:Sign(s, "c", "crack", f.at, V(0, 0.02, 0) * h, 0.05 * h * min(1, 0.4 + s.t), { flat = true })
		m:Sign(s, "d", "dust", f.at, Vector3.zero, V(0.6 + 0.5 * v, 0.7 * (1 - v * 0.6), 1) * h / 10, {
			near = 0.4 * h,
			see = v * v,
		})
	end,
	use = function(m, s)
		local me, f, h, t = s.me, s.it, s.it.tall, s.t
		local u = h / 10
		local open = at(t, { 0.02, 0.2, "out", 0.12, 1.25, 1, 1.35 })
		local ground = f.home
		m:Sign(
			s,
			"crack",
			"crack",
			ground,
			V(0, 0.02, 0) * h,
			1.35 * u * open,
			{ flat = true, see = clamp((t - 1) * 3, 0, 1) }
		)
		m:Sign(s, "rays", "rays", ground, V(0, 0.2, 0) * h, 1 * u, {
			near = -0.6 * h,
			see = at(t, { 0, 1, 0.04, 0.3, 0.25, 0.4, 0.5, 1 }),
			colour = rgb(0xFFF0C8),
		})
		local up = show(t, 0.01, 0.1, 0.3, 0.52)
		m:Sign(
			s,
			"shock",
			"shock",
			ground,
			V(0, -0.02, 0) * h,
			V(1.5, 1.35 * up, 1) * u * min(1, up * 1.4),
			{ near = -0.3 * h }
		)
		for i = 0, 6 do -- pieces of the meadow
			local v = (t - 0.05) / (0.75 + 0.05 * (i % 3))
			if v > 0 and v < 1 then
				local a = (i / 6 * 2 - 1) * 1.05
				m:Sign(
					s,
					"r" .. i,
					if i % 3 == 1 then "tuft" else "rock",
					ground,
					V(sin(a) * 1.35 * v, (0.75 + 0.45 * cos(a)) * arc(v), 0) * h,
					u * (0.62 + 0.2 * (i % 2)),
					{
						near = (0.25 + 0.2 * (i % 2)) * h,
						turn = (i - 3) * v * 2.4,
					}
				)
			end
		end
		local v = clamp((t - 0.05) / 0.9, 0, 1)
		if v > 0 then
			m:Sign(
				s,
				"dust",
				"dust",
				ground,
				Vector3.zero,
				V(0.9 + 1 * (1 - (1 - v) ^ 2), 1.1 * (1 - 0.5 * v), 1) * u,
				{
					near = 0.55 * h,
					see = clamp(v * 2 - 1, 0, 1),
				}
			)
		end
		local w = (t - 0.05) / 0.62
		m:Act(f, {
			lift = 0.62 * arc(w),
			lean = 0.5 * sin(clamp(w, 0, 1) * 2 * pi),
			press = at(t, { 0, 1, "out", 0.05, 0.6, 0.2, 1.2, 0.6, 1.1, "out", 0.7, 0.55, 0.86, 1.12, 1, 1 }),
		})
		m:Act(me, { press = at(t, { 0, 1.2, "out", 0.05, 0.5, 0.24, 0.58, 0.42, 1.14, 0.56, 1 }) })
		if m:Past(s, 0) then
			m:Shake(0.9)
			m:Buzz("heavy")
			m:Burst("land", ground, h / 5)
			f:Act("fall", 0.7)
		end
	end,
}

-- ─── Lasso: a rope round its belly ──────────────────────────────────────────────────

local RED = rgb(0xFF4A3D)
Spells.lasso = {
	on = "it",
	long = 1.35,
	light = {
		wash = 0.6,
		top = rgb(0x2D8FA8),
		high = rgb(0xF7C46A),
		low = rgb(0xFF9A56),
		tint = rgb(0xFFEBD0),
		air = rgb(0xF6B878),
	},
	lit = { 0.08, 0.5, 0.6 },
	still = { 0.18, 0.09 },
	ready = function(m, s)
		local f, h = s.me, s.me.tall
		local a = s.t * 8
		local over = f.at + V(0.12 * cos(a), min(1.36, 0.66 + m:Room(f)), 0) * h
		m:Loop(s, "a", over, 0.42 * h * min(1, s.t / 0.2), RED, 0.16 * sin(a), 0.16 * cos(a), s.t * 9)
		m:Rope(s, "b", { f.at + V(0.2, 0.5, -0.3) * h, over + V(0.4 * cos(a), 0, 0) * h }, 0.05 * h, RED)
	end,
	use = function(m, s)
		local me, f, t = s.me, s.it, s.t
		local h = f.tall
		local thick = 0.05 * h * clamp(m:Away(f.at) / m:Away(me.at) * me.tall / h, 0.6, 1.6)
		local from = me.at + V(0.1, 0.62, 0) * me.tall
		if t > 1.15 then
			return
		end
		local fly = clamp(t / 0.15, 0, 1)
		local belly = f.at + V(0, 0.42, 0) * h
		if s.pulls then
			local tug = at(t, { 0.17, 0, "out", 0.32, 1, 0.5, 0.75, 0.68, 1, "in", 1.1, 0 })
			belly += V(-0.32 * tug, 0, 0) * h
			m:Act(f, {
				x = -0.32 * tug,
				lean = 0.36 * tug,
				press = at(t, { 0.14, 1, "out", 0.2, 1.3, 0.9, 1.2, 1.15, 1 }),
			})
			m:Act(me, { lean = -0.2 * tug, press = 1 - 0.1 * tug })
			for i = 0, 1 do
				local v = (t * 2 + i / 2) % 1
				if t > 0.2 and t < 1 then
					m:Sign(
						s,
						"d" .. i,
						"smoke",
						f.at,
						V(-0.32 * tug - 0.2 + 0.7 * v, 0.06 + 0.1 * v, 0) * h,
						h / 10 * (0.3 + 0.4 * v),
						{
							near = 0.45 * h,
							see = v,
							colour = rgb(0xFFFFFF),
						}
					)
				end
			end
		else
			-- Too small to hold that one: the rope slips off over its head.
			belly += UP * h * at(t, { 0.3, 0, "in", 0.8, 1.2 })
		end
		local place = from:Lerp(belly, fly) + UP * 0.5 * h * arc(fly)
		local wide = h * at(t, { 0, 0.5, "out", 0.15, 0.58, "in", 0.22, if s.pulls then 0.42 else 0.52 })
		m:Loop(s, "a", place, wide, RED, 0.16, 0.12 * sin(t * 9), t * 6)
		if s.pulls then
			m:Loop(s, "c", place + UP * 0.1 * h, wide * 0.97, RED, 0.1, -0.1, t * 5)
		end
		local slack = if t < 0.17 then 0.16 * h else 0.02 * h * sin(t * 60)
		local near = place + V(-wide * 0.9, 0, 0)
		m:Rope(s, "b", { from, from:Lerp(near, 0.5) - UP * slack, near }, thick, RED)
		if m:Past(s, 0.17) then
			m:Sound(if s.pulls then "whoosh" else "squeak", f.at, 1.1)
			if s.pulls then
				f:Act("fall", 0.8)
			end
		end
	end,
	hold = function(m, s)
		local f, h = s.me, s.me.tall
		m:Loop(s, "a", f.at + UP * 0.42 * h, 0.46 * h, RED, 0.12, 0.05 * sin(s.t * 3), 0)
		m:Act(f, { press = 1.05 })
	end,
}

-- ─── Slow cloud: somebody has gone, there is a cloud, and it sleeps ─────────────────

-- It sits on the head like a hat, and the eyes look out below.
local function over(m, f): number
	return min(1.04, 0.8 + m:Room(f))
end

Spells.cloud = {
	long = 1.3,
	light = {
		wash = 0.9,
		top = rgb(0x4E628F),
		high = rgb(0x8398C4),
		low = rgb(0xC3D3EC),
		tint = rgb(0xE0EAFF),
		air = rgb(0xA9BCDD),
		bright = 1.1,
		sunGlow = 0,
		sunSize = 0,
	},
	lit = { 0.1, 0.6, 0.6 },
	still = { 0.05, 0.06 },
	ready = function(m, s)
		local f, h = s.it, s.it.tall
		local u = h / 10 * at(s.t, { 0, 0.2, "back", 0.4, 1 })
		m:Sign(
			s,
			"c",
			"cloud",
			f.at,
			V(0.03 * sin(s.t * 1.3), over(m, f) + 0.03 * sin(s.t * 1.9), 0) * h,
			0.8 * u,
			{ near = 0.5 * h }
		)
		for i = 0, 3 do
			local v = (s.t * 0.9 + i * 0.27) % 1
			m:Sign(
				s,
				"d" .. i,
				"drop",
				f.at,
				V((i - 1.5) * 0.3, (over(m, f) - 0.16) * (1 - v), 0) * h,
				0.4 * u,
				{
					near = 0.42 * h,
					colour = rgb(0x5EB8FF),
					see = clamp(v * 4 - 3, 0, 1),
				}
			)
		end
		m:Act(f, { press = 0.94 + 0.03 * sin(s.t * 1.9) })
	end,
	use = function(m, s)
		local f, h, t = s.it, s.it.tall, s.t
		local u = h / 10
		if t < 0.75 then
			local out = at(t, { 0.5, 0, "in", 0.75, 1 })
			m:Sign(
				s,
				"c",
				"cloud",
				f.at,
				V(0, over(m, f), 0) * h,
				0.94 * u * at(t, { 0, 0.85, "back", 0.16, 1, 0.75, 1.1 }),
				{
					near = 0.55 * h,
					see = out,
					turn = 0.05 * sin(t * 3),
				}
			)
			for i = 0, 7 do
				local v = (t * 1.3 + i * 0.29) % 1
				m:Sign(
					s,
					"d" .. i,
					"drop",
					f.at,
					V((i - 3.5) * 0.17, (over(m, f) - 0.16) * (1 - v), 0) * h,
					0.5 * u,
					{
						near = 0.48 * h,
						colour = rgb(0x5EB8FF),
						see = max(out, clamp(v * 4 - 3, 0, 1)),
					}
				)
			end
		end
		for i = 0, 4 do -- it comes apart
			local v = clamp((t - 0.55 - 0.03 * i) / 0.7, 0, 1)
			if v > 0 and v < 1 then
				local a = i / 5 * 2 * pi + 0.5
				m:Sign(
					s,
					"p" .. i,
					"fluff",
					f.at,
					V(cos(a) * (0.35 + 0.6 * v), over(m, f) + sin(a) * (0.15 + 0.3 * v), 0) * h,
					u * 0.42 * (1 - 0.7 * v),
					{
						near = 0.5 * h,
						see = v * v,
						colour = rgb(0xDCE9FF),
					}
				)
			end
		end
		m:Act(f, { press = at(t, { 0, 0.9, 0.5, 0.86, "back", 0.8, 1.08, 1, 1 }) })
		if t < 0.9 then
			m:Tint(f, rgb(0x6F8FD8), at(t, { 0, 0.45, 0.6, 0.5, 0.9, 1 }))
		end
	end,
}

-- ─── Bloom: a flower as large as it, and one star less ──────────────────────────────

Spells.bloom = {
	long = 1.55,
	light = {
		wash = 0.65,
		top = rgb(0x5BB8F2),
		high = rgb(0xFFC3E0),
		low = rgb(0xFFF0C9),
		tint = rgb(0xFFF2F6),
		air = rgb(0xFFD3E6),
	},
	lit = { 0.08, 0.7, 0.6 },
	still = { 0.24, 0.08 },
	ready = function(m, s)
		local f, h = s.me, s.me.tall
		local open = 0.42 + 0.05 * sin(s.t * 3)
		m:Sign(
			s,
			"f",
			"flower",
			f.at,
			V(0, 0.42, 0) * h,
			h / 10 * open * at(s.t, { 0, 0, "back", 0.35, 1.5 }),
			{
				near = -0.32 * h,
				turn = 0.2 * sin(s.t * 1.2),
			}
		)
	end,
	use = function(m, s)
		local f, h, t = s.me, s.me.tall, s.t
		local u = h / 10
		m:Sign(s, "f", "flower", f.at, V(0, 0.62, 0) * h, 1.18 * u * show(t, -0.1, 0.24, 1.2, 1.5), {
			near = -0.35 * h,
			turn = 0.5 * t,
		})
		for i = 0, 8 do
			local v = clamp((t - 0.12) / 1.3, 0, 1)
			if v > 0 then
				local a = i / 9 * 2 * pi + 0.4
				local r = 0.55 + 0.75 * (1 - (1 - v) ^ 2)
				m:Sign(
					s,
					"p" .. i,
					"petal",
					f.at,
					V(cos(a) * r, 0.62 + sin(a) * r * 0.75 - 0.45 * v * v, 0) * h,
					u * 0.62,
					{
						near = (0.2 + 0.25 * (i % 2)) * h,
						turn = a - pi / 2 + 3 * v * (if i % 2 == 0 then 1 else -1),
						see = clamp(v * 4 - 3, 0, 1),
					}
				)
			end
		end
		-- The star that falls off.
		local v = clamp((t - 0.3) / 0.8, 0, 1)
		if v > 0 and v < 1 then
			m:Sign(
				s,
				"s",
				"star",
				f.at,
				V(0.2 + 0.7 * v, 1.05 + 0.5 * arc(v * 0.8) - 0.5 * v * v, 0) * h,
				u * 0.75 * (1 - 0.4 * v),
				{
					near = 0.5 * h,
					turn = -v * 8,
					see = clamp(v * 4 - 3, 0, 1),
					colour = CREAM,
				}
			)
		end
		m:Act(f, {
			lift = 0.16 * arc((t - 0.08) / 0.4) + 0.1 * arc((t - 0.55) / 0.34),
			press = at(t, { 0, 0.8, "out", 0.16, 1.2, 0.46, 0.9, 0.62, 1.08, 0.9, 1 }),
			lean = 0.08 * sin(t * 8) * exp(-t),
		})
		if m:Past(s, 0.1) then
			f:Act("cheer", 1.2)
		elseif m:Past(s, 0.3) then
			m:Sound("pop", f.at, 1.4)
		end
	end,
}

-- ─── Echo: it calls, and the call goes on without it ────────────────────────────────

local TEAL = rgb(0x3FF0DC)
local function call(m, s, f, from: Vector3, to: Vector3, v: number, key: string, big: number)
	if v <= 0 or v >= 1 then
		return
	end
	local way = m:As(to, from) - from
	m:Sign(s, key, "wave", from, V(way.X, way.Y, 0) * v, f.tall / 10 * big * (0.4 + 0.75 * v), {
		near = 0.35 * f.tall + max(0, m:Away(from) - m:Away(to)),
		turn = 0.6 * math.atan2(way.Y, way.X),
		see = clamp(v * 3 - 2, 0, 1),
		colour = TEAL,
	})
end

Spells.echo = {
	long = 1.4,
	light = {
		wash = 0.85,
		top = rgb(0x052F45),
		high = rgb(0x0E7C86),
		low = rgb(0x8CF0DE),
		tint = rgb(0xD6FFF8),
		air = rgb(0x3FB5AE),
		bright = 1.2,
		shade = rgb(0x7FB8BE),
		sunGlow = 0,
	},
	lit = { 0.08, 0.6, 0.55 },
	still = { 0.14, 0.07 },
	ready = function(m, s)
		local f, h = s.me, s.me.tall
		local mouth = f:Mouth()
		for i = 0, 2 do
			call(
				m,
				s,
				f,
				mouth + V(0.1, 0, 0) * h,
				mouth + V(0.85, 0.1, 0) * h,
				(s.t * 0.9 + i / 3) % 1,
				"a" .. i,
				0.55
			)
		end
	end,
	use = function(m, s)
		local me, it, t = s.me, s.it, s.t
		local h, g = me.tall, it.tall
		local mouth, to = me.home + V(0.25, 0.62, 0) * h, it.at + UP * g * 0.55
		for i = 0, 3 do
			call(
				m,
				s,
				me,
				mouth,
				to,
				(t - i * 0.14) / 0.6,
				"a" .. i,
				0.85 * clamp(g / h * m:Away(me.at) / m:Away(it.at), 0.7, 1.3)
			)
		end
		-- It stands there three times, one paler than the other: what an echo looks like.
		if m:Past(s, 0) then
			s.ones = { m:Double(s, me), m:Double(s, me) }
		end
		for i, one in s.ones or {} do
			local out = at(t, { 0, 0, "out", 0.2, 1, 0.8, 1.25 })
			local gone = clamp((t - 0.6 - 0.1 * i) / 0.35, 0, 1)
			m:PutDouble(
				one,
				me,
				me.home + V(-0.24 * i * out, 0.12 * i * out, -0.3 * i * out) * h,
				0,
				(0.62 - 0.2 * i) * (1 - gone)
			)
			m:Tint(one, TEAL, 0.35, TEAL)
		end
		-- Rings round whoever hears it.
		for i = 0, 1 do
			local v = (t - 0.3 - i * 0.2) / 0.6
			if v > 0 and v < 1 then
				for _, way in { -1, 1 } do
					m:Sign(
						s,
						"r" .. i .. way,
						"wave",
						it.at,
						V(way * (0.42 + 0.4 * v), 0.55, 0) * g,
						g / 10 * (0.7 + 0.4 * v),
						{
							near = 0.3 * g,
							turn = if way < 0 then pi else 0,
							see = v * v,
							colour = TEAL,
						}
					)
				end
			end
		end
		if t > 0.15 and t < 0.95 then
			m:Act(it, { x = 0.045 * sin(t * 62), press = 1 + 0.07 * sin(t * 43) })
			m:Tint(it, TEAL, 0.72 + 0.14 * sin(t * 30), TEAL)
		end
		m:Act(me, { press = at(t, { 0, 0.86, "out", 0.12, 1.16, 0.5, 1 }) })
		if m:Past(s, 0.3) and not s.slid then
			m:_trap(me, TEAL)
		end
	end,
}

-- ─── Aimed at foil: it runs along the mirror and is off, over everybody's heads ─────

Spells.slid = {
	long = 1,
	still = { 0.12, 0.08 },
	use = function(m, s)
		local f, h, t = s.it, s.it.tall, s.t
		local u = h / 10
		local hit = V(-0.18, 0.62, 0) * h
		local from = m:As(s.me.at + UP * s.me.tall * 0.8, f.at) - f.at
		if t < 0.75 then
			local place = if t < 0.12
				then V(from.X, from.Y, 0):Lerp(hit, t / 0.12)
				else hit + V(-1.1, 2.1, 0) * h * ((t - 0.12) / 0.63)
			local way = if t < 0.12 then hit - V(from.X, from.Y, 0) else V(-1.1, 2.1, 0)
			m:Sign(s, "a", "streak", f.at, place, V(0.9, 1.5, 1) * u, {
				near = 0.45 * h,
				turn = math.atan2(way.Y, way.X),
				colour = s.c,
			})
			m:Sign(s, "b", "star", f.at, place, 0.75 * u, { near = 0.5 * h, turn = t * 12, colour = s.c })
		end
	end,
}

return Spells
