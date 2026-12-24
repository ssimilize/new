--!native
--!optimize 2
--[[
	Draw: a hero into pixels, for the films of this lane. The lamp of systems/hero/tools/view as a module, so that one run draws
	many heroes one after the other (never several runs side by side), at any size, any moment and with a living face.

		local draw = require("./Draw")
		draw.Wear, draw.piece(path), draw.look(words) -> look      words as for view: "style", "try", "encore+hat/propcap"
		draw.hero(look, far?) -> hero
		draw.frame(hero, view, wide, tall) -> buffer               view: yaw up at tall roll?, pose face wind lift after | actor
		draw.actor(hero, { pose, look? }) -> actor                 a hero that lives: actor:Run(seconds, { pose, wind, lift, move })
		draw.page(cells, columns, wide, tall, path)
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("../../../scripts/runtime/Loader")
local png = require("../../hero/tools/png")

local V3, CFrame = roblox.Vector3, require("../../../scripts/runtime/FixedCFrame")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Figure = Wear.Figure
local rad = math.rad

local Draw = { Wear = Wear, CFrame = CFrame, V3 = V3, Loader = Loader }

local systems = {}
for _, folder in fs.readDir("systems") do
	if string.sub(folder, 1, 4) == "hero" and fs.isDir("systems/" .. folder .. "/src/shared/Wear") then
		table.insert(systems, folder)
	end
end
table.sort(systems)

function Draw.piece(path: string): any
	for _, system in systems do
		if fs.isFile("systems/" .. system .. "/src/shared/Wear/" .. path .. ".luau") then
			local name = string.gsub("_" .. system, "_(%l)", string.upper)
			return Loader.get("Systems." .. name .. ".Wear." .. string.gsub(path, "/", "."))
		end
	end
	error("no system hero* has a piece " .. path, 0)
end

function Draw.look(words: string, env: any?): any
	local list = string.split(words, "+")
	for key, value in env or {} do
		process.env[key] = value
	end
	local look
	for _, system in systems do
		if not look and fs.isFile("systems/" .. system .. "/preview/looks/" .. list[1] .. ".luau") then
			look = require("../../" .. system .. "/preview/looks/" .. list[1])(Wear, Draw.piece, Loader.get("Systems.Hero.Looks"))
		end
	end
	look = table.clone(look or Loader.get("Systems.Hero.Looks")[list[1]] or error("there is no look " .. list[1], 0))
	for key in env or {} do
		process.env[key] = nil
	end
	if #list > 1 then
		local slots, pieces = {}, {}
		for i = 2, #list do
			slots[string.match(list[i], "^%w+")] = true
		end
		for _, one in look.pieces do
			if not slots[if type(one) == "string" then string.match(one, "^%w+") else one.slot] then
				table.insert(pieces, one)
			end
		end
		look.pieces = table.move(list, 2, #list, #pieces + 1, pieces)
	end
	return look
end

function Draw.hero(look: any, far: boolean?): any
	local hero = Wear.dress(look, Draw.piece, far)
	for _, why in hero.failed do
		print("LEFT OUT: " .. string.sub(why, 1, 300))
	end
	hero.look, hero.far = look, far
	hero.painted, hero.faces = {}, {}
	return hero
end

local SS = 2
local FACE = 512

-- Simulates her as the game does: pose, hair, own chains, and the living face when the kit has one.
local Actor = {}
Actor.__index = Actor

function Draw.actor(hero: any, o: any?): any
	o = o or {}
	local self = setmetatable({
		hero = hero,
		mover = Wear.Poses.new(o.pose or "stand"),
		sway = Wear.Sway.new(hero.chains),
		place = CFrame.new(),
		speed = V3.new(0, 0, 0),
		time = 0,
		lift = 0,
		still = o.still,
	}, Actor)
	if o.still then
		self.now = Figure.solve(
			CFrame.new(0, Figure.FOOT, 0),
			{ leftshoulder = V3.new(4, 0, -13), rightshoulder = V3.new(4, 0, 13) },
			{}
		)
		self.sway:Step(0, self.now, {})
	else
		self:Step(0)
	end
	return self
end

function Actor:Step(dt: number, o: any?)
	o = o or {}
	self.time += dt
	if o.pose then
		self.mover:Set(o.pose, o.share)
	end
	self.lift += ((o.lift or 0) - self.lift) * (1 - math.exp(-dt * 6))
	if o.lift and dt >= 1 / 30 then
		self.lift = o.lift
	end
	if o.speed then
		self.place += o.speed * dt
	end
	if o.turn then
		self.place *= CFrame.Angles(0, rad(o.turn * dt), 0)
	end
	self.mover:Step(dt)
	local angles = self.mover.angles
	if o.more then
		angles = table.clone(angles)
		for name, more in o.more do
			angles[name] = (angles[name] or V3.new()) + more
		end
	end
	self.now = Figure.solve(self.mover:Root(self.place), angles, self.now or {})
	self.sway:Step(dt, self.now, {
		wings = self.mover.wings,
		hands = self.mover.hands,
		wind = o.wind,
		lift = self.lift,
		mood = o.mood,
	})
end

function Actor:Run(seconds: number, o: any?): any
	for _ = 1, math.ceil(seconds * 60 - 0.01) do
		self:Step(1 / 60, o)
	end
	return self
end

local function clampByte(v: number): number
	return if v < 0 then 0 elseif v > 255 then 255 else v
end

-- The picture of a sheet of hers, as painted.
function Draw.frame(hero: any, view: any, WIDE: number, TALL: number): buffer
	local painted, faces = hero.painted, hero.faces
	local w, h = WIDE * SS, TALL * SS
	local depth, colour = buffer.create(w * h * 4), buffer.create(w * h * 4)
	buffer.fill(depth, 0, 0)
	for y = 0, h - 1 do
		local t = y / h
		local word = (150 + 40 * t) // 1 + ((196 + 24 * t) // 1) * 256 + 240 * 65536 + 255 * 16777216
		for x = 0, w - 1 do
			buffer.writeu32(colour, (y * w + x) * 4, word)
		end
	end
	local now, warps, skinned = nil, nil, nil
	if view.actor then
		now, warps, skinned = view.actor.now, table.clone(view.actor.sway.warps), view.actor.pixels
	else
		local actor = Draw.actor(hero, { pose = view.pose or "stand", still = view.pose == nil })
		if view.pose then
			actor:Run(view.after or 1.4, { wind = view.wind, lift = view.lift })
			view.face = view.face or actor.mover.face
		end
		now, warps = actor.now, table.clone(actor.sway.warps)
	end
	for i = 1, #Figure.JOINTS do
		warps[i] = Figure.warp(now, CFrame.new(), i)
	end
	local far = view.tall / 2 / math.tan(rad(14))
	local eye = CFrame.new(view.at or V3.new(0, 3.1, 0))
		* CFrame.Angles(0, rad(view.yaw), 0)
		* CFrame.Angles(rad(-(view.up or 6)), 0, 0)
		* CFrame.new(0, 0, far)
	-- The hero looks along -Z; yaw 180 shows the front.
	local back = eye:Inverse()
	local nearest = if view.clip then 1 / (far - view.clip) else math.huge
	local focus = h / 2 / math.tan(rad(14))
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
			px[i] = rows[ids[1]] or rows[home]
		end
		local picture
		if group.name == "face" then
			local which = view.face or "neutral"
			picture = skinned
			if not picture then
				faces[which] = faces[which] or Wear.Face.paint(hero.face, which, FACE)
				picture = faces[which]
			end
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
		local bright = group.light
		local neon = group.painted and group.material == "Neon" -- as painted; see Fill.tone
		local clear = group.transparency
		for t = 1, #face, 3 do
			local i, j, k = face[t], face[t + 1], face[t + 2]
			local x0, y0, x1, y1, x2, y2 = sx[i], sy[i], sx[j], sy[j], sx[k], sy[k]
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
				if neon then
					return if group.finish == "shine" then 0.6 / 0.56 else 1 -- the picture here is not dimmed
				elseif bright then
					return 1.12
				end
				local m = px[vertex]
				local a, bb, cc = n[fn[corner] * 3 - 2], n[fn[corner] * 3 - 1], n[fn[corner] * 3]
				local nx = m[4] * a + m[5] * bb + m[6] * cc
				local ny = m[7] * a + m[8] * bb + m[9] * cc
				local nz = m[10] * a + m[11] * bb + m[12] * cc
				return 0.86 + 0.2 * math.max(-0.3, nx * lx + ny * ly + nz * lz)
			end
			local l0, l1, l2 = lamp(t, i), lamp(t + 1, j), lamp(t + 2, k)
			local c0, c1, c2 =
				colours[fc[t]] % 16777216, colours[fc[t + 1]] % 16777216, colours[fc[t + 2]] % 16777216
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

function Draw.page(cells: { buffer }, columns: number, wide: number, tall: number, path: string)
	columns = math.min(columns, #cells)
	local rows = math.ceil(#cells / columns)
	local page = buffer.create(columns * wide * rows * tall * 4)
	for i, one in cells do
		local x, y = (i - 1) % columns * wide, (i - 1) // columns * tall
		for row = 0, tall - 1 do
			buffer.copy(page, ((y + row) * columns * wide + x) * 4, one, row * wide * 4, wide * 4)
		end
	end
	png(path, page, columns * wide, rows * tall)
	print(path)
end

-- A shot of the head, from the front (180), a little aside (145), the side (95), behind (0).
function Draw.head(yaw: number, more: any?): any
	local view: any = { yaw = yaw, up = 3, at = V3.new(0, 4.5, 0), tall = 4 }
	for key, value in more or {} do
		view[key] = value
	end
	return view
end

return Draw
