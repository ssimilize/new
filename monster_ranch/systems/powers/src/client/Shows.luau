--!native
--[[
	Shows: what the twelve powers look like out in the world, each in four bodies (README, the table). A show is a function that is called
	every frame as long as its cast hangs in the air and says what is there now; the hands (Hand.luau) draw it.

		Shows[power](s)          Shows.when(size, share) -> seconds until the wave is so far
		Shows.LOUD[size + 1]     seconds until it only hangs there

	s   t        seconds since the cast          left   seconds until it is gone       size   0 to 3
	    from     where she stands (Vector3)      high   her height                     mouth  before her nose
	    to       the aim on the ground           reach  studs                          hits   { { key, at, high, share } } in the order of the wave
	    colour   the colour of the power         light  paler       deep   darker      glow   her own second colour
	    hand     Hand                            key    prefix for what is drawn
	    s:On(x, z, up?) -> Vector3               on the ground there
	    s:Along(studs, aside?, up?) -> Vector3   on the ground, so far towards the aim
	    s:Ramp(a, b) 0..1                        s:Past(second)       true in one frame
	    s:Burst(effect, at, size?, colour?)      s:Shake(power)       s:Sky(name | change, from, to)

	Told apart without sound by their direction: bolt and comet come down, updraft and bubble go up, float and cloud stay level, black hole and
	lasso pull in, slam runs out flat, bloom comes out of the ground, echo goes out and comes back, copy is double.
]]

local Shows = {}

local V = Vector3.new
local sin, cos, min, max, clamp, pi, floor =
	math.sin, math.cos, math.min, math.max, math.clamp, math.pi, math.floor
local UP = Vector3.yAxis
local FLAT = CFrame.Angles(pi / 2, 0, 0) -- a hoop that lies on the ground
local GLASS = { material = "Glass", see = 0.55 }
local WHITE = Color3.new(1, 1, 1)

local WAIT = 0.12
local TRAVEL = { 0.18, 0.7, 0.8, 2.4 }
Shows.LOUD = { 1.6, 2.2, 2.6, 4 }

function Shows.when(size: number, share: number): number
	return WAIT + TRAVEL[size + 1] * share
end

local function rgb(hex: number): Color3
	return Color3.fromRGB(hex // 65536, hex // 256 % 256, hex % 256)
end

Shows.COLOURS = {
	bolt = rgb(0xE9FF5A),
	updraft = rgb(0x9FF5CF),
	copy = rgb(0xFF6FD0),
	comet = rgb(0xFF8A2B),
	bubble = rgb(0x9BE4FF),
	float = rgb(0xC6A8FF),
	blackhole = rgb(0x8B3DFF),
	slam = rgb(0xFFE7BC),
	lasso = rgb(0xF4574E),
	cloud = rgb(0xA9C4EC),
	bloom = rgb(0x5FD45A),
	echo = rgb(0x2FD8C8),
} :: { [string]: Color3 }

-- Round her: point i of n at radius r.
local function round(s: any, i: number, n: number, r: number, turn: number?): Vector3
	local a = i / n * 2 * pi + (turn or 0)
	return s:On(s.from.X + cos(a) * r, s.from.Z + sin(a) * r)
end

local function thick(s: any): number
	return ({ 0.16, 0.5, 1.1, 3.2 })[s.size + 1]
end

-- How much of a lasting thing is there: it pops up, and shrinks away at the end.
local function life(s: any, from: number, long: number?): number
	local u = clamp((s.t - from) / (long or 0.35), 0, 1)
	local pop = if u <= 0 then 0 else 1 - (1 - u) ^ 2 * cos(u * 7)
	return pop * clamp(s.left / 0.5, 0, 1)
end

-- ─── bolt: down, in jerks ────────────────────────────────────────────────────────────

-- What still hangs in the air when the show is over: three motes circle where another power can meet it. They come closer as it ends.
function Shows.Linger(s)
	local after = ({ 1, 1.6, 2.2, 4 })[s.size + 1]
	local share = clamp((s.t - after) / 0.6, 0, 1) * clamp(s.left / 0.5, 0, 1)
	if share <= 0 then
		return
	end
	local at = if s.size == 0 then s.to elseif s.size == 1 then s:Along(s.reach * 0.35) else s.from
	local wide = ({ 1.6, 4, 17, 60 })[s.size + 1] * (0.45 + 0.55 * s.left / s.last)
	local ball = ({ 0.16, 0.45, 1.3, 4 })[s.size + 1] * share
	local spots = {}
	for i = 1, 3 do
		local a = s.t * 1.7 + i * 2 * pi / 3
		spots[i] = at + V(cos(a) * wide, wide * (0.45 + 0.16 * sin(s.t * 2.3 + i * 2)), sin(a) * wide)
		s.hand:Ball(
			s.key .. "mote" .. i,
			spots[i],
			ball,
			if i == 1 then s.light else s.colour,
			{ material = "Neon" }
		)
	end
	if s.power == "bolt" and s.t % 0.9 < 0.16 then -- it still crackles
		local i = floor(s.t / 0.9) % 3 + 1
		s.hand:Bolt(s.key .. "crackle", spots[i], spots[i % 3 + 1], wide * 0.3, ball * 0.4, s.light, 5)
	end
end

function Shows.bolt(s)
	local h, w = s.hand, thick(s)
	if s.size == 0 then
		local to = if s.hits[1] then s.hits[1].at + UP * s.hits[1].high * 0.6 else s.to + UP * 0.4
		if s.t < 0.42 then
			h:Bolt(s.key .. "a", s.mouth, to, 0.7, w, s.light, 6)
			h:Bolt(s.key .. "b", s.mouth, to, 1.1, w * 0.6, s.colour, 5)
		end
		if s:Past(WAIT) then
			s:Burst("sparkle", to, 0.6)
		end
	elseif s.size == 1 then
		-- From thing to thing, one after the other; where there is none it runs along the ground.
		local was, wasAt = s.mouth, 0
		local count = max(5, #s.hits)
		for i = 1, count do
			local hit = s.hits[i]
			local share = if hit then hit.share else i / count
			if not hit and #s.hits > 0 then
				break
			end
			local at = if hit
				then hit.at + UP * hit.high * 0.8
				else s:Along(s.reach * share, sin(i * 2.6) * 5, 0.5)
			local when = Shows.when(1, share)
			if s.t > wasAt and s.t < when + 0.34 then
				h:Bolt(s.key .. "l" .. i, was, at, 1.6, w, if i % 2 == 0 then s.light else s.colour, 5)
			end
			if s:Past(when) then
				s:Burst("sparkle", at, 1.2)
			end
			was, wasAt = at, when
		end
	elseif s.size == 2 then
		local r = s.reach * s:Ramp(WAIT, WAIT + TRAVEL[3])
		if s.t < 1.15 then
			for i = 1, 9 do
				local a = round(s, i, 9, r, floor(s.t * 9) * 0.35)
				h:Bolt(
					s.key .. "r" .. i,
					s.from + UP * s.high * 0.75,
					a + UP * 1.5,
					9,
					w,
					if i % 2 == 0 then s.light else s.colour,
					6
				)
			end
			h:Hoop(s.key .. "crown", CFrame.new(s.from + UP * 1) * FLAT, max(1, r), w * 0.7, s.light, 18)
		end
		if s:Past(WAIT) then
			s:Burst("sparkle", s.from + UP * s.high, 5)
			s:Shake(0.3)
		end
	else
		s:Sky("storm", 0, 1.6)
		local back = s.from + UP * s.high
		if s:Past(0.7) then
			s:Burst("sparkle", back, 14)
			s:Burst("wave", s.from, 9)
			s:Flash(0.22)
			s:Shake(0.8)
		end
		if s.t > 0.62 and s.t < 1.25 then
			h:Bolt(s.key .. "sky", back + V(40, 420, -30), back, 40, w * 2.2, s.light, 9)
			h:Bolt(s.key .. "sky2", back + V(-60, 420, 40), back, 60, w, s.colour, 8)
		end
		-- Out of her feet, over the land, in twelve veins that branch towards the lamps.
		local out = clamp((s.t - 0.75) / TRAVEL[4], 0, 1)
		if out > 0 and s.t < 0.75 + TRAVEL[4] + 0.25 then
			for i = 1, 11 do
				local a = i / 11 * 2 * pi + sin(i * 9.1) * 0.2
				local head = s.reach * out
				local tail = max(0, head - 130)
				local pa = s:On(s.from.X + cos(a) * tail, s.from.Z + sin(a) * tail, 2)
				local pb = s:On(s.from.X + cos(a) * head, s.from.Z + sin(a) * head, 2)
				h:Bolt(s.key .. "v" .. i, pa, pb, 11, w, if i % 2 == 0 then s.light else s.colour, 6)
			end
		end
	end
end

-- ─── updraft: up, in windings ────────────────────────────────────────────────────────

local function twister(
	s: any,
	key: string,
	foot: Vector3,
	r: number,
	tall: number,
	ribbons: number,
	w: number,
	see: number
)
	for i = 1, ribbons do
		local points = {}
		local rise = (s.t * 0.75 + i / ribbons) % 1
		for j = 0, 9 do
			local u = clamp(rise * 1.5 - 0.5 + j / 9 * 0.5, 0, 1)
			local a = u * 9 + i * 2.4 + s.t * 2.5
			points[j + 1] = foot + V(cos(a) * r * (0.55 + u * 0.6), u * tall, sin(a) * r * (0.55 + u * 0.6))
		end
		s.hand:Rope(
			s.key .. key .. i,
			points,
			w * (0.5 + sin(rise * pi) * 0.7),
			if i % 2 == 0 then WHITE else s.colour,
			see
		)
	end
end

function Shows.updraft(s)
	local h, w = s.hand, thick(s)
	if s.size == 0 then
		local at = if s.hits[1] then s.hits[1].at else s.to
		if s.t < 1.9 then
			twister(s, "u", at, 1.3, 6, 3, w, 0.25)
			local u = s.t / 1.9
			local up = sin(u * pi) ^ 0.8 * 5
			local p = at:Lerp(s.mouth, u * u) + UP * up
			h:Toy(
				s.key .. "leaf",
				"toon/gust_leaf",
				CFrame.new(p) * CFrame.Angles(s.t * 5, s.t * 3, 0.6),
				1.1,
				s.colour
			)
		end
	elseif s.size == 1 then
		-- Flat along the ground: a broom of air, light things roll before it.
		local head = s.reach * clamp((s.t - WAIT) / TRAVEL[2], 0, 1)
		if s.t < 1.7 then
			for i = 1, 6 do
				local points = {}
				for j = 0, 7 do
					local far = max(0, head - (7 - j) * 6)
					local a = far * 0.16 + i * 1.05 + s.t * 7
					points[j + 1] = s:Along(far, cos(a) * 6.5, 4 + sin(a) * 3.4)
				end
				h:Rope(
					s.key .. "b" .. i,
					points,
					w * 0.8,
					if i % 2 == 0 then WHITE else s.colour,
					0.2 + s:Ramp(1, 1.7) * 0.7
				)
			end
			for i = 1, 5 do
				local far = head * (0.55 + i * 0.09)
				local p = s:Along(far, sin(i * 2.2 + s.t * 3) * 7, 2.5 + math.abs(sin(s.t * 6 + i)) * 4)
				h:Toy(
					s.key .. "p" .. i,
					"toon/gust_leaf",
					CFrame.new(p) * CFrame.Angles(s.t * 8 + i, i, s.t * 5),
					2.4,
					if i % 2 == 0 then s.glow else s.colour
				)
			end
		end
		if s:Every(0.12) and s.t < 0.9 then
			s:Burst("dust", s:Along(head, 0, 0.5), 2.5)
		end
	elseif s.size == 2 then
		-- A pillar that stays: whoever steps in rises to the roofs.
		local tall, share = 74, life(s, WAIT, 0.8)
		if share > 0 then
			twister(s, "u", s.from, 20 * share, tall * share, 7, w, 0.35)
			for i = 1, 8 do
				local u = (s.t * 0.32 + i / 8) % 1
				local a = u * 10 + i * 2
				local p = s.from + V(cos(a) * (15 + u * 9), u * tall, sin(a) * (15 + u * 9))
				h:Toy(
					s.key .. "p" .. i,
					"toon/gust_leaf",
					CFrame.new(p) * CFrame.Angles(s.t * 4 + i, i, s.t * 3),
					4 * share,
					if i % 2 == 0 then s.glow else s.colour
				)
			end
		end
		if s:Past(WAIT) then
			s:Burst("land", s.from, 5)
		end
	else
		s:Sky({ clouds = 0, dense = 0.2 }, 0.3, s.last)
		-- Wind as wide as the land: long bands that dive over the hills.
		for i = 1, 11 do
			local lane = (i - 6) * 95 + sin(i * 5) * 30
			local far = ((s.t * 170 + i * 137) % 1300) - 650
			local points = {}
			for j = 0, 9 do
				local x = far + j * 24
				points[j + 1] = s:Along(x, lane, 26 + (i % 4) * 26 + sin(x * 0.02 + i) * 14)
			end
			h:Rope(
				s.key .. "w" .. i,
				points,
				w * (1 - s:Ramp(s.last - 2, s.last)),
				if i % 2 == 0 then WHITE else s.colour,
				0.35
			)
		end
		for i = 1, 14 do
			local far = ((s.t * 120 + i * 97) % 700) - 200
			local p = s:Along(far, sin(i * 4.7) * 170, 20 + (i % 5) * 16 + sin(s.t * 2 + i) * 8)
			h:Toy(
				s.key .. "p" .. i,
				"toon/gust_leaf",
				CFrame.new(p) * CFrame.Angles(s.t * 3 + i, i, s.t * 2),
				13,
				if i % 3 == 0 then s.glow else s.colour
			)
		end
		if s:Past(0.3) then
			s:Shake(0.4)
		end
	end
end

-- ─── copy: sideways and double ───────────────────────────────────────────────────────

-- A pane of glass with a thick frame, w wide and tall high, standing on `at`.
local function pane(s: any, key: string, at: CFrame, wide: number, tall: number, w: number, see: number)
	local function p(x, y)
		return at * V(x * wide / 2, y * tall, 0)
	end
	s.hand:Rope(s.key .. key, { p(-1, 0), p(1, 0), p(1, 1), p(-1, 1), p(-1, 0) }, w, s.colour, see)
	s.hand:Rope(s.key .. key .. "x", { p(-0.7, 0.62), p(-0.2, 0.9) }, w * 0.8, WHITE, see)
end

function Shows.copy(s)
	local w = thick(s)
	local look = s.facing
	if s.size == 0 then
		local hit = s.hits[1]
		local at, tall = if hit then hit.at else s.to, if hit then max(3, hit.high * 1.2) else 3
		if s.t < 1.1 then
			local slide = s:Ramp(0.18, 0.55) * tall * 1.1
			pane(s, "a", CFrame.new(at) * look, tall, tall, w, s:Ramp(0.7, 1.1))
			pane(s, "b", CFrame.new(at) * look * CFrame.new(slide, 0, 0), tall, tall, w, s:Ramp(0.7, 1.1))
		end
		if s:Past(0.18) then
			s:Burst("ring", at + UP * tall / 2, 1)
			s:Flash(0.05)
		end
	elseif s.size == 1 then
		for i = 1, 5 do
			local when = WAIT + i * 0.14
			if s.t > when and s.t < 2 then
				local far = s.reach * i / 5
				pane(s, "f" .. i, CFrame.new(s:Along(far)) * look, 12, 13, w, 0.12 * i + s:Ramp(1.4, 2) * 0.5)
			end
			if s:Past(when) then
				s:Burst("ring", s:Along(s.reach * i / 5, 0, 6), 2)
			end
		end
	elseif s.size == 2 then
		-- A cabinet of mirrors opens around her.
		if s.t < 2.6 then
			local r = 28 + (s.reach * 0.62 - 28) * s:Ramp(WAIT, 1)
			for i = 1, 9 do
				local at = round(s, i, 9, r, s.t * 0.25)
				pane(s, "f" .. i, CFrame.lookAt(at, V(s.from.X, at.Y, s.from.Z)), 26, 34, w, s:Ramp(1.9, 2.6))
			end
		end
		if s:Past(0.3) then
			s:Flash(0.12)
		end
	else
		-- One pane as high as the clouds goes over the whole land; behind it everything is there twice.
		local far = -s.reach + 2 * s.reach * clamp((s.t - 0.3) / 3.2, 0, 1)
		if s.t < 3.8 then
			for i = 0, 2 do
				pane(
					s,
					"f" .. i,
					CFrame.new(s:Along(far - i * 46)) * look,
					520 - i * 60,
					230 - i * 24,
					w * 1.3,
					0.25 * i
				)
			end
		end
		if s:Past(0.3) or s:Past(3.5) then
			s:Flash(0.2)
		end
	end
end

-- ─── comet: an arc out of the sky, and warmth ────────────────────────────────────────

local CORE = { material = "Neon" }

local function fire(s: any, key: string, at: Vector3, r: number, tail: Vector3)
	s.hand:Ball(s.key .. key, at, r * (1 + sin(s.t * 21) * 0.04), rgb(0xFFC24A), CORE)
	s.hand:Ball(s.key .. key .. "o", at, r * 1.35, s.colour, { material = "Glass", see = 0.5 })
	for i = 1, 3 do
		local side = V(sin(i * 2.1 + s.t * 9), cos(i * 2.1 + s.t * 9), sin(i + s.t * 7)) * r * 0.5
		s.hand:Rope(
			s.key .. key .. "t" .. i,
			{ at + side, at + tail * 0.45 + side * 0.7, at + tail },
			r * 0.5,
			if i == 2 then rgb(0xFFD36B) else s.colour,
			0.15
		)
	end
end

function Shows.comet(s)
	local h = s.hand
	if s.size == 0 then
		local hit = s.hits[1]
		local goal = if hit then hit.at + UP * hit.high else s.to + UP * 0.6
		local u = clamp((s.t - 0.05) / 0.5, 0, 1)
		local a, m = s.mouth, s.mouth:Lerp(goal, 0.5) + UP * 7
		local at = a:Lerp(m, u):Lerp(m:Lerp(goal, u), u)
		if u < 1 then
			fire(s, "c", at, 0.4, (a - goal).Unit * 1.8 + UP)
		else -- it sits on its wick
			local flick = 1 + sin(s.t * 17) * 0.12
			h:Ball(s.key .. "c", goal + UP * 0.3, 0.36 * flick * life(s, 0), rgb(0xFFC24A), CORE)
			h:Loop(s.key .. "e", "embers", goal + UP * 0.5, 0.4)
		end
		if s:Past(0.55) then
			s:Burst("sparkle", goal, 0.5)
		end
	elseif s.size == 1 then
		-- Rolls along and leaves a warm bare lane.
		local far = s.reach * clamp((s.t - WAIT) / TRAVEL[2], 0, 1)
		if s.t < 1.4 then
			local back = (s:Along(max(0, far - 10)) - s:Along(far + 1)) + UP * 3
			fire(s, "c", s:Along(far, 0, 3), 2.8 * (1 - s:Ramp(0.95, 1.4)), back)
		end
		local fade = clamp(s.left / 2, 0, 1)
		for i = 1, 7 do
			local at = s.reach * (i - 0.5) / 7
			if far > at then
				h:Disc(
					s.key .. "w" .. i,
					CFrame.new(s:Along(at, sin(i * 3) * 1.4, 0.1)),
					6.6 * fade,
					0.24,
					s.colour:Lerp(rgb(0x7A3A1C), 0.35 + 0.1 * sin(s.t * 3 + i)),
					{ see = 0.35 }
				)
			end
		end
		h:Loop(s.key .. "e", "embers", s:Along(far * 0.6, 0, 1), 2, nil, 30)
	elseif s.size == 2 then
		local u = clamp(s.t / 0.75, 0, 1)
		local top = s.from + UP * (s.high + 14)
		if u < 1 then
			local a = s.from + V(150, 210, -110)
			local at = a:Lerp(top, u * u)
			fire(s, "c", at, 8, (a - top).Unit * 46)
		else
			-- It stays above her as a small sun; the dome of warmth goes over everything.
			local share = life(s, 0.75)
			fire(s, "c", top + UP * sin(s.t * 1.6) * 1.5, 7 * share, UP * 13 * share)
			h:Ball(
				s.key .. "dome",
				s.from,
				s.reach * s:Ramp(0.75, 1.7) * clamp(s.left, 0, 1),
				s.colour,
				{ material = "ForceField", see = 0 }
			)
			h:Loop(s.key .. "e", "embers", s.from + UP * 6, 5, nil, 60)
		end
		if s:Past(0.75) then
			s:Burst("impact", s.from, 5)
			s:Shake(0.5)
		end
	else
		-- A second sun. Night is day as long as it hangs.
		s:Sky(
			{ clock = 13, exposure = 0.12, stars = 0, wash = 0.3, air = rgb(0xFFE3A8), sunGlow = 1 },
			1.3,
			s.last
		)
		local u = clamp(s.t / 1.4, 0, 1)
		local home = s:Along(430, 0) -- ahead, where a Hill looks: over her head nobody would see it
		home = V(home.X, s.from.Y + 290, home.Z)
		local at = (home + V(620, 260, -420)):Lerp(home, u * (2 - u))
		local share = clamp(s.left / 2, 0, 1)
		fire(s, "c", at, 34 * share, V(100, 60, -70) * (1 - u * 0.8) * share)
		for i = 1, 8 do
			local a = i / 8 * 2 * pi + s.t * 0.2
			local dir = V(cos(a), sin(a), 0)
			h:Rope(
				s.key .. "ray" .. i,
				{ at + dir * 54 * share, at + dir * (76 + 9 * sin(s.t * 3 + i * 2)) * share },
				7 * share,
				rgb(0xFFD36B)
			)
		end
		if s:Past(1.4) then
			s:Flash(0.15, s.colour)
		end
	end
end

-- ─── bubble: up, round, and it bursts ────────────────────────────────────────────────

local SOAP = { rgb(0x9BE4FF), rgb(0xFFB8E8), rgb(0xC9FFB8), rgb(0xFFF0A0) }

local function soap(s: any, key: string, at: Vector3, r: number, index: number, solid: boolean?)
	if not solid then -- none is a curtain before the lens; those one stands on stay as they are
		r *= clamp(((s.eye - at).Magnitude / max(r, 0.1) - 1.5) / 2, 0, 1)
		if r < 0.05 then
			return
		end
	end
	local wobble = 1 + sin(s.t * 5 + index) * 0.03
	s.hand:Ball(
		s.key .. key,
		at,
		r * wobble,
		SOAP[index % 4 + 1],
		if solid then { material = "Glass", see = 0.55, solid = true } else GLASS
	)
	local eye = s.eye
	local to = (eye - at)
	local out = if to.Magnitude > 0.1 then to.Unit else UP
	s.hand:Ball(s.key .. key .. "h", at + out * r * 0.72 + UP * r * 0.55, r * 0.13, WHITE, CORE)
end

function Shows.bubble(s)
	if s.size == 0 then
		local hit = s.hits[1]
		local at = if hit then hit.at else s.to
		local r = if hit then clamp(hit.high * 0.75, 1.2, 4) else 1.3
		local up = 4 * s:Ramp(0.3, 2)
		if s.left > 0.12 then
			soap(s, "b", at + UP * (r * 0.8 + up + sin(s.t * 2) * 0.3), r * life(s, 0.05), 1)
		elseif s:Past(s.last - 0.12) then
			s:Burst("bubbles", at + UP * (r + up), 1)
		end
	elseif s.size == 1 then
		-- Seven steps, each a bit higher, and they carry.
		for i = 1, 7 do
			local when = WAIT + i * 0.1
			local share = life(s, when)
			if share > 0 then
				local at = s:Along(
					s.reach * (i - 0.3) / 7,
					sin(i * 2) * 1.5,
					1 + i * 3.1 + sin(s.t * 1.8 + i) * 0.25
				)
				soap(s, "s" .. i, at, 5 * share, i, true)
			end
			if s:Past(when) then
				s:Burst("bubbles", s:Along(s.reach * (i - 0.3) / 7, 0, i * 3), 1)
			end
		end
	elseif s.size == 2 then
		for i = 1, 11 do
			local when = 0.1 + (i % 4) * 0.16
			local r = 5 + (i * 7 % 5) * 1.7
			local at = round(s, i, 11, s.reach * (0.32 + (i % 3) * 0.24))
			local rise = 34 * (1 - math.exp(-max(0, s.t - when) * 0.5))
			local share = life(s, when, 0.7)
			if share > 0 then
				soap(s, "b" .. i, at + UP * (r + rise + sin(s.t + i * 2) * 1.6), r * share, i)
			end
		end
		if s:Past(0.1) then
			s:Burst("bubbles", s.from + UP * s.high / 2, 6)
		end
	else
		-- The water stands up: balls as large as houses, with fish in them.
		for i = 1, 13 do
			local r = 20 + (i * 7 % 5) * 6
			local a, far = i * 2.4, 90 + (i * 83 % 380)
			local ground = s:On(s.from.X + cos(a) * far, s.from.Z + sin(a) * far)
			local when = 0.3 + far / s.reach * 1.4
			local share = life(s, when, 1.4)
			if share > 0 then
				local at = ground
					+ UP * (r + 100 * (1 - math.exp(-(s.t - when) * 0.35)) + sin(s.t * 0.8 + i) * 5)
				soap(s, "b" .. i, at, r * share, i)
				if i <= 8 then
					local b = s.t * 0.9 + i
					local p = at + V(cos(b), sin(b * 1.7) * 0.3, sin(b)) * r * 0.45
					s.hand:Toy(
						s.key .. "f" .. i,
						"toon/fish",
						CFrame.new(p) * CFrame.Angles(0, -b, 0),
						r * 0.13 * share
					)
				end
			end
			if s:Past(when) then
				s:Burst("splash", ground, 9)
			end
		end
	end
end

-- ─── float: level rings below, no jerk ───────────────────────────────────────────────

local function halo(s: any, key: string, at: Vector3, r: number, w: number, see: number?)
	s.hand:Hoop(s.key .. key, CFrame.new(at) * FLAT, max(0.1, r), w, s.colour, 12, see)
end

function Shows.float(s)
	local h, w = s.hand, thick(s)
	if s.size == 0 then
		local hit = s.hits[1]
		local at = if hit then hit.at else s.to
		local lift = 1.4 * s:Ramp(0.1, 1.2) * clamp(s.left / 0.8, 0, 1)
		for i = 0, 2 do
			halo(s, "h" .. i, at + UP * (lift * (1 - i * 0.33) + 0.12), 1.7 - i * 0.35, w * 0.9, i * 0.25)
		end
	elseif s.size == 1 then
		-- A bridge of rings over whatever is there; it carries.
		local base = s.from.Y + 0.6
		for i = 1, 9 do
			local share = life(s, WAIT + i * 0.07, 0.5)
			if share > 0 then
				local flat = s:Along(s.reach * (i - 0.5) / 9)
				local at = V(flat.X, max(base, flat.Y + 0.6) + sin(s.t * 1.5 + i * 0.7) * 0.2, flat.Z)
				h:Disc(
					s.key .. "d" .. i,
					CFrame.new(at),
					5.7 * share,
					0.5,
					s.light,
					{ material = "Glass", see = 0.35, solid = true }
				)
				h:Hoop(s.key .. "h" .. i, CFrame.new(at - UP * 0.3) * FLAT, 5.7 * share, w, s.colour, 9)
			end
		end
	elseif s.size == 2 then
		for i = 0, 4 do
			local u = (s.t * 0.16 + i / 5) % 1
			local r = s.reach * (1 - u * 0.25) * s:Ramp(WAIT, 1.6) * (1 - i * 0.04)
			h:Hoop(
				s.key .. "h" .. i,
				CFrame.new(s.from + UP * (1 + u * 46)) * FLAT,
				max(1, r),
				w * sin(u * pi) + 0.1,
				s.colour,
				22,
				0.15 + u * 0.5
			)
		end
		for i = 1, 9 do
			local a = round(s, i, 9, s.reach * (0.3 + (i % 3) * 0.2), s.t * 0.05)
			h:Toy(
				s.key .. "f" .. i,
				"toon/flowers",
				CFrame.new(a + UP * (6 + (i % 3) * 5 + sin(s.t + i) * 1.4) * s:Ramp(0.3, 2.2))
					* CFrame.Angles(sin(s.t * 0.7 + i) * 0.3, s.t * 0.3, 0.2),
				1.3 * life(s, 0.2)
			)
		end
	else
		-- The land lets go: rings as wide as fields, stones, sheep and flowers a little above the grass, and there they stay.
		for i = 1, 9 do
			local a, far = i * 2.4, 70 + (i * 131 % 420)
			local ground = s:On(s.from.X + cos(a) * far, s.from.Z + sin(a) * far)
			local share = life(s, 0.3 + far / 420, 1.6)
			if share > 0 then
				local lift = (26 + (i % 3) * 14 + sin(s.t * 0.6 + i) * 4)
					* s:Ramp(0.4 + far / 420, 4.5)
					* clamp(s.left / 3, 0, 1)
				h:Hoop(
					s.key .. "h" .. i,
					CFrame.new(ground + UP * (lift - 3)) * FLAT,
					26 * share,
					w,
					s.colour,
					11,
					0.1
				)
				h:Toy(
					s.key .. "t" .. i,
					if i % 3 == 0 then "toon/sheep" elseif i % 3 == 1 then "toon/bale" else "toon/flowers",
					CFrame.new(ground + UP * lift)
						* CFrame.Angles(sin(s.t * 0.4 + i) * 0.25, i, cos(s.t * 0.3 + i) * 0.25),
					3 * share
				)
			end
		end
	end
end

-- ─── black hole: in, in windings ─────────────────────────────────────────────────────

local VOID = rgb(0x120626)

local function hole(s: any, key: string, at: Vector3, r: number, w: number)
	s.hand:Ball(s.key .. key, at, r, VOID, nil)
	local eye = CFrame.lookAt(at, s.eye)
	s.hand:Hoop(s.key .. key .. "r", eye, r * 1.12, w * 1.5, s.colour, 16)
	s.hand:Hoop(
		s.key .. key .. "d",
		CFrame.new(at) * CFrame.Angles(pi / 2 + 0.35, 0, 0.3) * CFrame.Angles(0, 0, s.t * 3),
		r * 1.75,
		w,
		s.light,
		14,
		0.2
	)
	-- Arms that wind inwards
	for i = 1, 3 do
		local points = {}
		for j = 0, 6 do
			local u = ((s.t * 1.1 + i / 3) % 1) + j * 0.07
			local a = i * 2.1 + u * 5
			local far = r * (1.1 + max(0, 1.25 - u) * 2.6)
			points[j + 1] = at + V(cos(a) * far, sin(a * 0.7 + i) * r * 0.5, sin(a) * far)
		end
		s.hand:Rope(s.key .. key .. "a" .. i, points, w, if i == 2 then s.light else s.colour, 0.1)
	end
end

function Shows.blackhole(s)
	local h, w = s.hand, thick(s)
	if s.size == 0 then
		local hit = s.hits[1]
		local at = (if hit then hit.at + UP * hit.high * 0.6 else s.to) + UP * 1.4
		if s.t < 1.5 then
			hole(s, "o", at, 0.75 * life(s, 0) * (1 - s:Ramp(1.2, 1.5)) + 0.02, w * 0.7)
		end
		if s:Past(1.45) then -- a burp, and a lost thing hops out
			s:Burst("sparkle", at, 0.8, s.colour)
		end
		if s.t > 1.45 and s.t < 2.6 then
			local u = (s.t - 1.45) / 1.15
			h:Toy(
				s.key .. "find",
				"toon/star",
				CFrame.new(at:Lerp(s.mouth, u) + UP * sin(u * pi) * 2.5) * CFrame.Angles(0, s.t * 6, 0),
				0.35
			)
		end
	elseif s.size == 1 then
		-- It travels, and the finds go after it like ducks.
		local u = clamp((s.t - WAIT) / 1.8, 0, 1)
		if s.t < 2.4 then
			hole(s, "o", s:Along(s.reach * u, 0, 5.5), 2.7 * life(s, 0) * (1 - s:Ramp(2, 2.4)) + 0.05, w)
			for i = 1, 5 do
				local v = max(0, s.t - WAIT - i * 0.16) / 1.8
				h:Toy(
					s.key .. "d" .. i,
					if i % 2 == 0 then "toon/star" else "toon/duck",
					CFrame.new(
						s:Along(
							s.reach * min(1, v),
							sin(i * 3 + s.t * 5) * 1.6,
							1.5 + math.abs(sin(s.t * 9 + i)) * 1.4
						)
					) * s.facing,
					0.9
				)
			end
		end
	elseif s.size == 2 then
		local share = life(s, 0.05, 0.6)
		local at = s.from + UP * (s.high + 20)
		if share > 0 then
			hole(s, "o", at, 9 * share, w)
			for i = 1, 14 do -- everything loose comes in and lies down in a neat ring
				local u = s:Ramp(0.3 + (i % 5) * 0.12, 1.7 + (i % 5) * 0.12)
				local r = s.reach * (1 - u) + 24 * u
				local a = i / 14 * 2 * pi + (1 - u) * 2.4
				local p = s:On(s.from.X + cos(a) * r, s.from.Z + sin(a) * r, 1 + sin(u * pi) * 13)
				h:Toy(
					s.key .. "g" .. i,
					({ "toon/star", "toon/duck", "toon/lolly", "toon/bale" })[i % 4 + 1],
					CFrame.new(p) * CFrame.Angles((1 - u) * 6, a, 0),
					({ 1.4, 1.5, 0.7, 0.6 })[i % 4 + 1] * clamp(s.left, 0, 1)
				)
			end
		end
		if s:Past(0.05) then
			s:Shake(0.3)
		end
	else
		s:Sky({ exposure = -0.35, colour = 0.1, tint = rgb(0xE6D8FF), stars = 0.7 }, 0.3, s.last)
		local ahead = s:Along(430, 0) -- in the picture, not over her head
		local at = V(ahead.X, s.from.Y + 300, ahead.Z)
		local share = life(s, 0.2, 1.6)
		if share > 0 then
			hole(s, "o", at, 62 * share, w * 1.4)
			for i = 1, 16 do -- what was lost all day comes down out of it
				local u = (s.t * 0.13 + i / 16) % 1
				local a, r = i * 2.4 + u * 3, 60 + u * 150
				local ground = s:On(s.from.X + cos(a) * r, s.from.Z + sin(a) * r)
				h:Toy(
					s.key .. "g" .. i,
					if i % 3 == 0 then "toon/hat" else "toon/star",
					CFrame.new(ground:Lerp(at, (1 - u) ^ 2) + UP * 3) * CFrame.Angles(s.t + i, s.t * 2, 0),
					6 * share
				)
			end
		end
	end
end

-- ─── slam: out, flat, and everything hops ────────────────────────────────────────────

function Shows.slam(s)
	local h, w = s.hand, thick(s)
	if s.size == 0 then
		local at = if s.hits[1] then s.hits[1].at else s.to
		if s.t > WAIT and s.t < 0.6 then
			h:Hoop(
				s.key .. "r",
				CFrame.new(at + UP * 0.2) * FLAT,
				0.4 + 3.6 * s:Ramp(WAIT, 0.6),
				w * 1.4,
				s.colour,
				14,
				s:Ramp(0.3, 0.6)
			)
		end
		if s:Past(WAIT) then
			s:Burst("dust", at, 0.7)
		end
	elseif s.size == 1 then
		-- Something as thick as a mole runs under the grass, straight on.
		if s:Past(WAIT) then
			s:Burst("land", s.from, 1.6)
			s:Shake(0.25)
		end
		local far = s.reach * clamp((s.t - WAIT) / TRAVEL[2], 0, 1)
		if far > 0 and s.t < 1.25 then
			for i = 0, 4 do
				local at = max(0, far - i * 5.5)
				local points = {}
				for j = 0, 6 do
					local x = (j / 3 - 1) * 8
					points[j + 1] = s:Along(
						at - math.abs(x) * 0.5,
						x,
						(3.6 - i * 0.6) * cos(x / 8 * pi / 2) * (1 - s:Ramp(1, 1.25))
					)
				end
				h:Rope(
					s.key .. "h" .. i,
					points,
					w * (2.6 - i * 0.35),
					if i == 0 then WHITE else s.colour,
					i * 0.16
				)
			end
			if s:Every(0.07) then
				s:Burst("dust", s:Along(far, 0, 0.4), 2)
			end
		end
	elseif s.size == 2 then
		if s:Past(WAIT) then
			s:Burst("impact", s.from, 7)
			s:Jolt(0.6)
			s:Shake(0.6)
		end
		for i = 0, 2 do
			local from = WAIT + i * 0.16
			local u = clamp((s.t - from) / TRAVEL[3], 0, 1)
			if u > 0 and u < 1 then
				h:Hoop(
					s.key .. "r" .. i,
					CFrame.new(s.from + UP * (1 + 3 * sin(u * pi))) * FLAT,
					6 + s.reach * u,
					w * (2.4 - i * 0.6) * (1 - u * 0.6),
					if i == 0 then WHITE else s.colour,
					26,
					u * 0.6
				)
			end
		end
	else
		if s:Past(WAIT) then
			s:Burst("impact", s.from, 22)
			s:Jolt(1)
			s:Shake(1)
		end
		for i = 0, 3 do
			local u = clamp((s.t - WAIT - i * 0.3) / TRAVEL[4], 0, 1)
			if u > 0 and u < 1 then
				local r, points = 20 + s.reach * u, {}
				for j = 0, 30 do -- it lies on the hills
					local a = j / 30 * 2 * pi
					points[j + 1] = s:On(s.from.X + cos(a) * r, s.from.Z + sin(a) * r, 4 + 14 * sin(u * pi))
				end
				h:Rope(
					s.key .. "r" .. i,
					points,
					w * (3 - i * 0.6) * (1 - u * 0.5),
					if i % 2 == 0 then WHITE else s.colour,
					u * 0.55
				)
			end
		end
		-- What sleeps under the grass opens an eye.
		for i = 1, 5 do
			local a, far = i * 1.257 + 0.5, 150 + (i % 2) * 110
			local at = s:On(s.from.X + cos(a) * far, s.from.Z + sin(a) * far, 7)
			local open = s:Ramp(1 + i * 0.25, 1.5 + i * 0.25) * clamp(s.left / 1, 0, 1)
			local shut = if (s.t + i * 1.3) % 4 < 0.16 then 0.1 else 1
			if open > 0.02 and i <= 5 then
				local look = CFrame.lookAt(at, V(s.eye.X, at.Y, s.eye.Z)) * CFrame.Angles(pi / 2, 0, 0)
				h:Disc(s.key .. "e" .. i, look, 15 * open * max(shut, 0.25), 2, rgb(0xFFF3C8), nil)
				h:Disc(
					s.key .. "p" .. i,
					look * CFrame.new(0, -1.2, 0),
					6.5 * open * max(shut, 0.25),
					2,
					rgb(0x2B2340),
					nil
				)
			end
		end
	end
end

-- ─── lasso: a loop, and it pulls to her ──────────────────────────────────────────────

local function noose(s: any, key: string, from: Vector3, at: CFrame, r: number, w: number)
	local slack = max(2, (at.Position - from).Magnitude * 0.12) * (1 - s:Ramp(0.95, 1.1))
	local points = {}
	for j = 0, 8 do
		local u = j / 8
		points[j + 1] = from:Lerp(at.Position + (from - at.Position).Unit * r, u) - UP * sin(u * pi) * slack
	end
	s.hand:Rope(s.key .. key .. "r", points, w, s.colour)
	s.hand:Hoop(s.key .. key .. "n", at, r, w * 1.15, s.light, 16)
end

function Shows.lasso(s)
	local h, w = s.hand, thick(s)
	if s.size <= 1 then
		local hit = s.hits[#s.hits]
		local goal = if hit then hit.at + UP * hit.high * 0.4 else s.to + UP * 0.6
		local wide = if hit then clamp(hit.high * 0.6, 1, 9) else ({ 1, 4 })[s.size + 1]
		local over = s.from + UP * s.high * 1.5
		if s.t < 0.5 then -- it whirls overhead
			noose(
				s,
				"l",
				s.mouth,
				CFrame.new(over) * CFrame.Angles(pi / 2 + sin(s.t * 22) * 0.35, 0, cos(s.t * 22) * 0.35),
				wide * s:Ramp(0, 0.25) + 0.1,
				w
			)
		elseif s.t < 2.3 then
			local u, pull = s:Ramp(0.5, 0.85), s:Ramp(1.05, 2)
			local near = s.mouth + (goal - s.mouth) * 0.22
			local at = over:Lerp(goal, u):Lerp(V(near.X, goal.Y, near.Z), pull)
				+ UP * sin(u * pi) * s.high * 0.8
			noose(
				s,
				"l",
				s.mouth,
				CFrame.new(at) * CFrame.Angles(pi / 2, 0, 0),
				wide * (1 - 0.35 * s:Ramp(0.85, 1.05)),
				w
			)
			if not hit then
				h:Toy(
					s.key .. "hat",
					if s.size == 0 then "toon/hat" else "toon/bale",
					CFrame.new(at - UP * 0.4) * CFrame.Angles(0, s.t * 2, 0),
					if s.size == 0 then 0.8 else 1
				)
			end
			if s:Every(0.1) and pull > 0 and pull < 1 then
				s:Burst("step", V(at.X, s:On(at.X, at.Z).Y, at.Z), if s.size == 0 then 0.5 else 2)
			end
		end
	elseif s.size == 2 then
		-- Round all of them, and they walk along.
		if s.t < 3 then
			local out = s:Ramp(0.1, 0.7) * (1 - 0.72 * s:Ramp(1.1, 2.8))
			local r = max(2, s.reach * out)
			local points = {}
			for j = 0, 26 do
				local a = j / 26 * 2 * pi
				points[j + 1] =
					s:On(s.from.X + cos(a) * r, s.from.Z + sin(a) * r, 5 + sin(a * 5 + s.t * 9) * 1.2)
			end
			h:Rope(s.key .. "ring", points, w * 1.2, s.colour)
			h:Rope(s.key .. "hold", { s.mouth, s.mouth:Lerp(points[1], 0.5) - UP * 3, points[1] }, w, s.light)
			for i = 1, 8 do
				local a = i / 8 * 2 * pi + 0.3
				local p = s:On(
					s.from.X + cos(a) * (r - 6),
					s.from.Z + sin(a) * (r - 6),
					math.abs(sin(s.t * 8 + i)) * 2
				)
				h:Toy(
					s.key .. "s" .. i,
					"toon/sheep",
					CFrame.lookAt(p, V(s.from.X, p.Y, s.from.Z)),
					1 * life(s, 0.5)
				)
			end
		end
	else
		-- Over the horizon, tight, and then something large comes nearer.
		local far = s.reach * 1.15 * s:Ramp(0.5, 1.6) - s.reach * 0.5 * s:Ramp(2.2, 7)
		if s.t < 8 then
			local at = s:Along(max(1, far), 0, 40)
			local slack = 120 * (1 - s:Ramp(1.6, 2.1))
			local points = {}
			for j = 0, 14 do
				local u = j / 14
				points[j + 1] = s.mouth:Lerp(at, u)
					+ UP
						* (sin(u * pi) * slack + (if s.t > 2.1
							then sin(u * 30 + s.t * 40) * 1.5 * (1 - s:Ramp(2.1, 2.8))
							else 0))
			end
			h:Rope(s.key .. "r", points, w * 2, s.colour)
			h:Hoop(s.key .. "n", CFrame.new(at) * FLAT, 105, w * 2, s.light, 22)
			h:Toy(
				s.key .. "isle",
				"toon/isle_root",
				CFrame.new(at + UP * (6 + sin(s.t * 2) * 3)),
				4.6 * s:Ramp(0.9, 1.6) * (1 - s:Ramp(7.4, 8))
			)
		end
		if s:Past(2.1) then
			s:Shake(0.5)
		end
	end
end

-- ─── slow cloud: level, flat below, straight rain ────────────────────────────────────

local function rain(s: any, key: string, at: Vector3, r: number, drops: number, tall: number, w: number)
	for i = 1, drops do
		local a, far = i * 2.4, r * ((i * 0.618) % 1) ^ 0.5
		local u = (s.t * 0.55 + i * 0.37) % 1 -- slowly: that is the joke
		local top = at + V(cos(a) * far, -tall * u, sin(a) * far)
		s.hand:Rope(
			s.key .. key .. i,
			{ top, top - UP * tall * 0.16 },
			w,
			if i % 2 == 0 then s.light else s.colour,
			0.15
		)
	end
end

local GREY = rgb(0xD7E2F5)

function Shows.cloud(s)
	local h, w = s.hand, thick(s)
	local share = life(s, WAIT, 0.6)
	if share <= 0 then
		return
	end
	if s.size == 0 then
		local hit = s.hits[1]
		local at = (if hit then hit.at + UP * hit.high else s.to) + UP * 3.4
		h:Toy(s.key .. "c", "toon/puffy", CFrame.new(at + V(sin(s.t) * 0.2, 0, 0)), 0.22 * share, GREY)
		rain(s, "d", at, 1.4, 7, 3.4, w * 0.6)
	elseif s.size == 1 then
		for i = 1, 6 do
			local p = s:Along(s.reach * (i - 0.4) / 6, sin(i * 2.3) * 3, 3 + sin(s.t * 0.8 + i) * 0.5)
			h:Toy(
				s.key .. "c" .. i,
				"toon/puffy",
				CFrame.new(p) * CFrame.Angles(0, i, 0),
				0.85 * life(s, WAIT + i * 0.1, 0.6),
				GREY
			)
		end
		h:Loop(s.key .. "m", "smoke", s:Along(s.reach / 2, 0, 1), 3, GREY, 40)
	elseif s.size == 2 then
		local top = s.from + UP * 78
		for i = 1, 8 do
			local a = i / 8 * 2 * pi
			local r = if i == 8 then 0 else s.reach * 0.55
			h:Toy(
				s.key .. "c" .. i,
				"toon/puffy",
				CFrame.new(top + V(cos(a) * r, sin(i * 5) * 3 + sin(s.t * 0.7 + i) * 1.5, sin(a) * r))
					* CFrame.Angles(0, i * 1.3, 0),
				5.2 * share,
				GREY
			)
		end
		rain(s, "d", top, s.reach * 0.85, 34, 78, w * 0.7)
		h:Loop(s.key .. "s", "splash", s.from + UP, 2, nil, 140)
	else
		s:Sky("storm", 0.2, s.last)
		-- A lid of clouds: over the eye, never round it, and most of them out where a Hill looks.
		local lid = max(s.from.Y + 200, s.eye.Y + 60)
		for i = 1, 14 do
			local far = 250 + (i * 197 % 520)
			local aside = ((i * 0.618) % 1 - 0.5) * (300 + far * 1.1) + sin(s.t * 0.2 + i) * 12
			local at = s:Along(far - 60, aside)
			h:Toy(
				s.key .. "c" .. i,
				"toon/puffy",
				CFrame.new(at.X, lid + 14 * 5 + (i % 3) * 16, at.Z) * CFrame.Angles(0, i, 0),
				14 * life(s, WAIT + far / 700, 1),
				GREY
			)
		end
		-- The rain falls where one looks.
		local e = s.eye
		rain(s, "d", V(e.X, e.Y + 60, e.Z) + s.gaze * 90, 95, 40, 110, 0.5)
	end
end

-- ─── bloom: out of the ground ────────────────────────────────────────────────────────

local BUDS = {
	"toon/flowers",
	"toon/daisies",
	"toon/sunflower",
	"toon/daisies_pink",
	"toon/lolly",
	"toon/daisies_blue",
}

-- 0..1: how much room there is for something `scale` large. Nothing grows into the camera, nor between it and the middle of the show.
local function room(s: any, at: Vector3, scale: number): number
	local away = V(at.X - s.eye.X, 0, at.Z - s.eye.Z)
	local free = clamp(away.Magnitude / (scale * 6) - 1, 0, 1)
	local to = V(s.from.X - s.eye.X, 0, s.from.Z - s.eye.Z)
	if to.Magnitude > 1 then
		local way = to.Unit
		local along = away:Dot(way)
		if along > 0 and along < to.Magnitude then
			local side = (away - way * along).Magnitude
			free = min(free, clamp(side / (scale * 2.5) - 1, 0, 1))
		end
	end
	return free
end

local function sprout(s: any, key: string, at: Vector3, index: number, when: number, scale: number)
	local share = life(s, when, 0.55) * room(s, at, scale)
	if share > 0.02 then
		local size = ({ 1, 1.1, 0.62, 1.1, 0.55, 1.1 })[index % 6 + 1]
		s.hand:Toy(
			s.key .. key,
			BUDS[index % 6 + 1],
			CFrame.new(at - UP * (1 - min(1, share)) * scale)
				* CFrame.Angles(0, index * 1.7 + (1 - min(1, share)) * 3, sin(s.t * 2 + index) * 0.05),
			scale * size * share
		)
	end
	if s:Past(when) then
		s:Burst("petals", at + UP * scale, scale * 0.7, if index % 2 == 0 then s.glow else nil)
	end
end

function Shows.bloom(s)
	local h, w = s.hand, thick(s)
	if s.size == 0 then
		local at = if s.hits[1] then s.hits[1].at else s.to
		sprout(s, "f", at, 0, WAIT, 0.8)
		if s.t < 0.8 then
			h:Hoop(
				s.key .. "g",
				CFrame.new(at + UP * 0.15) * FLAT,
				1.8 * s:Ramp(0, 0.5),
				w,
				s.colour,
				10,
				s:Ramp(0.4, 0.8)
			)
		end
	elseif s.size == 1 then
		-- A vine: along the ground, and up whatever stands at its end.
		local grow = clamp((s.t - WAIT) / 1.1, 0, 1)
		local hit = s.hits[#s.hits]
		local climb = if hit and hit.high > 10 then hit.high else 0
		local long = if climb > 0 then hit.share * s.reach else s.reach
		local fade = clamp(s.left / 0.5, 0, 1)
		for strand = 1, 2 do
			local points = {}
			for j = 0, 16 do
				local far = (long + climb) * grow * j / 16
				local side = sin(far * 0.16 + strand * pi) * 2.4
				if far <= long then
					points[j + 1] = s:Along(far, side, 0.7 + math.abs(cos(far * 0.16 + strand * pi)) * 1.2)
				else
					points[j + 1] = s:Along(long, side, 0.7 + far - long)
				end
			end
			h:Rope(s.key .. "v" .. strand, points, w * 1.7 * fade, if strand == 1 then s.colour else s.deep)
		end
		for i = 1, 11 do
			local far = (long + climb) * (i - 0.4) / 11
			local up = max(0, far - long)
			sprout(s, "b" .. i, s:Along(min(far, long), sin(i * 2.3) * 3, up), i, WAIT + 1.1 * i / 11, 1.5)
		end
	elseif s.size == 2 then
		local r = s.reach * clamp((s.t - WAIT) / 1.4, 0, 1)
		if r < s.reach then
			h:Hoop(s.key .. "g", CFrame.new(s.from + UP * 0.8) * FLAT, r + 1, w * 1.6, s.colour, 26)
		end
		for i = 1, 26 do -- wave after wave
			local wave = i % 3 + 1
			local at = round(s, i, 26, 18 + s.reach * 0.27 * wave + (i % 2) * 8)
			sprout(s, "b" .. i, at, i, WAIT + 1.4 * wave / 3.4 + (i % 5) * 0.04, 5)
		end
	else
		-- Spring runs over the land from her feet.
		s:Sky({ shift = rgb(0xFFE6F2), colour = 0.14, air = rgb(0xE6FFD8) }, 0.4, s.last)
		local u = clamp((s.t - WAIT) / TRAVEL[4], 0, 1)
		if u < 1 then
			for i = 0, 1 do
				local r, points = max(2, s.reach * u - i * 26), {}
				for j = 0, 30 do
					local a = j / 30 * 2 * pi
					points[j + 1] = s:On(s.from.X + cos(a) * r, s.from.Z + sin(a) * r, 5)
				end
				h:Rope(s.key .. "g" .. i, points, w * 2.6, if i == 0 then s.colour else s.glow, i * 0.3)
			end
		end
		for i = 1, 32 do
			local a, far = i * 2.4, 46 + ((i * 0.618) % 1) * 400
			sprout(
				s,
				"b" .. i,
				s:On(s.from.X + cos(a) * far, s.from.Z + sin(a) * far),
				i,
				WAIT + TRAVEL[4] * far / s.reach,
				15
			)
		end
	end
end

-- ─── echo: out, and back ─────────────────────────────────────────────────────────────

-- How far a wave is that goes out and comes back: 0, 1, 0.
local function there(s: any, from: number, long: number): (number, boolean)
	local u = (s.t - from) / long
	if u <= 0 or u >= 2 then
		return 0, false
	end
	return if u < 1 then u else 2 - u, true
end

function Shows.echo(s)
	local h, w = s.hand, thick(s)
	if s.size <= 1 then
		local long = if s.size == 0 then 0.45 else TRAVEL[2]
		local far = if s.size == 0 then (s.to - s.from).Magnitude else s.reach
		for i = 0, 3 do
			local u, on = there(s, WAIT + i * 0.11, long)
			if on then
				local back = s.t > WAIT + i * 0.11 + long
				local wide = (if s.size == 0 then 0.7 else 3) + far * u * 0.14
				local at = CFrame.new(s:Along(far * u, 0, s.high * 0.5 + wide * 0.4)) * s.facing
				local points = {}
				for j = 0, 8 do -- an open arc, like a sound on paper
					local a = (j / 8 - 0.5) * 2.3 + pi / 2
					points[j + 1] = at
						* V(
							cos(a) * wide,
							sin(a) * wide - wide * 0.4,
							(if back then 1 else -1) * sin(a) * wide * 0.4
						)
				end
				h:Rope(
					s.key .. "a" .. i,
					points,
					w * (1 - i * 0.12),
					if back then s.light else s.colour,
					i * 0.15
				)
			end
		end
	elseif s.size == 2 then
		for i = 0, 3 do
			local u, on = there(s, WAIT + i * 0.17, TRAVEL[3] + 0.2)
			if on then
				h:Hoop(
					s.key .. "a" .. i,
					CFrame.new(s.from + UP * (6 + u * 5)) * FLAT,
					5 + s.reach * u,
					w * (1.3 - i * 0.2),
					if s.t > WAIT + i * 0.17 + 1 then s.light else s.colour,
					26,
					i * 0.15
				)
			end
		end
	else
		-- The Hills answer one after the other: a column of rings and a heart that beats through the ground.
		for i = 0, 1 do
			local u, on = there(s, WAIT + i * 0.35, TRAVEL[4])
			if on then
				local r, points = 20 + s.reach * u, {}
				for j = 0, 26 do
					local a = j / 26 * 2 * pi
					points[j + 1] = s:On(s.from.X + cos(a) * r, s.from.Z + sin(a) * r, 12)
				end
				h:Rope(
					s.key .. "a" .. i,
					points,
					w * 1.8,
					if s.t > WAIT + TRAVEL[4] then s.light else s.colour,
					i * 0.25
				)
			end
		end
		for index, hill in s.hills do
			local when = 2.2 + index * 0.9
			if s.t > when then
				local beat = 1 + 0.16 * max(0, sin((s.t - when) * 5)) ^ 4
				local fade = clamp(s.left / 2, 0, 1) * s:Ramp(when, when + 0.5)
				h:Ball(
					s.key .. "heart" .. index,
					hill,
					24 * beat * fade,
					s.colour,
					{ material = "Neon", see = 0.25 }
				)
				for i = 0, 2 do
					local u = ((s.t - when) * 0.35 + i / 3) % 1
					h:Hoop(
						s.key .. "c" .. index .. i,
						CFrame.new(hill + UP * (20 + u * 170)) * FLAT,
						34 + u * 60,
						w * (1 - u) * fade + 0.1,
						s.light,
						11,
						u * 0.8
					)
				end
			end
			if s:Past(when) then
				s:Shake(0.25)
			end
		end
	end
end

return Shows
