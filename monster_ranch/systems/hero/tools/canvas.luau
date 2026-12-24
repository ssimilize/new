--!native
--!optimize 2
--[[
	A picture out of triangles, in Lune: a hero, a monster, a floor. For tools; no shadows, no glow.

		local c = Canvas.new(wide, tall)                     drawn twice as large, made smaller at the end
		c:Camera(cframe, fov?)
		c:Floor(y)                                           squares of 4 studs, so one sees how fast it goes
		c:Hero(hero, warps, home, about, k, pictures)        hero from Wear.dress; warps[id] in her own space around about; home =
		                                                     Figure.INDEX; pictures(group) -> RGBA?
		c:Beast(parts, rig, bones, place, size)              Bodies.parts; bones[i] = CFrame, 1 = body height
		c:Ball(place, radius, colour?)  c:Line(from, to, radius)      light, seen where nothing is before it
		c:Done() -> buffer                                   RGBA, wide x tall
]]
local roblox = require("@lune/roblox")
local V3 = roblox.Vector3

local Canvas = {}
Canvas.__index = Canvas

local floor, ceil, min, max = math.floor, math.ceil, math.min, math.max

function Canvas.new(wide: number, tall: number): any
	local w, h = wide * 2, tall * 2
	return setmetatable({
		w = w,
		h = h,
		depth = buffer.create(w * h * 4),
		colour = buffer.create(w * h * 4),
	}, Canvas)
end

function Canvas:Camera(eye: any, fov: number?)
	local w, h, colour = self.w, self.h, self.colour
	self.eye = eye
	self.back = { eye:Inverse():GetComponents() }
	self.focus = h / 2 / math.tan(math.rad((fov or 40) / 2))
	buffer.fill(self.depth, 0, 0)
	for y = 0, h - 1 do
		local t = y / h
		local word = (150 + 50 * t) // 1 + ((200 + 26 * t) // 1) * 256 + 242 * 65536 + 255 * 16777216
		for x = 0, w - 1 do
			buffer.writeu32(colour, (y * w + x) * 4, word)
		end
	end
	local l = V3.new(-0.45, 0.8, -0.35).Unit
	self.light = l
end

function Canvas:Floor(level: number)
	local w, h, focus = self.w, self.h, self.focus
	local eye = self.eye
	local px, py, pz = eye.X, eye.Y, eye.Z
	local r, u, f = eye.RightVector, eye.UpVector, eye.LookVector
	local colour, depth = self.colour, self.depth
	for y = 0, h - 1 do
		local v = (h / 2 - y - 0.5) / focus
		for x = 0, w - 1 do
			local t = (x + 0.5 - w / 2) / focus
			local dy = f.Y + u.Y * v + r.Y * t
			if dy < -1e-4 then
				local far = (level - py) / dy
				if far > 0 and far < 400 then
					local wx, wz = px + (f.X + u.X * v + r.X * t) * far, pz + (f.Z + u.Z * v + r.Z * t) * far
					local even = (floor(wx / 4) + floor(wz / 4)) % 2 == 0
					local fade = min(1, far / 260)
					local a, b, c =
						if even then 128 else 116, if even then 196 else 184, if even then 104 else 96
					local at = (y * w + x) * 4
					buffer.writeu8(colour, at, a + (190 - a) * fade)
					buffer.writeu8(colour, at + 1, b + (220 - b) * fade)
					buffer.writeu8(colour, at + 2, c + (240 - c) * fade)
					buffer.writef32(depth, at, 1 / far)
				end
			end
		end
	end
end

-- One triangle: places on the picture, 1 / depth, lamp, place in the picture that is on it, colour.
local function tri(
	self: any,
	x0,
	y0,
	d0,
	l0,
	u0,
	v0,
	x1,
	y1,
	d1,
	l1,
	u1,
	v1,
	x2,
	y2,
	d2,
	l2,
	u2,
	v2,
	picture,
	wide,
	r,
	g,
	b,
	bias
)
	local w, h = self.w, self.h
	local area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
	if area >= 0 then
		return
	end
	local minx, maxx = max(0, floor(min(x0, x1, x2))), min(w - 1, ceil(max(x0, x1, x2)))
	local miny, maxy = max(0, floor(min(y0, y1, y2))), min(h - 1, ceil(max(y0, y1, y2)))
	if minx > maxx or miny > maxy then
		return
	end
	local depth, colour = self.depth, self.colour
	local inv = 1 / area
	for y = miny, maxy do
		local fy = y + 0.5
		for x = minx, maxx do
			local fx = x + 0.5
			local w0 = ((x1 - fx) * (y2 - fy) - (x2 - fx) * (y1 - fy)) * inv
			if w0 < 0 then
				continue
			end
			local w1 = ((x2 - fx) * (y0 - fy) - (x0 - fx) * (y2 - fy)) * inv
			if w1 < 0 then
				continue
			end
			local w2 = 1 - w0 - w1
			if w2 < 0 then
				continue
			end
			local d = w0 * d0 + w1 * d1 + w2 * d2
			local at = (y * w + x) * 4
			if d * bias <= buffer.readf32(depth, at) then
				continue
			end
			w0, w1, w2 = w0 * d0 / d, w1 * d1 / d, w2 * d2 / d
			local light = w0 * l0 + w1 * l1 + w2 * l2
			local cr, cg, cb = r, g, b
			if picture then
				local pu = max(0, min(wide - 1, floor((w0 * u0 + w1 * u1 + w2 * u2) * wide)))
				local pv = max(0, min(wide - 1, floor((w0 * v0 + w1 * v1 + w2 * v2) * wide)))
				local p = (pv * wide + pu) * 4
				if buffer.readu8(picture, p + 3) < 100 then
					continue
				end
				cr, cg, cb =
					cr * buffer.readu8(picture, p) / 255,
					cg * buffer.readu8(picture, p + 1) / 255,
					cb * buffer.readu8(picture, p + 2) / 255
			end
			buffer.writef32(depth, at, d)
			buffer.writeu8(colour, at, min(255, cr * light))
			buffer.writeu8(colour, at + 1, min(255, cg * light))
			buffer.writeu8(colour, at + 2, min(255, cb * light))
		end
	end
end

function Canvas:Beast(parts: any, rig: any, bones: { any }, place: any, size: number)
	local b, w, h, focus = self.back, self.w, self.h, self.focus
	local light = self.light
	local rows, rest = {}, {}
	for i, bone in rig.bones do
		local m = place * (bones[i].Rotation + bones[i].Position * size)
		rows[i] = { m:GetComponents() }
		rest[i] = bone.at
	end
	for _, part in parts do
		if part.rigid then
			continue
		end
		local places, normals, uvs = part.places, part.normals, part.uvs
		local count = #places
		local sx, sy, sd, sl =
			table.create(count, 0), table.create(count, 0), table.create(count, 0), table.create(count, 1)
		for i = 1, count do
			local p, n = places[i], normals[i]
			local ax, ay, az, nx, ny, nz = 0, 0, 0, 0, 0, 0
			local ids, shares = part.bones[i], part.weights[i]
			for k, id in ids do
				local m, s, r = rows[id], shares[k], rest[id]
				local x, y, z = (p.X - r[1]) * size, (p.Y - r[2]) * size, (p.Z - r[3]) * size
				ax += s * (m[1] + m[4] * x + m[5] * y + m[6] * z)
				ay += s * (m[2] + m[7] * x + m[8] * y + m[9] * z)
				az += s * (m[3] + m[10] * x + m[11] * y + m[12] * z)
				nx += s * (m[4] * n.X + m[5] * n.Y + m[6] * n.Z)
				ny += s * (m[7] * n.X + m[8] * n.Y + m[9] * n.Z)
				nz += s * (m[10] * n.X + m[11] * n.Y + m[12] * n.Z)
			end
			local ex = b[1] + b[4] * ax + b[5] * ay + b[6] * az
			local ey = b[2] + b[7] * ax + b[8] * ay + b[9] * az
			local ez = -(b[3] + b[10] * ax + b[11] * ay + b[12] * az)
			sd[i] = if ez > 0.05 then 1 / ez else 0
			sx[i] = w / 2 + ex / ez * focus
			sy[i] = h / 2 - ey / ez * focus
			sl[i] = 0.84 + 0.24 * max(-0.4, nx * light.X + ny * light.Y + nz * light.Z)
		end
		local hidden = rig.hidden
		for i = 1, #part.faces do
			local f = part.faces[i]
			local a, c, e = f[1], f[2], f[3]
			if sd[a] == 0 or sd[c] == 0 or sd[e] == 0 or hidden[part.bones[a][1]] then
				continue
			end
			local ua, uc, ue = uvs[a], uvs[c], uvs[e]
			tri(
				self,
				sx[a],
				sy[a],
				sd[a],
				sl[a],
				ua.X,
				ua.Y,
				sx[c],
				sy[c],
				sd[c],
				sl[c],
				uc.X,
				uc.Y,
				sx[e],
				sy[e],
				sd[e],
				sl[e],
				ue.X,
				ue.Y,
				part.pixels,
				part.width,
				255,
				255,
				255,
				1
			)
		end
	end
end

function Canvas:Hero(hero: any, warps: any, home: any, about: any, k: number, pictures: any)
	local b, w, h, focus = self.back, self.w, self.h, self.focus
	local light = self.light
	local rows = {}
	for id, warp in warps do
		rows[id] = { warp:GetComponents() }
	end
	local ox, oy, oz = about.X, about.Y, about.Z
	for _, group in hero.groups do
		if group.core or group.transparency > 0.5 then
			continue
		end
		local v, n = group.vertices, group.normals
		local c = group.centre
		local count = #v // 3
		local sx, sy, sd = table.create(count, 0), table.create(count, 0), table.create(count, 0)
		local px = table.create(count, false) :: any
		local base = home[group.home]
		for i = 1, count do
			local x, y, z = v[i * 3 - 2] + c.X, v[i * 3 - 1] + c.Y, v[i * 3] + c.Z
			local ids, shares = group.ids[i], group.shares[i]
			local ax, ay, az = 0, 0, 0
			for q, id in ids do
				local m, s = rows[id] or rows[base], shares[q]
				ax += s * (m[1] + m[4] * x + m[5] * y + m[6] * z)
				ay += s * (m[2] + m[7] * x + m[8] * y + m[9] * z)
				az += s * (m[3] + m[10] * x + m[11] * y + m[12] * z)
			end
			ax, ay, az = ox + (ax - ox) * k, oy + (ay - oy) * k, oz + (az - oz) * k
			local ex = b[1] + b[4] * ax + b[5] * ay + b[6] * az
			local ey = b[2] + b[7] * ax + b[8] * ay + b[9] * az
			local ez = -(b[3] + b[10] * ax + b[11] * ay + b[12] * az)
			sd[i] = if ez > 0.05 then 1 / ez else 0
			sx[i] = w / 2 + ex / ez * focus
			sy[i] = h / 2 - ey / ez * focus
			px[i] = rows[ids[1]] or rows[base]
		end
		local picture = pictures(group)
		local wide = if picture then math.sqrt(buffer.len(picture) / 4) // 1 else 0
		local f, fn, fc, fu = group.face, group.faceNormal, group.faceColour, group.faceUv
		local uvs, colours = group.uvs, group.colours
		local bright = group.light
		local function lamp(corner: number, vertex: number): number
			if bright then
				return 1.12
			end
			local m = px[vertex]
			local a, bb, cc = n[fn[corner] * 3 - 2], n[fn[corner] * 3 - 1], n[fn[corner] * 3]
			local d = (m[4] * a + m[5] * bb + m[6] * cc) * light.X
				+ (m[7] * a + m[8] * bb + m[9] * cc) * light.Y
				+ (m[10] * a + m[11] * bb + m[12] * cc) * light.Z
			return 0.88 + 0.2 * max(-0.3, d)
		end
		for t = 1, #f, 3 do
			local i, j, q = f[t], f[t + 1], f[t + 2]
			if sd[i] == 0 or sd[j] == 0 or sd[q] == 0 then
				continue
			end
			-- Soft paint goes from corner to corner: here a triangle has the middle of the three.
			local c1, c2, c3 =
				colours[fc[t]] % 16777216, colours[fc[t + 1]] % 16777216, colours[fc[t + 2]] % 16777216
			tri(
				self,
				sx[i],
				sy[i],
				sd[i],
				lamp(t, i),
				uvs[fu[t] * 2 - 1],
				uvs[fu[t] * 2],
				sx[j],
				sy[j],
				sd[j],
				lamp(t + 1, j),
				uvs[fu[t + 1] * 2 - 1],
				uvs[fu[t + 1] * 2],
				sx[q],
				sy[q],
				sd[q],
				lamp(t + 2, q),
				uvs[fu[t + 2] * 2 - 1],
				uvs[fu[t + 2] * 2],
				picture,
				wide,
				(c1 // 65536 + c2 // 65536 + c3 // 65536) / 3,
				(c1 // 256 % 256 + c2 // 256 % 256 + c3 // 256 % 256) / 3,
				(c1 % 256 + c2 % 256 + c3 % 256) / 3,
				1
			)
		end
	end
end

-- A ball that shines, and a light around it; colour 0xRRGGBB, gold when nothing is said.
function Canvas:Ball(at: any, radius: number, tint: number?)
	local b, w, h, focus = self.back, self.w, self.h, self.focus
	local x = b[4] * at.X + b[5] * at.Y + b[6] * at.Z + b[1]
	local y = b[7] * at.X + b[8] * at.Y + b[9] * at.Z + b[2]
	local z = -(b[10] * at.X + b[11] * at.Y + b[12] * at.Z + b[3])
	if z < 0.05 then
		return
	end
	local px, py, r = w / 2 + x / z * focus, h / 2 - y / z * focus, radius / z * focus
	local glow = if tint then r else r * 2.4
	local c = tint or 0xFFE488
	local near = 1 / max(0.05, z - radius)
	for iy = max(0, floor(py - glow)), min(h - 1, ceil(py + glow)) do
		for ix = max(0, floor(px - glow)), min(w - 1, ceil(px + glow)) do
			local d = math.sqrt((ix - px) ^ 2 + (iy - py) ^ 2)
			local at4 = (iy * w + ix) * 4
			if d < glow and buffer.readf32(self.depth, at4) < near then
				local a = if d < r then 1 else 0.55 * (1 - (d - r) / (glow - r)) ^ 2
				local lit = if tint then 1 - 0.35 * (d / r) else 1
				for i, part in { c // 65536, c // 256 % 256, c % 256 } do
					local was = buffer.readu8(self.colour, at4 + i - 1)
					buffer.writeu8(self.colour, at4 + i - 1, was + (part * lit - was) * a)
				end
			end
		end
	end
end

-- A rope of light from one place to another.
function Canvas:Line(from: any, to: any, radius: number)
	local long = (to - from).Magnitude
	local n = min(90, ceil(long / (radius * 1.2)))
	for i = 0, n do
		self:Ball(from:Lerp(to, i / n), radius, 0xFFE070)
	end
end

function Canvas:Done(): buffer
	local w = self.w
	local wide, tall, colour = w // 2, self.h // 2, self.colour
	local small = buffer.create(wide * tall * 4)
	for y = 0, tall - 1 do
		for x = 0, wide - 1 do
			local a = (y * 2 * w + x * 2) * 4
			for k = 0, 2 do
				local sum = buffer.readu8(colour, a + k)
					+ buffer.readu8(colour, a + 4 + k)
					+ buffer.readu8(colour, a + w * 4 + k)
					+ buffer.readu8(colour, a + w * 4 + 4 + k)
				buffer.writeu8(small, (y * wide + x) * 4 + k, sum / 4)
			end
			buffer.writeu8(small, (y * wide + x) * 4 + 3, 255)
		end
	end
	return small
end

return Canvas
