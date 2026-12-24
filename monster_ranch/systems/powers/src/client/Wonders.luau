--!native
--[[
	Wonders: the picture of each of the twelve meetings (README, A), drawn over the show of the power it counts as. The same `s` as in Shows.

		Wonders[meet](s, r)          r = Wonders.size(size): how large the thing in the middle is, in studs
		Wonders.Draw(s, meet)

	Each is one thing one recognises by its outline: glasses, a sun in a ball, a funnel, a frame, a face, a net, a boot, a duck, corn, floss,
	pins, a mirror ball.
]]

local Wonders = {
	-- These need the show of their power round them: thunder, a meadow for the petals, soap bubbles, the wave under the pins.
	WITH = { storm = true, tornado = true, popcorn = true, bath = true, strike = true },
}

local V = Vector3.new
local sin, cos, min, max, clamp, pi, floor =
	math.sin, math.cos, math.min, math.max, math.clamp, math.pi, math.floor
local UP = Vector3.yAxis
local FLAT = CFrame.Angles(pi / 2, 0, 0)
local WHITE, INK = Color3.new(1, 1, 1), Color3.fromRGB(38, 30, 52)
local PINK, SKY, ROSE =
	Color3.fromRGB(255, 150, 205), Color3.fromRGB(150, 225, 255), Color3.fromRGB(255, 90, 140)
local SUN, GOLD = Color3.fromRGB(255, 150, 40), Color3.fromRGB(255, 208, 64)
local LEAF = Color3.fromRGB(95, 212, 90)
local GLASS = { material = "Glass", see = 0.5 }
local COLOURS = { ROSE, SKY, LEAF, Color3.fromRGB(190, 130, 255), WHITE }

function Wonders.size(size: number): number
	return ({ 2, 5, 14, 46 })[size + 1]
end

-- Pops up, stays, shrinks away: 0 to 1 and a little over.
local function life(s: any, from: number): number
	local u = clamp((s.t - from) / 0.4, 0, 1)
	return (if u <= 0 then 0 else 1 - (1 - u) ^ 2 * cos(u * 7)) * clamp(s.left / 0.5, 0, 1)
end

local function middle(s: any, r: number): Vector3
	return s.from + UP * (s.high * 0.5 + r * 1.9)
end

-- A frame that looks at the eye, upright.
local function faced(s: any, at: Vector3): CFrame
	local flat = V(s.eye.X, at.Y, s.eye.Z)
	return if (flat - at).Magnitude > 0.1 then CFrame.lookAt(at, flat) else CFrame.new(at)
end

-- Two eyes and a smile on a ball of radius r; sleepy = closed ones.
local function face(s: any, key: string, frame: CFrame, r: number, sleepy: boolean?)
	for side = -1, 1, 2 do
		if sleepy then
			local points = {}
			for j = 0, 4 do
				local a = pi * (1.1 + 0.8 * j / 4)
				points[j + 1] = frame
					* V(side * r * 0.36 + cos(a) * r * 0.16, r * 0.16 + sin(a) * r * 0.12, -r * 0.96)
			end
			s.hand:Rope(s.key .. key .. "eye" .. side, points, r * 0.06, INK)
		else
			s.hand:Ball(
				s.key .. key .. "eye" .. side,
				frame * V(side * r * 0.34, r * 0.14, -r * 0.88),
				r * 0.13,
				INK
			)
			s.hand:Ball(
				s.key .. key .. "shine" .. side,
				frame * V(side * r * 0.34 - r * 0.04, r * 0.2, -r * 0.99),
				r * 0.045,
				WHITE
			)
		end
		s.hand:Ball(
			s.key .. key .. "cheek" .. side,
			frame * V(side * r * 0.6, -r * 0.12, -r * 0.74),
			r * 0.12,
			ROSE
		)
	end
	local smile = {}
	for j = 0, 6 do
		local a = pi * (1.15 + 0.7 * j / 6)
		smile[j + 1] = frame * V(cos(a) * r * 0.26, -r * 0.02 + sin(a) * r * 0.24, -r * 0.98)
	end
	s.hand:Rope(s.key .. key .. "smile", smile, r * 0.06, INK)
end

-- A puff of balls: the body of a cloud.
local function puff(s: any, key: string, frame: CFrame, r: number, colour: Color3, look: any?)
	for i = 1, 5 do
		local a = (i - 3) * 0.62
		local size = r * (if i == 3 then 0.72 else 0.5 + 0.06 * sin(s.t * 2 + i))
		s.hand:Ball(
			s.key .. key .. i,
			frame * V(sin(a) * r * 0.95, cos(a) * r * 0.32 - r * 0.2, 0),
			size,
			colour,
			look
		)
	end
end

-- 1  the cloud with dark glasses; it swells, sneezes, and is thin
function Wonders.storm(s, r)
	local share = life(s, 0)
	local beat = s.t % 2.6
	local swell = if beat > 1.7 and beat < 2.2 then 1 + (beat - 1.7) * 0.6 else 1
	local size = r * share * swell
	if size < 0.1 then
		return
	end
	local frame = faced(s, middle(s, r))
	puff(s, "storm", frame, size, Color3.fromRGB(120, 128, 176))
	for side = -1, 1, 2 do
		s.hand:Disc(
			s.key .. "glass" .. side,
			frame * CFrame.new(side * size * 0.32, 0, -size * 0.74) * FLAT,
			size * 0.25,
			size * 0.08,
			INK
		)
	end
	s.hand:Rope(
		s.key .. "bow",
		{ frame * V(-size * 0.5, size * 0.1, -size * 0.76), frame * V(size * 0.5, size * 0.1, -size * 0.76) },
		size * 0.08,
		INK
	)
	if beat > 2.2 then
		for i = 1, 3 do
			local a = i * 2.1 + floor(s.t / 2.6)
			s.hand:Bolt(
				s.key .. "sneeze" .. i,
				frame.Position - UP * size * 0.5,
				s:On(s.from.X + cos(a) * r * 1.6, s.from.Z + sin(a) * r * 1.6),
				r * 0.3,
				r * 0.09,
				s.light,
				6
			)
		end
	end
	if s:Every(2.6) then
		s:Burst("sparkle", frame.Position, r * 0.4)
	end
end

-- 2  a small sun in a soap ball
function Wonders.sun(s, r)
	local share = life(s, 0)
	if share < 0.05 then
		return
	end
	local at = middle(s, r) + UP * sin(s.t * 1.4) * r * 0.2
	local size = r * 0.6 * share
	s.hand:Ball(s.key .. "sun", at, size, GOLD)
	face(s, "sun", faced(s, at) * CFrame.Angles(0, 0, sin(s.t * 1.8) * 0.16), size)
	s.hand:Ball(s.key .. "skin", at, r * (0.98 + 0.03 * sin(s.t * 5)) * share, SKY, GLASS)
	for i = 1, 8 do
		local a = i / 8 * 2 * pi + s.t * 0.5
		local frame = faced(s, at)
		local way = frame:VectorToWorldSpace(V(cos(a), sin(a), 0))
		s.hand:Rope(
			s.key .. "ray" .. i,
			{ at + way * r * 1.15 * share, at + way * r * (1.4 + 0.12 * sin(s.t * 6 + i)) * share },
			r * 0.14,
			if i % 2 == 0 then SUN else GOLD
		)
	end
end

-- 3  a funnel of petals, wide at the top
function Wonders.tornado(s, r)
	local share = life(s, 0)
	for i = 1, 8 do
		local u = (i - 0.5) / 8
		local sway = V(sin(s.t * 1.8 + u * 3), 0, cos(s.t * 1.5 + u * 3)) * r * 0.3 * u
		local frame = CFrame.new(s.from + UP * u * r * 4.4 * share + sway)
			* CFrame.Angles(0, -s.t * 5 + i, 0)
			* FLAT
		s.hand:Hoop(
			s.key .. "wind" .. i,
			frame,
			max(0.1, r * (0.15 + u * u * 1.9) * share),
			r * 0.13,
			if i % 3 == 0 then WHITE elseif i % 3 == 1 then PINK else LEAF,
			10,
			0.2
		)
	end
	for i = 1, 9 do
		local u = (s.t * 0.35 + i / 9) % 1
		local a = s.t * 5 + i * 2.2
		local far = r * (0.3 + u * 1.2)
		s.hand:Toy(
			s.key .. "petal" .. i,
			"toon/flowers",
			CFrame.new(s.from + V(cos(a) * far, u * r * 4.4, sin(a) * far)) * CFrame.Angles(a, a, 0),
			r * 0.085 * share
		)
	end
end

-- 4  a picture frame that snaps shut on the scene, with a flash
function Wonders.cheese(s, r)
	local close = 1 + 1.4 * (1 - clamp(s.t / 0.5, 0, 1)) ^ 2
	local share = life(s, 0)
	local frame = faced(s, middle(s, r))
	local w, h = r * 1.7 * close * share, r * 1.2 * close * share
	for i, corner in { { -1, -1 }, { 1, -1 }, { 1, 1 }, { -1, 1 } } do
		local x, y = corner[1], corner[2]
		s.hand:Rope(s.key .. "frame" .. i, {
			frame * V(x * w, y * h * 0.5, 0),
			frame * V(x * w, y * h, 0),
			frame * V(x * w * 0.5, y * h, 0),
		}, r * 0.13, WHITE)
	end
	s.hand:Hoop(s.key .. "lens", frame, max(0.1, r * 0.42 * share), r * 0.1, PINK, 12)
	if s:Past(0.5) then
		s:Flash(0.3)
		s:Burst("sparkle", frame.Position, r * 0.4, WHITE)
	end
end

-- 5  it has swallowed the sun: a round face that swells, looks unwell, and then stars come out
function Wonders.burp(s, r)
	local share, beat = life(s, 0), s.t % 3
	local out = beat > 2 and beat < 2.7
	local size = r * share * (if out then 0.86 else 1 + 0.14 * min(1, beat / 2) + 0.03 * sin(s.t * 9))
	if size < 0.1 then
		return
	end
	local frame = faced(s, middle(s, r))
	s.hand:Ball(s.key .. "face", frame.Position, size * 0.85, INK)
	s.hand:Hoop(s.key .. "rim", frame, size * 1.05, r * 0.12, Color3.fromRGB(170, 100, 255), 16)
	for side = -1, 1, 2 do
		s.hand:Ball(
			s.key .. "white" .. side,
			frame * V(side * size * 0.3, size * 0.25, -size * 0.75),
			size * 0.2,
			WHITE
		)
		s.hand:Ball(
			s.key .. "pupil" .. side,
			frame * V(side * size * 0.3, size * (0.25 - 0.06), -size * 0.92),
			size * 0.09,
			INK
		)
	end
	s.hand:Ball(
		s.key .. "mouth",
		frame * V(0, -size * 0.3, -size * 0.72),
		size * (if out then 0.3 else 0.1),
		ROSE
	)
	if out and s:Every(0.12) then
		s:Burst("skyburst", frame * V(0, -size * 0.3, -size * 1.2), r * 0.05, COLOURS[floor(s.t * 8) % 5 + 1])
	end
end

-- 6  a trampoline: a sheet on a rim that dents and throws rings up
function Wonders.boing(s, r)
	local share = life(s, 0)
	local dent = sin(s.t * 7) * 0.5 * math.exp(-(s.t % 1.6) * 1.5)
	local wide = r * 2 * share
	if wide < 0.1 then
		return
	end
	s.hand:Hoop(s.key .. "rim", CFrame.new(s.from + UP * r * 0.55) * FLAT, wide, r * 0.16, ROSE, 18)
	for i = 0, 5 do
		local a = i / 6 * pi
		local way = V(cos(a), 0, sin(a)) * wide
		local at = s.from + UP * r * 0.55
		s.hand:Rope(s.key .. "net" .. i, { at - way, at + UP * dent * r, at + way }, r * 0.05, WHITE, 0.2)
	end
	for i = 1, 3 do
		local u = (s.t / 1.6 + i / 3) % 1
		s.hand:Ball(
			s.key .. "hop" .. i,
			s.from + V(cos(i * 2.1) * r, r * 0.8 + sin(u * pi) * r * 2.6, sin(i * 2.1) * r),
			r * 0.22 * share,
			COLOURS[i]
		)
	end
end

-- 7  the rope comes up with a net, a boot and a duck in it
function Wonders.catch(s, r)
	local share = life(s, 0)
	local up = clamp(s.t / 1.2, 0, 1)
	up = up * up * (3 - 2 * up)
	local top = s.from + UP * (s.high * 0.4 + r * (0.6 + 2.6 * up))
	local swing = V(sin(s.t * 1.6), 0, 0) * r * 0.4 * up
	local bag = top - UP * r * 1.2 + swing
	s.hand:Rope(s.key .. "line", { top + UP * r * 1.6, top, bag + UP * r * 0.8 }, r * 0.08, s.light)
	for i = 1, 6 do
		local a = i / 6 * 2 * pi
		local points = {}
		for j = 0, 4 do
			local v = j / 4 * pi * 0.92
			points[j + 1] = bag + V(cos(a) * sin(v), cos(v), sin(a) * sin(v)) * r * 0.85 * share
		end
		s.hand:Rope(s.key .. "mesh" .. i, points, r * 0.05, WHITE)
	end
	local turn = CFrame.Angles(0, s.t, 0)
	s.hand:Toy(
		s.key .. "duck",
		"toon/duck",
		CFrame.new(bag + V(r * 0.25, -r * 0.2, 0)) * turn,
		r * 0.13 * share
	)
	-- The boot: a shaft and a toe.
	local boot = CFrame.new(bag - V(r * 0.3, r * 0.1, 0)) * turn
	local brown = Color3.fromRGB(140, 84, 58)
	s.hand:Disc(
		s.key .. "shaft",
		boot * CFrame.new(0, r * 0.12, 0),
		r * 0.17 * share,
		r * 0.55 * share,
		brown
	)
	s.hand:Ball(s.key .. "toe", boot * V(0, -r * 0.14, -r * 0.18), r * 0.2 * share, brown)
end

-- 8  a tub of foam, and a duck that rides on it
function Wonders.bath(s, r)
	local share = life(s, 0)
	for i = 1, 9 do
		local a = i / 9 * 2 * pi
		local far = r * (if i % 2 == 0 then 1.25 else 0.8)
		local size = r * (0.42 + 0.08 * sin(s.t * 2 + i * 1.7)) * share
		s.hand:Ball(
			s.key .. "foam" .. i,
			s.from + V(cos(a) * far, r * 0.25, sin(a) * far),
			size,
			if i % 3 == 0 then SKY else WHITE
		)
	end
	local bob = sin(s.t * 2.2)
	s.hand:Toy(
		s.key .. "duck",
		"toon/duck",
		CFrame.new(s.from + UP * (s.high * 0.2 + r * (0.95 + bob * 0.08)))
			* CFrame.Angles(bob * 0.08, s.t * 0.7, bob * 0.12),
		r * 0.3 * share
	)
	for i = 1, 5 do
		local u = (s.t * 0.3 + i / 5) % 1
		s.hand:Ball(
			s.key .. "pop" .. i,
			s.from + V(sin(i * 4 + s.t) * r, r * (0.8 + u * 3), cos(i * 3) * r),
			r * 0.16 * (1 - u * 0.4) * share,
			SKY,
			GLASS
		)
	end
end

-- 9  corn that jumps: each a white knot of three balls, up in an arc and down
function Wonders.popcorn(s, r)
	local share = life(s, 0)
	for i = 1, 8 do
		local time = s.t * 0.9 + i * 0.37
		local u, n = time % 1, floor(time)
		local a = (i * 2.4 + n * 1.9) % (2 * pi)
		local far = r * (0.3 + u * 1.5)
		local at = s.from + V(cos(a) * far, r * 0.3 + sin(u * pi) * r * (2 + (i % 3) * 0.6), sin(a) * far)
		for j = 1, 3 do
			local b = j * 2.1 + time * 5
			s.hand:Ball(
				s.key .. "corn" .. i .. j,
				at + V(cos(b), sin(b), sin(b * 0.7)) * r * 0.13,
				r * 0.18 * share,
				if j == 1 then Color3.fromRGB(255, 244, 205) else WHITE
			)
		end
	end
	if s:Every(0.22) and s.t < 4 then
		s:Burst("feathers", s.from + UP * r * 0.6, r * 0.12, WHITE)
	end
end

-- 10  pink floss, spun round a stick: a heap that grows from below, dozes and is turned slowly
function Wonders.floss(s, r)
	local share = life(s, 0)
	local foot = s.from + UP * s.high * 0.5
	local spin = clamp(s.t / 1.8, 0, 1)
	local frame = faced(s, foot) * CFrame.Angles(0, 0, sin(s.t * 1.5) * 0.06)
	s.hand:Rope(s.key .. "stick", { frame * V(0, -r * 0.2, 0), frame * V(0, r * 1.4, 0) }, r * 0.2, WHITE)
	for i, row in { { 1.5, 0.74 }, { 2.15, 0.98 }, { 2.95, 0.78 }, { 3.55, 0.5 }, { 3.95, 0.26 } } do
		local grow = clamp(spin * 5 - i + 1, 0, 1) * share
		if grow > 0.02 then
			local size = r * row[2] * grow
			local colour = if i % 2 == 0 then PINK else Color3.fromRGB(255, 188, 224)
			s.hand:Ball(s.key .. "puff" .. i, frame * V(0, r * row[1], 0), size, colour)
			if i <= 3 then -- it is fluffy, not a snowman
				for k = 1, 4 do
					local a = k / 4 * 2 * pi + s.t * 0.9 + i
					s.hand:Ball(
						s.key .. "fluff" .. i .. k,
						frame * V(cos(a) * size * 0.62, r * row[1] - size * 0.12, sin(a) * size * 0.62),
						size * 0.56,
						if (i + k) % 2 == 0 then PINK else Color3.fromRGB(255, 188, 224)
					)
				end
			end
		end
	end
	if spin >= 0.5 and share > 0.05 then
		face(s, "floss", frame * CFrame.new(0, r * 2.2, -r * 0.24), r * 0.98 * share, true)
	end
	local points = {}
	for j = 0, 14 do -- the thread that is still being spun
		local u = j / 14
		local a = u * 9 - s.t * 8
		local far = r * (1.2 + u * 1.1)
		points[j + 1] = foot + V(cos(a) * far, r * (1.3 + 2.4 * spin) + sin(u * 3) * r * 0.5, sin(a) * far)
	end
	if spin < 1 then
		s.hand:Rope(s.key .. "thread", points, r * 0.07, PINK)
	end
end

-- 11  ten pins, and a ball on a rope that goes through them
function Wonders.strike(s, r)
	local HIT = 0.85
	local share = life(s, 0)
	local ahead, aside = s.flat, s.aside
	local n = 0
	for row = 0, 3 do
		for i = 0, row do
			n += 1
			local foot = s.from + ahead * r * (1.5 + row * 0.62) + aside * (i - row / 2) * r * 0.72
			local when = HIT + row * 0.07
			local u = clamp((s.t - when) / 1.1, 0, 1)
			local frame = CFrame.new(
				foot
					+ ahead * u * r * 2.2
					+ aside * (i - row / 2) * u * r * 1.8
					+ UP * sin(u * pi) * r * (1.3 + (n % 3) * 0.5)
			) * CFrame.Angles(u * 9 + n, 0, u * 7)
			if u <= 0 then
				frame = CFrame.new(foot)
			end
			if u < 1 then
				s.hand:Disc(
					s.key .. "pin" .. n,
					frame * CFrame.new(0, r * 0.38, 0),
					r * 0.2 * share,
					r * 0.76 * share,
					WHITE
				)
				s.hand:Ball(
					s.key .. "head" .. n,
					frame * V(0, r * 0.9, 0),
					r * 0.17 * share,
					if n % 2 == 0 then ROSE else WHITE
				)
			end
		end
	end
	local u = clamp(s.t / HIT, 0, 1.6)
	local ball = s.from + ahead * r * (-1.4 + 2.6 * u * u) + UP * r * 0.5
	if s.t < HIT * 1.6 then
		s.hand:Ball(s.key .. "ball", ball, r * 0.5, INK)
		s.hand:Rope(
			s.key .. "rope",
			{ ball, ball - ahead * r * 1.2 + UP * r * 0.5, ball - ahead * r * 2.2 + UP * r * 1.4 },
			r * 0.09,
			s.colour
		)
	end
	if s:Past(HIT) then
		s:Burst("impact", ball, r * 0.4)
		s:Shake(0.25 + s.size * 0.12)
	end
end

-- 12  a mirror ball, and spots of light that run over the ground
function Wonders.disco(s, r)
	local share = life(s, 0)
	if share < 0.05 then
		return
	end
	local at = middle(s, r) + UP * r * 0.6
	s.hand:Ball(s.key .. "mirror", at, r * 0.7 * share, Color3.fromRGB(214, 226, 240), { material = "Metal" })
	s.hand:Rope(s.key .. "wire", { at + UP * r * 0.7, at + UP * r * 4 }, r * 0.05, WHITE)
	for i = 1, 3 do -- the seams of its tiles
		local v = (i - 2) * 0.4
		s.hand:Hoop(
			s.key .. "tile" .. i,
			CFrame.new(at + UP * v * r) * CFrame.Angles(0, s.t, 0) * FLAT,
			r * 0.72 * math.sqrt(1 - v * v / 0.55) * share,
			r * 0.04,
			SKY,
			10
		)
	end
	local beat = floor(s.t * 2)
	for i = 1, 14 do -- tiles that flash as they come round
		local v = 1 - 2 * (i - 0.5) / 14
		local a, flat = i * 2.4 + s.t, math.sqrt(1 - v * v)
		local way = V(cos(a) * flat, v, sin(a) * flat)
		s.hand:Disc(
			s.key .. "glint" .. i,
			CFrame.lookAt(at + way * r * 0.7 * share, at + way * r * 2) * FLAT,
			r * (if (i + beat) % 3 == 0 then 0.13 else 0.08) * share,
			r * 0.03,
			COLOURS[(i + beat) % 5 + 1],
			{ material = "Neon" }
		)
	end
	for i = 1, 8 do
		local a = i / 8 * 2 * pi + s.t * 0.7
		local far = r * (1.8 + 0.7 * sin(i * 3 + s.t))
		local spot = s:On(s.from.X + cos(a) * far, s.from.Z + sin(a) * far, 0.25)
		local colour = COLOURS[(i + beat) % 5 + 1]
		s.hand:Disc(
			s.key .. "spot" .. i,
			CFrame.new(spot),
			r * 0.32 * share,
			0.2,
			colour,
			{ material = "Neon", see = 0.25 }
		)
		if i % 2 == beat % 2 then
			s.hand:Rope(s.key .. "beam" .. i, { at, spot }, r * 0.05, colour, 0.55)
		end
	end
end

function Wonders.Draw(s: any, meet: string)
	local draw = Wonders[meet]
	if draw then
		draw(s, Wonders.size(s.size))
	end
end

return Wonders
