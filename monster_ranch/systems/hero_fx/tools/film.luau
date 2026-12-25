--!native
--!optimize 2
--[[
	A film of an effect in seconds, without a browser: plays a scene of preview/ with the real hero and draws it with a rough
	lamp. What counts at the end is tools/shot.py.

		lune run systems/hero_fx/tools/film <scene> [columns] [wide] [out]
			scene    a file of systems/hero_fx/preview, without .scene.luau
			columns  pictures a row (default 4); wide = pixels of one picture (default 420)
			out      name of the picture in build/shots (default fx_<scene>)
		FX_SKY=night | day (default) | pale
		FX_PART=2/4              plays all of it, but draws only every fourth picture, from the second on, into <out>_2.png:
		                         tools/strip.py runs the parts side by side and puts them together
]]
local process = require("@lune/process")
local ROOT = string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")
local world = require("./stub")(ROOT)
local png = require("../../hero/tools/png")
world.scene.Env =
	{ LOOK = process.env.LOOK, LOOK_VIEWS = process.env.LOOK_VIEWS, LOOK_ROW = process.env.LOOK_ROW } -- (preview/zz_look)
local CFrame = require("../../../scripts/runtime/FixedCFrame")

local name = process.args[1] or error("which scene?")
local COLUMNS, WIDE = tonumber(process.args[2]) or 4, tonumber(process.args[3]) or 420
local OUT = process.args[4] or "fx_" .. name
local TALL = math.floor(WIDE * 0.5625)
local SS = if (process.env.FX_ROUGH or "") ~= "" then 1 else 2 -- FX_ROUGH=1: no soft edges, a third of the time
local W, H = WIDE * SS, TALL * SS
local SKIES = {
	day = { 0x6FC3F2, 0xC9ECFA, 0x8FCB6B, 0x82BD60 },
	pale = { 0xDCEBF2, 0xF7F7F2, 0xEDE6D8, 0xE4DBCB },
	night = { 0x1B2350, 0x3A3F78, 0x2F4A55, 0x29424D },
}
local SKY = SKIES[process.env.FX_SKY or "day"]

world.get("Systems.HeroFx.Build.Toon").Fit = false
local Figure = world.get("Packages.Wear.Figure")
local V3 = require("@lune/roblox").Vector3
local floor, min, max, sqrt, clamp = math.floor, math.min, math.max, math.sqrt, math.clamp

local depth, colour = buffer.create(W * H * 4), buffer.create(W * H * 4)
local eye, back, focus, b = nil, nil, 1, {}
local lx, ly, lz = 0, 1, 0
local NEAR = 0.12

local function split(c: number): (number, number, number)
	c %= 16777216
	return c // 65536, c // 256 % 256, c % 256
end

local function look()
	eye = world.camera.CFrame
	back = eye:Inverse()
	b = { back:GetComponents() }
	focus = H / 2 / math.tan(math.rad(world.camera.FieldOfView) / 2)
	local l = (eye.RightVector * -0.45 + V3.new(0, 0.85, 0) - eye.LookVector * 0.6).Unit
	lx, ly, lz = l.X, l.Y, l.Z
end

local function background()
	buffer.fill(depth, 0, 0)
	-- The sky by the height of the ray, the ground as a board of fields, so that one sees what moves.
	local rx, ux, vx = eye.RightVector, eye.UpVector, eye.LookVector
	local at = eye.Position
	local tr, tg, tb = split(SKY[1])
	local br, bg, bb = split(SKY[2])
	for y = 0, H - 1 do
		local v = (H / 2 - y) / focus
		for x = 0, W - 1 do
			local u = (x - W / 2) / focus
			local dx, dy, dz =
				vx.X + rx.X * u + ux.X * v, vx.Y + rx.Y * u + ux.Y * v, vx.Z + rx.Z * u + ux.Z * v
			local r, g, bl
			if dy < -0.01 and at.Y > 0 then
				local far = -at.Y / dy
				local wx, wz = at.X + dx * far, at.Z + dz * far
				local much = min(1, far / 160)
				local dark = (wx // 4 + wz // 4) % 2 == 0
				r, g, bl = split(if dark then SKY[3] else SKY[4])
				r, g, bl = r + (br - r) * much, g + (bg - g) * much, bl + (bb - bl) * much
				buffer.writef32(depth, (y * W + x) * 4, 1 / far)
			else
				local t = clamp(dy * 1.4 / sqrt(dx * dx + dy * dy + dz * dz), 0, 1)
				r, g, bl = br + (tr - br) * t, bg + (tg - bg) * t, bb + (tb - bb) * t
			end
			buffer.writeu32(colour, (y * W + x) * 4, r // 1 + g // 1 * 256 + bl // 1 * 65536 + 4278190080)
		end
	end
end

-- One triangle in the space of the camera; every corner { x, y, z (forward), r, g, b, u, v }.
local function fill(p: { number }, q: { number }, o: { number }, picture: any, clear: number)
	local d0, d1, d2 = 1 / p[3], 1 / q[3], 1 / o[3]
	local x0, y0 = W / 2 + p[1] * d0 * focus, H / 2 - p[2] * d0 * focus
	local x1, y1 = W / 2 + q[1] * d1 * focus, H / 2 - q[2] * d1 * focus
	local x2, y2 = W / 2 + o[1] * d2 * focus, H / 2 - o[2] * d2 * focus
	local area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
	if area >= 0 then
		return
	end
	local minx, maxx = max(0, floor(min(x0, x1, x2))), min(W - 1, math.ceil(max(x0, x1, x2)))
	local miny, maxy = max(0, floor(min(y0, y1, y2))), min(H - 1, math.ceil(max(y0, y1, y2)))
	if minx > maxx or miny > maxy then
		return
	end
	local inv = 1 / area
	local r0, g0, b0, r1, g1, b1, r2, g2, b2 = p[4], p[5], p[6], q[4], q[5], q[6], o[4], o[5], o[6]
	local ax, bx = (y1 - y2) * inv, (y2 - y0) * inv
	for y = miny, maxy do
		local fy = y + 0.5
		local w0 = ((x1 - minx - 0.5) * (y2 - fy) - (x2 - minx - 0.5) * (y1 - fy)) * inv
		local w1 = ((x2 - minx - 0.5) * (y0 - fy) - (x0 - minx - 0.5) * (y2 - fy)) * inv
		local at = (y * W + minx) * 4
		for _ = minx, maxx do
			local w2 = 1 - w0 - w1
			if w0 >= 0 and w1 >= 0 and w2 >= 0 then
				local d = w0 * d0 + w1 * d1 + w2 * d2
				if d > buffer.readf32(depth, at) then
					local e0, e1, e2 = w0 * d0 / d, w1 * d1 / d, w2 * d2 / d
					local r, g, bl =
						e0 * r0 + e1 * r1 + e2 * r2, e0 * g0 + e1 * g1 + e2 * g2, e0 * b0 + e1 * b1 + e2 * b2
					local see = 1 - clear
					if picture then
						local side = picture.side
						local u = clamp((e0 * p[7] + e1 * q[7] + e2 * o[7]) * side // 1, 0, side - 1)
						local v = clamp((e0 * p[8] + e1 * q[8] + e2 * o[8]) * side // 1, 0, side - 1)
						local k = (v * side + u) * 4
						r, g, bl =
							r * buffer.readu8(picture.pixels, k) / 255,
							g * buffer.readu8(picture.pixels, k + 1) / 255,
							bl * buffer.readu8(picture.pixels, k + 2) / 255
						if picture.soft then
							see *= buffer.readu8(picture.pixels, k + 3) / 255
						end
					end
					if see > 0.99 then
						buffer.writef32(depth, at, d)
					else
						r = r * see + buffer.readu8(colour, at) * (1 - see)
						g = g * see + buffer.readu8(colour, at + 1) * (1 - see)
						bl = bl * see + buffer.readu8(colour, at + 2) * (1 - see)
					end
					buffer.writeu32(
						colour,
						at,
						min(r, 255) // 1 + min(g, 255) // 1 * 256 + min(bl, 255) // 1 * 65536 + 4278190080
					)
				end
			end
			w0 += ax
			w1 += bx
			at += 4
		end
	end
end

local function between(p: { number }, q: { number }): { number }
	local s = (NEAR - p[3]) / (q[3] - p[3])
	local out = table.create(8, 0)
	for i = 1, 8 do
		out[i] = p[i] + (q[i] - p[i]) * s
	end
	return out
end

local function triangle(p, q, o, picture, clear)
	local inside = (if p[3] > NEAR then 1 else 0)
		+ (if q[3] > NEAR then 1 else 0)
		+ (if o[3] > NEAR then 1 else 0)
	if inside == 3 then
		fill(p, q, o, picture, clear)
		return
	elseif inside == 0 then
		return
	end
	-- The one that is alone on its side comes first.
	while (p[3] > NEAR) ~= (inside == 1) do
		p, q, o = q, o, p
	end
	if inside == 1 then
		fill(p, between(p, q), between(p, o), picture, clear)
	else
		local one, two = between(p, q), between(p, o)
		fill(one, q, o, picture, clear)
		fill(one, o, two, picture, clear)
	end
end

local function corner(
	x: number,
	y: number,
	z: number,
	r: number,
	g: number,
	bl: number,
	u: number?,
	v: number?
): { number }
	return {
		b[1] + b[4] * x + b[5] * y + b[6] * z,
		b[2] + b[7] * x + b[8] * y + b[9] * z,
		-(b[3] + b[10] * x + b[11] * y + b[12] * z),
		r,
		g,
		bl,
		u or 0,
		v or 0,
	}
end

-- place(i) -> where corner i is in the world; m(i) -> the turn of its normal.
local function mesh(
	group: any,
	place: (number) -> (number, number, number),
	turn: (number) -> any,
	picture: any,
	clear: number
)
	local n = group.normals
	local count = #group.vertices // 3
	local cx, cy, cz = table.create(count, 0), table.create(count, 0), table.create(count, 0)
	for i = 1, count do
		local x, y, z = place(i)
		cx[i] = b[1] + b[4] * x + b[5] * y + b[6] * z
		cy[i] = b[2] + b[7] * x + b[8] * y + b[9] * z
		cz[i] = -(b[3] + b[10] * x + b[11] * y + b[12] * z)
	end
	local face, fn, fc, fu, uvs, colours =
		group.face, group.faceNormal, group.faceColour, group.faceUv, group.uvs, group.colours
	local flat = group.finish == "night" or group.finish == "ink" or group.ink
	local function make(t: number): { number }
		local i = face[t]
		local much = 1
		if group.light then
			much = 1.12
		elseif not flat then
			local m, k = turn(i), fn[t] * 3
			local a, bb, cc = n[k - 2], n[k - 1], n[k]
			much = 0.86
				+ 0.2
					* max(
						-0.3,
						(m[4] * a + m[5] * bb + m[6] * cc) * lx
							+ (m[7] * a + m[8] * bb + m[9] * cc) * ly
							+ (m[10] * a + m[11] * bb + m[12] * cc) * lz
					)
		end
		local r, g, bl = split(colours[fc[t]])
		return { cx[i], cy[i], cz[i], r * much, g * much, bl * much, uvs[fu[t] * 2 - 1], uvs[fu[t] * 2] }
	end
	for t = 1, #face, 3 do
		local i, j, k = face[t], face[t + 1], face[t + 2]
		if cz[i] <= NEAR and cz[j] <= NEAR and cz[k] <= NEAR then
			continue
		end
		-- Turned away: not even begun.
		if cz[i] > NEAR and cz[j] > NEAR and cz[k] > NEAR then
			local xi, yi, xj, yj, xk, yk =
				cx[i] / cz[i], cy[i] / cz[i], cx[j] / cz[j], cy[j] / cz[j], cx[k] / cz[k], cy[k] / cz[k]
			if (xj - xi) * (yk - yi) - (xk - xi) * (yj - yi) <= 0 then
				continue
			end
		end
		triangle(make(t), make(t + 1), make(t + 2), picture, clear)
	end
end

local heroes = {}
local function drawHero(hero: any)
	if not hero._template then
		return
	end
	local seen = hero._seen or 1
	if seen < 0.02 then
		return
	end
	local rows = {}
	for id, warp in hero._sway.warps do
		rows[id] = { warp:GetComponents() }
	end
	for i = 1, #Figure.JOINTS do
		rows[i] = { Figure.warp(hero.CFrames, CFrame.new(), i):GetComponents() }
	end
	for index, made in hero._template.parts do
		local group = made._group
		if group.core then
			continue
		end
		local v, c, home = group.vertices, group.centre, Figure.INDEX[group.home]
		local ids, shares = group.ids, group.shares
		local picture = hero.Parts[index].TextureContent
		mesh(group, function(i)
			local x, y, z = v[i * 3 - 2] + c.X, v[i * 3 - 1] + c.Y, v[i * 3] + c.Z
			local ax, ay, az = 0, 0, 0
			for k, id in ids[i] do
				local m, s = rows[id] or rows[home], shares[i][k]
				ax += s * (m[1] + m[4] * x + m[5] * y + m[6] * z)
				ay += s * (m[2] + m[7] * x + m[8] * y + m[9] * z)
				az += s * (m[3] + m[10] * x + m[11] * y + m[12] * z)
			end
			return ax, ay, az
		end, function(i)
			return rows[ids[i][1]] or rows[home]
		end, if type(picture) == "table" then picture else nil, max(group.transparency, 1 - seen))
	end
end

local function drawPart(part: any)
	local group, frame = part._group, part.CFrame
	if frame.Position.Y < -200 or (part.Transparency or 0) > 0.98 then
		return
	end
	local v = group.vertices
	local s, f = part.Size, part._first
	local sx, sy, sz = s.X / max(f.X, 1e-4), s.Y / max(f.Y, 1e-4), s.Z / max(f.Z, 1e-4)
	local m = { frame:GetComponents() }
	mesh(group, function(i)
		local x, y, z = v[i * 3 - 2] * sx, v[i * 3 - 1] * sy, v[i * 3] * sz
		return m[1] + m[4] * x + m[5] * y + m[6] * z,
			m[2] + m[7] * x + m[8] * y + m[9] * z,
			m[3] + m[10] * x + m[11] * y + m[12] * z
	end, function()
		return m
	end, nil, max(part.Transparency or 0, group.transparency))
end

-- ─── Particles and trails ────────────────────────────────────────────────────────────

-- How much one sees of a sprite at u, v (-1..1).
local function star(n: number, inner: number): (number, number) -> number
	return function(u, v)
		local a, r = math.atan2(u, v), sqrt(u * u + v * v)
		local s = math.abs((a * n / (2 * math.pi) % 1) - 0.5) * 2
		return if r < inner + (0.98 - inner) * s ^ 1.6 then 1 else 0
	end
end
local MASKS: { [string]: (number, number) -> number } = {
	star = star(5, 0.42),
	spark = star(4, 0.16),
	glow = function(u, v)
		local r = sqrt(u * u + v * v)
		return max(0, 1 - r) ^ 1.8
	end,
	wave = function(u, v)
		local r = sqrt(u * u + v * v)
		return if r < 0.98 and r > 0.82 then 1 else 0
	end,
	bubble = function(u, v)
		local r = sqrt(u * u + v * v)
		return if r > 0.95 then 0 elseif r > 0.8 then 0.9 else 0.25
	end,
	streak = function(u, v)
		return if math.abs(u) < 0.12 * (1 - v * v) then 1 else 0
	end,
	rays = star(9, 0.2),
	smoke = function(u, v)
		local r = sqrt(u * u + v * v)
		return clamp((0.9 - r) * 5, 0, 0.8)
	end,
	flame = function(u, v)
		local w = 0.55 * clamp((1 - v) / 1.2, 0, 1) * clamp((v + 1.05) * 3, 0, 1)
		return if math.abs(u) < w then 1 else 0
	end,
	petal = function(u, v)
		return if (u * 1.9) ^ 2 + v * v < 0.9 then 1 else 0
	end,
}
MASKS.puff, MASKS.wool, MASKS.dustwave, MASKS.hoop = MASKS.smoke, MASKS.smoke, MASKS.wave, MASKS.wave
MASKS.feather, MASKS.crumb = MASKS.petal, MASKS.petal
MASKS.disc = function(u, v)
	return if u * u + v * v < 0.8 then 1 else 0
end

local function along(sequence: any, t: number): number
	local keys = sequence.Keypoints
	for i = 2, #keys do
		if t <= keys[i].Time then
			local p, q = keys[i - 1], keys[i]
			return p.Value + (q.Value - p.Value) * (t - p.Time) / max(1e-6, q.Time - p.Time)
		end
	end
	return keys[#keys].Value
end

local function drawParticles(emitter: any)
	local mask, picture = MASKS[emitter.Sprite or "disc"] or MASKS.disc, emitter.TextureContent
	for _, one in emitter._alive do
		local t = one.age / one.life
		local size = along(emitter.Size, t) / 2
		local see = 1 - along(emitter.Transparency, t)
		if size < 0.01 or see < 0.02 then
			continue
		end
		local c = corner(one.at.X, one.at.Y, one.at.Z, 0, 0, 0)
		if c[3] < 0.4 then
			continue
		end
		local stretch = if emitter.Squash then along(emitter.Squash, t) else 0
		local half = size / c[3] * focus
		local wide, tall =
			half * (if stretch > 0 then 1 / (1 + stretch) else 1 - stretch),
			half * (if stretch > 0 then 1 + stretch else 1 / (1 - stretch))
		local px, py = W / 2 + c[1] / c[3] * focus, H / 2 - c[2] / c[3] * focus
		local d = 1 / max(0.05, c[3] - (emitter.ZOffset or 0))
		local keys = emitter.Color.Keypoints
		local col = keys[1].Value:Lerp(keys[#keys].Value, t)
		local cr, cg, cb = col.R * 255, col.G * 255, col.B * 255
		local add = emitter.LightEmission or 0
		local turn = math.rad(one.turn)
		if emitter.Orientation and emitter.Orientation.Name == "VelocityParallel" then
			local w = back:VectorToWorldSpace(one.way)
			turn = math.atan2(w.X, w.Y)
		end
		local cs, sn = math.cos(turn), math.sin(turn)
		local far = max(wide, tall) * 1.42
		for y = max(0, floor(py - far)), min(H - 1, math.ceil(py + far)) do
			for x = max(0, floor(px - far)), min(W - 1, math.ceil(px + far)) do
				local dx, dy = x + 0.5 - px, py - y - 0.5
				local u, v = (dx * cs - dy * sn) / wide, (dx * sn + dy * cs) / tall
				if u < -1 or u > 1 or v < -1 or v > 1 then
					continue
				end
				local at = (y * W + x) * 4
				if d < buffer.readf32(depth, at) then
					continue
				end
				local a, r, g, bl = 0, cr, cg, cb
				if picture then
					local side = picture.side
					local k = (
						min(side - 1, (1 - v) / 2 * side // 1) * side + min(side - 1, (u + 1) / 2 * side // 1)
					) * 4
					a = buffer.readu8(picture.pixels, k + 3) / 255
					r, g, bl =
						r * buffer.readu8(picture.pixels, k) / 255,
						g * buffer.readu8(picture.pixels, k + 1) / 255,
						bl * buffer.readu8(picture.pixels, k + 2) / 255
				else
					a = mask(u, v)
				end
				a *= see
				if a > 0.01 then
					local keep = 1 - a * (1 - add)
					buffer.writeu32(
						colour,
						at,
						min(255, buffer.readu8(colour, at) * keep + r * a) // 1
							+ min(255, buffer.readu8(colour, at + 1) * keep + g * a) // 1 * 256
							+ min(255, buffer.readu8(colour, at + 2) * keep + bl * a) // 1 * 65536
							+ 4278190080
					)
				end
			end
		end
	end
end

local function drawTrail(trail: any)
	local points, keys = trail._points, trail.Color.Keypoints
	for i = 1, #points - 1 do
		local p, q = points[i], points[i + 1]
		local s, t = (world.time - p.time) / trail.Lifetime, (world.time - q.time) / trail.Lifetime
		local half = (p.a - p.b).Magnitude / 2
		local m, n = (p.a + p.b) / 2, (q.a + q.b) / 2
		local way = n - m
		if way.Magnitude < 1e-3 then
			continue
		end
		local side = way:Cross(m - eye.Position)
		side = if side.Magnitude > 1e-4 then side.Unit else V3.new(0, 1, 0)
		local one, two =
			half * along(trail.WidthScale, clamp(s, 0, 1)), half * along(trail.WidthScale, clamp(t, 0, 1))
		local c = keys[1].Value:Lerp(keys[#keys].Value, clamp(s, 0, 1))
		local r, g, bl = c.R * 255, c.G * 255, c.B * 255
		local clear = clamp(along(trail.Transparency, clamp((s + t) / 2, 0, 1)), 0.02, 1)
		local a, d = m + side * one, m - side * one
		local e, f = n + side * two, n - side * two
		local pa, pd = corner(a.X, a.Y, a.Z, r, g, bl), corner(d.X, d.Y, d.Z, r, g, bl)
		local pe, pf = corner(e.X, e.Y, e.Z, r, g, bl), corner(f.X, f.Y, f.Z, r, g, bl)
		for _, tri in { { pa, pd, pe }, { pa, pe, pd }, { pd, pf, pe }, { pd, pe, pf } } do
			triangle(tri[1], tri[2], tri[3], nil, clear)
		end
	end
end

local function drawFloor(part: any)
	local gui = part:FindFirstChildOfClass("SurfaceGui")
	local label = gui and gui:FindFirstChildOfClass("ImageLabel")
	local picture = label and label.ImageContent
	if not picture or part.CFrame.Position.Y < -200 then
		return
	end
	local h, f = part.Size / 2, part.CFrame
	local function at(x, z, u, v)
		local p = f * V3.new(x * h.X, h.Y, z * h.Z)
		return corner(p.X, p.Y, p.Z, 255, 255, 255, u, v)
	end
	local soft = { pixels = picture.pixels, side = picture.side, soft = true }
	local clear = 1 - (1 - (label.ImageTransparency or 0)) * 0.999
	local a, c, d, e = at(-1, -1, 0, 0), at(1, -1, 1, 0), at(1, 1, 1, 1), at(-1, 1, 0, 1)
	for _, tri in { { a, c, d }, { a, d, c }, { a, d, e }, { a, e, d } } do
		triangle(tri[1], tri[2], tri[3], soft, clear)
	end
end

-- ─── The strip ───────────────────────────────────────────────────────────────────────

local Hero = world.get("ClientCore.Hero")
local make = Hero.New
function Hero.New(options)
	local hero = make(options)
	table.insert(heroes, hero)
	return hero
end

local PART, PARTS = string.match(process.env.FX_PART or "1/1", "^(%d+)/(%d+)$")
PART, PARTS = tonumber(PART) or 1, tonumber(PARTS) or 1
local shots = 0
local pictures, most, began = {}, 0, os.clock()
local step = world.scene.Step
function world.scene.Step(self, seconds)
	step(self, seconds)
	local sum = 0
	for _, emitter in world.sprays() do
		sum += #emitter._alive
	end
	most = max(most, sum)
end

function world.onShot(label)
	shots += 1
	if (shots - 1) % PARTS ~= PART - 1 then
		return
	end
	look()
	background()
	for _, hero in heroes do
		if hero.Model.Parent then
			drawHero(hero)
		end
	end
	local shown = 0
	for _, part in world.parts() do
		if part._group and part.Parent.Name == "Effect" then
			drawPart(part)
			shown += if part.CFrame.Position.Y > -200 then 1 else 0
		end
	end
	for _, part in world.each("Part") do
		if part.Name == "Floor" then
			drawFloor(part)
		end
	end
	for _, trail in world.trails() do
		drawTrail(trail)
	end
	for _, emitter in world.sprays() do
		drawParticles(emitter)
	end
	local small = buffer.create(WIDE * TALL * 4)
	local much = world.flash
	local fr, fg, fb = 255, 255, 255
	if world.flashColour then
		fr, fg, fb = world.flashColour.R * 255, world.flashColour.G * 255, world.flashColour.B * 255
	end
	if SS == 1 then
		buffer.copy(small, 0, colour)
		for a = 0, if much > 0.01 then WIDE * TALL * 4 - 4 else -1, 4 do
			for k = 0, 2 do
				local own = buffer.readu8(small, a + k)
				buffer.writeu8(
					small,
					a + k,
					own + ((if k == 0 then fr elseif k == 1 then fg else fb) - own) * much
				)
			end
		end
	end
	for y = 0, if SS == 2 then TALL - 1 else -1 do
		for x = 0, WIDE - 1 do
			local a = (y * 2 * W + x * 2) * 4
			for k = 0, 2 do
				local sum = (
					buffer.readu8(colour, a + k)
					+ buffer.readu8(colour, a + 4 + k)
					+ buffer.readu8(colour, a + W * 4 + k)
					+ buffer.readu8(colour, a + W * 4 + 4 + k)
				) / 4
				local over = if k == 0 then fr elseif k == 1 then fg else fb
				buffer.writeu8(small, (y * WIDE + x) * 4 + k, sum + (over - sum) * much)
			end
			buffer.writeu8(small, (y * WIDE + x) * 4 + 3, 255)
		end
	end
	table.insert(pictures, small)
	print(string.format("%2d  %-16s %3d meshes  %.1f s", #pictures, label, shown, os.clock() - began))
end

world.run("systems/hero_fx/preview/" .. name .. ".scene.luau")

if PARTS > 1 then
	COLUMNS, OUT = 1, OUT .. "_" .. PART
	if #pictures == 0 then
		print("no picture in this part")
		process.exit(0)
	end
end
local columns = min(#pictures, COLUMNS)
local rows = math.ceil(#pictures / columns)
local sheet = buffer.create(columns * WIDE * rows * TALL * 4)
for i, one in pictures do
	local x, y = (i - 1) % columns * WIDE, (i - 1) // columns * TALL
	for row = 0, TALL - 1 do
		buffer.copy(sheet, ((y + row) * columns * WIDE + x) * 4, one, row * WIDE * 4, WIDE * 4)
	end
end
png("build/shots/" .. OUT .. ".png", sheet, columns * WIDE, rows * TALL)
local words = {}
for _, one in world.sounds do
	table.insert(words, string.format("%.1f %s", one[1], one[2]))
end
if #words > 0 then
	print("sounds: " .. table.concat(words, ", "))
end
print(string.format("at most %d particles; %.1f s: build/shots/%s.png", most, os.clock() - began, OUT))
process.exit(0)
