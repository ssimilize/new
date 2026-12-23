--!native
--!optimize 2
--[[
	draw(hero, Wear, view) -> buffer, RGBA: a hero as triangles, without a browser. Out of systems/hero/tools/view.luau, with a
	camera, a sky and a size of its own.
		view = { now = joints, warps = of the chains, eye = CFrame, fov = degrees up and down, wide, high, sky = { top, bottom }, face }
]]
local roblox = require("@lune/roblox")
local V3, CFrame = roblox.Vector3, require("../../../scripts/runtime/FixedCFrame")
local rad = math.rad
local SS, FACE = 2, 512

local function clampByte(v: number): number
	return if v < 0 then 0 elseif v > 255 then 255 else v
end

return function(hero: any, Wear: any, view: any): buffer
	local Figure = Wear.Figure
	local cache = hero.cache or { painted = {}, faces = {} }
	hero.cache = cache
	local painted, faces = cache.painted, cache.faces
	local WIDE, TALL = view.wide or 440, view.high or 520
	local w, h = WIDE * SS, TALL * SS
	local sky = view.sky or { { 150, 196, 240 }, { 190, 220, 240 } }
	local depth, colour = buffer.create(w * h * 4), buffer.create(w * h * 4)
	buffer.fill(depth, 0, 0)
	for y = 0, h - 1 do
		local t = y / h
		local word = 255 * 16777216
		for k = 1, 3 do
			word += (sky[1][k] + (sky[2][k] - sky[1][k]) * t) // 1 * 256 ^ (k - 1)
		end
		for x = 0, w - 1 do
			buffer.writeu32(colour, (y * w + x) * 4, word)
		end
	end
	local now, warps = view.now, view.warps
	for i = 1, #Figure.JOINTS do
		warps[i] = Figure.warp(now, CFrame.new(), i)
	end
	local eye: any = view.eye
	local back = eye:Inverse()
	local nearest = math.huge
	local focus = h / 2 / math.tan(rad(view.fov / 2))
	local lx, ly, lz = (eye.RightVector * -0.45 + eye.UpVector * 0.75 - eye.LookVector * 0.6).Unit.X, 0, 0
	do
		local l = (eye.RightVector * -0.45 + V3.new(0, 0.75, 0) - eye.LookVector * 0.6).Unit
		lx, ly, lz = l.X, l.Y, l.Z
	end
	for _, group in hero.groups do
		if group.core then
			continue
		end
		local v, n = group.vertices, group.normals
		local c = group.centre
		local count = #v // 3
		local sx, sy, sd = table.create(count, 0), table.create(count, 0), table.create(count, 0)
		local px = table.create(count, false) :: any
		local rows = {}
		for id, warp in warps do
			rows[id] = { warp:GetComponents() }
		end
		local b = { back:GetComponents() }
		local home = Figure.INDEX[group.home]
		for i = 1, count do
			local x, y, z = v[i * 3 - 2] + c.X, v[i * 3 - 1] + c.Y, v[i * 3] + c.Z
			local ids, shares = group.ids[i], group.shares[i]
			local ax, ay, az = 0, 0, 0
			for k, id in ids do
				local m, s = rows[id] or rows[home], shares[k]
				ax += s * (m[1] + m[4] * x + m[5] * y + m[6] * z)
				ay += s * (m[2] + m[7] * x + m[8] * y + m[9] * z)
				az += s * (m[3] + m[10] * x + m[11] * y + m[12] * z)
			end
			local ex = b[1] + b[4] * ax + b[5] * ay + b[6] * az
			local ey = b[2] + b[7] * ax + b[8] * ay + b[9] * az
			local ez = -(b[3] + b[10] * ax + b[11] * ay + b[12] * az)
			sd[i] = 1 / ez
			sx[i] = w / 2 + ex / ez * focus
			sy[i] = h / 2 - ey / ez * focus
			if ez < 0.3 then
				sd[i] = -1
			end
			px[i] = rows[ids[1]] or rows[home]
		end
		local picture
		if group.name == "face" then
			local which = view.face or "neutral"
			faces[which] = faces[which] or Wear.Face.paint(hero.face, which, FACE)
			picture = faces[which]
		elseif group.sheet then
			local one = painted[group.sheet]
			if not one then
				local sheet = hero.sheets[group.sheet]
				one = sheet:Paint(function(value)
					return value // 65536 / 255, value // 256 % 256 / 255, value % 256 / 255
				end, function() end)
				painted[group.sheet] = one
			end
			picture = one
		end
		local wide = if picture then math.sqrt(buffer.len(picture) / 4) // 1 else 0
		local face, fn, fc, fu = group.face, group.faceNormal, group.faceColour, group.faceUv
		local uvs, colours = group.uvs, group.colours
		local bright = if group.light then 1.12 elseif group.material == "Neon" then 1 else nil
		local clear = group.transparency
		for t = 1, #face, 3 do
			local i, j, k = face[t], face[t + 1], face[t + 2]
			local x0, y0, x1, y1, x2, y2 = sx[i], sy[i], sx[j], sy[j], sx[k], sy[k]
			if sd[i] < 0 or sd[j] < 0 or sd[k] < 0 then
				continue
			end
			local area = (x1 - x0) * (y2 - y0) - (x2 - x0) * (y1 - y0)
			if area >= 0 then
				continue -- seen from behind
			end
			local minx, maxx =
				math.max(0, math.floor(math.min(x0, x1, x2))),
				math.min(w - 1, math.ceil(math.max(x0, x1, x2)))
			local miny, maxy =
				math.max(0, math.floor(math.min(y0, y1, y2))),
				math.min(h - 1, math.ceil(math.max(y0, y1, y2)))
			if minx > maxx or miny > maxy then
				continue
			end
			local d0, d1, d2 = sd[i], sd[j], sd[k]
			local function lamp(corner: number, vertex: number): number
				if bright then
					return bright
				end
				local m = px[vertex]
				local a, bb, cc = n[fn[corner] * 3 - 2], n[fn[corner] * 3 - 1], n[fn[corner] * 3]
				local nx = m[4] * a + m[5] * bb + m[6] * cc
				local ny = m[7] * a + m[8] * bb + m[9] * cc
				local nz = m[10] * a + m[11] * bb + m[12] * cc
				return 0.86 + 0.2 * math.max(-0.3, nx * lx + ny * ly + nz * lz)
			end
			local l0, l1, l2 = lamp(t, i), lamp(t + 1, j), lamp(t + 2, k)
			local c0, c1, c2 = colours[fc[t]] % 16777216, colours[fc[t + 1]] % 16777216, colours[fc[t + 2]] % 16777216
			local r0, g0, b0 = c0 // 65536, c0 // 256 % 256, c0 % 256
			local r1, g1, b1 = c1 // 65536, c1 // 256 % 256, c1 % 256
			local r2, g2, b2 = c2 // 65536, c2 // 256 % 256, c2 % 256
			local u0, v0, u1, v1, u2, v2 =
				uvs[fu[t] * 2 - 1],
				uvs[fu[t] * 2],
				uvs[fu[t + 1] * 2 - 1],
				uvs[fu[t + 1] * 2],
				uvs[fu[t + 2] * 2 - 1],
				uvs[fu[t + 2] * 2]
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
					if d <= buffer.readf32(depth, at) or d > nearest then
						continue
					end
					w0, w1, w2 = w0 * d0 / d, w1 * d1 / d, w2 * d2 / d
					local light = w0 * l0 + w1 * l1 + w2 * l2
					local r, g, bl =
						(w0 * r0 + w1 * r1 + w2 * r2) * light,
						(w0 * g0 + w1 * g1 + w2 * g2) * light,
						(w0 * b0 + w1 * b1 + w2 * b2) * light
					if picture then
						-- Between four texels, as the engine does it.
						local u = math.clamp((w0 * u0 + w1 * u1 + w2 * u2) * wide - 0.5, 0, wide - 1.001)
						local vv = math.clamp((w0 * v0 + w1 * v1 + w2 * v2) * wide - 0.5, 0, wide - 1.001)
						local iu, iv = u // 1, vv // 1
						local su, sv = u - iu, vv - iv
						local p = (iv * wide + iu) * 4
						local q = p + wide * 4
						local a, b, e, f = (1 - su) * (1 - sv), su * (1 - sv), (1 - su) * sv, su * sv
						local pr = buffer.readu8(picture, p) * a
							+ buffer.readu8(picture, p + 4) * b
							+ buffer.readu8(picture, q) * e
							+ buffer.readu8(picture, q + 4) * f
						local pg = buffer.readu8(picture, p + 1) * a
							+ buffer.readu8(picture, p + 5) * b
							+ buffer.readu8(picture, q + 1) * e
							+ buffer.readu8(picture, q + 5) * f
						local pb = buffer.readu8(picture, p + 2) * a
							+ buffer.readu8(picture, p + 6) * b
							+ buffer.readu8(picture, q + 2) * e
							+ buffer.readu8(picture, q + 6) * f
						r, g, bl = r * pr / 255, g * pg / 255, bl * pb / 255
					end
					if clear > 0 then
						r = r * (1 - clear) + buffer.readu8(colour, at) * clear
						g = g * (1 - clear) + buffer.readu8(colour, at + 1) * clear
						bl = bl * (1 - clear) + buffer.readu8(colour, at + 2) * clear
					else
						buffer.writef32(depth, at, d)
					end
					buffer.writeu8(colour, at, clampByte(r))
					buffer.writeu8(colour, at + 1, clampByte(g))
					buffer.writeu8(colour, at + 2, clampByte(bl))
				end
			end
		end
	end
	-- Two by two pixels to one.
	local small = buffer.create(WIDE * TALL * 4)
	for y = 0, TALL - 1 do
		for x = 0, WIDE - 1 do
			local a = (y * 2 * w + x * 2) * 4
			for k = 0, 2 do
				local sum = buffer.readu8(colour, a + k)
					+ buffer.readu8(colour, a + 4 + k)
					+ buffer.readu8(colour, a + w * 4 + k)
					+ buffer.readu8(colour, a + w * 4 + 4 + k)
				buffer.writeu8(small, (y * WIDE + x) * 4 + k, sum / 4)
			end
			buffer.writeu8(small, (y * WIDE + x) * 4 + 3, 255)
		end
	end
	return small
end

