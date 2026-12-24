--!native
--!optimize 2
--[[
	A quick look at a hero, in seconds and without a browser: numbers of packages/Wear -> triangles -> one PNG.

		lune run systems/hero/tools/view <look> [views] [out]
	look    a file of systems/hero*/preview/looks, without .luau, or a name of systems/hero Looks. With other pieces on:
	        storm+wings/ember+hair/spark:front+hair/starfall:back
	views   a word: turn (default), wide, head, face, hands, rest, held (a thing in her hand), friend, poses, moves (needs a pose),
	        close, awake
	out     name of the picture in build/shots (default hero_view)

	A film: ... film <out> "stand:0.3 cheer:1.2 press=1 land:0.6" [pictures] [yaw]
		pose or act : seconds, one after the other; between them press=1 (weight comes down), speed=22, lean=8,0, low=0.4,
		wind=0,0,20 (how the air moves). So many pictures (16), evenly spread, eight in a row. It says how long a step takes.

	It is a rough lamp (no shadows, no glow); what counts at the end is tools/shot.py.
]]
local fs = require("@lune/fs")
local process = require("@lune/process")
local roblox = require("@lune/roblox")
local Loader = require("../../../scripts/runtime/Loader")
local png = require("./png")

local V3, CFrame = roblox.Vector3, require("../../../scripts/runtime/FixedCFrame")
Loader.init((string.gsub(string.gsub(process.cwd, "\\", "/"), "/$", "")))
local Wear = Loader.get("Packages.Wear")
local Figure = Wear.Figure
-- ROWS=build/tmp/rows.luau: poses to try out, a file that returns function(Poses, P) and writes into Poses.ROWS.
if process.env.ROWS then
	require("../../../" .. string.gsub(process.env.ROWS, "%.luau$", ""))(Wear.Poses, Wear.Poses.Acts.P)
end
Wear.THIN, Wear.NET = tonumber(process.env.THIN) or Wear.THIN, tonumber(process.env.NET) or Wear.NET

local name, set, out = process.args[1] or "bare", process.args[2] or "turn", process.args[3] or "hero_view"
-- A piece by its path, "hair/spark": a file of any system whose name begins with hero (as the game's Make.piece).
local systems = {}
for _, folder in fs.readDir("systems") do
	if string.sub(folder, 1, 4) == "hero" and fs.isDir("systems/" .. folder .. "/src/shared/Wear") then
		table.insert(systems, folder)
	end
end
table.sort(systems)
local function piece(path: string): any
	for _, system in systems do
		if fs.isFile("systems/" .. system .. "/src/shared/Wear/" .. path .. ".luau") then
			local name = string.gsub("_" .. system, "_(%l)", string.upper)
			return Loader.get("Systems." .. name .. ".Wear." .. string.gsub(path, "/", "."))
		end
	end
	error("no system hero* has a piece " .. path, 0)
end
-- A look is a file of any preview/looks of theirs, or a name in Systems/Hero/Looks.
local function lookOf(name: string): any
	for _, system in systems do
		if fs.isFile("systems/" .. system .. "/preview/looks/" .. name .. ".luau") then
			return require("../../" .. system .. "/preview/looks/" .. name)(
				Wear,
				piece,
				Loader.get("Systems.Hero.Looks")
			)
		end
	end
	return Loader.get("Systems.Hero.Looks")[name] or error("there is no look " .. name, 0)
end
-- "storm+wings/ember+hair/spark:front": the look with other pieces in place of those of the same slot.
local words = string.split(name, "+")
local look = table.clone(lookOf(words[1]))
if #words > 1 then
	local slots, pieces = {}, {}
	for i = 2, #words do
		slots[string.match(words[i], "^%w+")] = true
	end
	for _, one in look.pieces do
		if not slots[if type(one) == "string" then string.match(one, "^%w+") else one.slot] then
			table.insert(pieces, one)
		end
	end
	look.pieces = table.move(words, 2, #words, #pieces + 1, pieces)
end
look.fabric = process.env.FABRIC -- FABRIC=galaxy: all her clothes of it (packages/Wear/Stuff)
local began = os.clock()
local far = string.find(out, "far") ~= nil
local hero = Wear.dress(look, piece, far, if set == "film" then 256 else nil)
local made = os.clock()
print(
	string.format(
		"%s: %d triangles, %d bones, made in %.2f s",
		name,
		hero.triangles,
		hero.bones,
		made - began
	)
)
for _, why in hero.failed do
	print("LEFT OUT: " .. why)
end
local sums: { [string]: { number } } = {}
for _, piece in hero.pieces do
	local sum = sums[piece.name] or { 0, 0 }
	sums[piece.name] = sum
	sum[1] += piece.triangles
	sum[2] += piece.ink
end
local said = {}
for key, sum in sums do
	table.insert(said, string.format("%s %d+%d", key, sum[1], sum[2]))
end
table.sort(said)
print(table.concat(said, "  "))

local rad = math.rad
local ONE = { angles = { leftshoulder = V3.new(4, 0, -13), rightshoulder = V3.new(4, 0, 13) } }
local function turn(yaw: number, more: any?): any
	local view = { yaw = yaw, up = 6, at = V3.new(0, 3.1, 0), tall = 7, angles = ONE.angles }
	for key, value in more or {} do
		view[key] = value
	end
	return view
end
local HEAD = { at = V3.new(0, 4.5, 0), tall = 4, up = 3 }
local function head(yaw: number, more: any?): any
	local view = turn(yaw, HEAD)
	for key, value in more or {} do
		view[key] = value
	end
	return view
end
local WIDER = { tall = 8.2, at = V3.new(0, 2.9, 0) }
-- Close to her right hand; whatever stands before it is cut away.
local function hand(yaw: number, hands: any, more: any?): any
	local view = turn(yaw, {
		tall = 1.25,
		at = V3.new(1.62, 1.74, 0),
		clip = 0.62,
		hands = hands,
		angles = { rightshoulder = V3.new(0, 0, 47), leftshoulder = V3.new(0, 0, -47) },
	})
	for key, value in more or {} do
		view[key] = value
	end
	return view
end
local FIST = V3.new(1, 1, 1)
-- Legs and arms apart, so that nothing covers the trousers.
local SPREAD = {
	lefthip = V3.new(0, 0, -16),
	righthip = V3.new(0, 0, 16),
	leftshoulder = V3.new(0, 0, -44),
	rightshoulder = V3.new(0, 0, 44),
}
-- Her right hand as it hangs, from the same sides as on the sheets.
local function rest(yaw: number): any
	return turn(yaw, { tall = 1.3, at = V3.new(0.82, 1.78, 0), hands = V3.new(2, 2, 2) })
end
local SETS = {
	rest = { rest(180), rest(145), rest(90), rest(0) },
	hands = {
		hand(180, 0.2),
		hand(130, 0.2),
		hand(20, 0.2),
		hand(180, FIST),
		hand(130, FIST),
		hand(20, FIST),
	},
	turn = { turn(180), turn(145), turn(90), turn(0) },
	wide = { turn(180, WIDER), turn(140, WIDER), turn(0, WIDER), turn(-35, WIDER) },
	head = {
		head(180),
		head(145),
		head(95),
		head(0),
		head(150, { up = -35 }),
		head(215, { up = 45 }),
		head(180, { face = "joy" }),
		head(160, { face = "determined" }),
	},
	face = { head(180, { tall = 2.3 }), head(148, { tall = 2.3 }) },
	poses = {},
	moves = {},
}
-- A pose is held for `after` seconds first, so that hair, scarf and wings are where they would be.
local function pose(name: string, yaw: number, more: any?): any
	local view = turn(yaw, { tall = 8.4, at = V3.new(0, 3.1, 0), pose = name, after = 1.4 })
	for key, value in more or {} do
		view[key] = value
	end
	return view
end
SETS.poses = {
	pose("stand", 158),
	pose("run", 122),
	pose("hop", 150),
	pose("ready", 128),
	pose("fly", 128, { wind = V3.new(0, 0, 22) }),
	pose("dive", 105, { at = V3.new(0, 3.6, 0), wind = V3.new(0, 24, 0) }),
	pose("tuck", 130),
	pose("fall", 130, { wind = V3.new(0, 18, 0) }),
	pose("carry", 160),
	pose("land", 140),
	pose("cheer", 170),
	pose("float", 150),
	pose("power", 165),
	pose("gather", 150),
	pose("wave", 170),
	pose("star", 165),
}
-- What she holds, from near: as she stands, from her side, with her arm up and falling.
do
	local near = { tall = 4.9, at = V3.new(0.9, 3.3, 0) }
	SETS.held = {
		pose("stand", 180, near),
		pose("stand", 135, near),
		pose("wave", 180, { tall = 5.6, at = V3.new(0.9, 3.6, 0) }),
		pose("fall", 150, { tall = 7.4, at = V3.new(0.4, 3.6, 0), wind = V3.new(0, 20, 0) }),
	}
end
-- Her companion: beside her, from near, from its other side, and in a run.
do
	local near = { tall = 2, at = V3.new(-2.12, 4.7, -0.28) }
	SETS.friend = {
		pose("stand", 180, { tall = 5.4, at = V3.new(-0.95, 4.1, 0) }),
		pose("stand", 176, near),
		pose("stand", 232, near),
		pose("run", 160, { tall = 6.6, at = V3.new(-0.7, 3.5, 0), wind = V3.new(0, 0, 22) }),
	}
end
local chosen = process.args[4]
if chosen then
	local one = pose(chosen, 150)
	SETS.poses = { one, pose(chosen, 90), pose(chosen, 180), pose(chosen, 20) }
	SETS.moves = {}
	for i = 1, 8 do
		SETS.moves[i] = pose(chosen, 110, { after = 1 + i * 0.06 })
	end
end
table.insert(SETS.hands, pose("star", 180, { tall = 2.2, at = V3.new(1.5, 4.3, 0) }))
table.insert(SETS.hands, pose("stand", 158, { tall = 2.6, at = V3.new(0, 1.6, 0) }))
SETS.close = {
	turn(180, {
		tall = 2.4,
		at = V3.new(0, 1.7, 0),
		angles = SPREAD,
	}),
	turn(180, {
		tall = 2.4,
		at = V3.new(0, 1.7, 0),
		up = -25,
		angles = { lefthip = V3.new(50, 0, -10), leftknee = V3.new(-60, 0, 0) },
	}),
	turn(140, { tall = 2.4, at = V3.new(0, 2.5, 0), angles = { rightshoulder = V3.new(40, 0, 20) } }),
	turn(20, {
		tall = 2.4,
		at = V3.new(0, 1.7, 0),
		angles = SPREAD,
	}),
}
SETS.awake = {
	pose("power", 180, { lift = 0.35 }),
	pose("star", 160, { lift = 0.35 }),
	pose("power", 0, { lift = 0.35 }),
	pose("power", 180, { lift = 1, tall = 5, at = V3.new(0, 4.6, 0) }),
	pose("float", 130, { lift = 1, tall = 5, at = V3.new(0, 4.6, 0) }),
	pose("gather", 90, { lift = 1, tall = 5, at = V3.new(0, 4.4, 0) }),
}
if set == "film" then
	local mover, sway = Wear.Poses.new("stand"), Wear.Sway.new(hero.chains)
	mover.Hold = hero.holds
	local count, yaw = tonumber(process.args[5]) or 16, tonumber(process.args[6]) or 150
	local parts, long = {}, 0
	for _, word in string.split(process.args[4] or "stand:1", " ") do
		local pose, seconds = string.match(word, "^(%w+):([%d%.]+)$")
		if pose then
			long += tonumber(seconds) :: number
			table.insert(parts, { pose = pose, seconds = tonumber(seconds) } :: any)
		else
			local key, value = string.match(word, "^(%w+)=(%S+)$")
			local n = {}
			for _, one in string.split(assert(value, "not understood: " .. word), ",") do
				table.insert(n, tonumber(one) or 0)
			end
			table.insert(parts, { key = key, n = n } :: any)
		end
	end
	local time, next, spent, steps, wind = 0, 0, 0, 0, V3.zero
	SETS.film = {}
	for _, part in parts do
		if part.pose then
			mover:Set(part.pose)
			local ends = time + part.seconds
			while time < ends - 1e-6 do
				local began = os.clock()
				mover:Step(1 / 60)
				local now = Figure.solve(mover:Root(CFrame.new()), mover.angles, {})
				spent += os.clock() - began
				steps += 1
				sway:Step(1 / 60, now, {
					wings = mover.wings,
					hands = mover.hands,
					wind = wind,
					event = if part.pose == "use" then "use" else nil, -- and what she holds answers
					since = time - (ends - part.seconds),
				})
				time += 1 / 60
				if time >= next - 1e-6 and #SETS.film < count then
					next += long / count
					table.insert(
						SETS.film,
						turn(yaw, {
							tall = 7.4,
							at = V3.new(0, 3.05, 0),
							up = 5,
							now = now,
							warps = table.clone(sway.warps),
							face = mover.face,
						})
					)
				end
			end
		elseif part.key == "press" then
			mover:Press(part.n[1])
		elseif part.key == "speed" then
			mover.Speed = part.n[1]
		elseif part.key == "low" then
			mover.Low = part.n[1]
		elseif part.key == "lean" then
			mover.Lean = roblox.Vector2.new(part.n[1], part.n[2])
		elseif part.key == "wind" then
			wind = V3.new(part.n[1], part.n[2], part.n[3])
		end
	end
	print(string.format("%.2f s of film, %.3f ms a step of the pose", time, spent / steps * 1000))
end
local views = SETS[set]

local WIDE, TALL, SS =
	if set == "wide"
		then 560
		elseif set == "poses" or set == "moves" then 480
		elseif set == "film" then 236
		else 440,
	if set == "face" then 440 elseif set == "film" then 270 else 520,
	2
local FACE = 512
local painted = {}
local faces = {}

local function clampByte(v: number): number
	return if v < 0 then 0 elseif v > 255 then 255 else v
end

local function draw(view: any): buffer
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
	local now, warps = view.now, view.warps or {}
	if now then
		warps = warps -- a picture of a film: all is there
	elseif view.pose then
		local mover, sway = Wear.Poses.new("stand"), Wear.Sway.new(hero.chains)
		mover.Hold = hero.holds
		mover:Set(view.pose)
		local steps = math.ceil(view.after * 60)
		for _ = 1, steps do
			mover:Step(1 / 60)
			now = Figure.solve(mover:Root(CFrame.new()), mover.angles, {})
			sway:Step(
				1 / 60,
				now,
				{ wings = mover.wings, hands = mover.hands, wind = view.wind, lift = view.lift }
			)
		end
		warps = sway.warps
		view.face = view.face or mover.face
	else
		now = Figure.solve(CFrame.new(0, Figure.FOOT, 0), view.angles or {}, {})
		local sway = Wear.Sway.new(hero.chains)
		local hands = view.hands and { [1] = view.hands, [-1] = view.hands }
		sway:Step(0, now, { hands = hands })
		warps = sway.warps
	end
	for i = 1, #Figure.JOINTS do
		warps[i] = Figure.warp(now, CFrame.new(), i)
	end
	local far = view.tall / 2 / math.tan(rad(14))
	local eye = CFrame.new(view.at)
		* CFrame.Angles(0, rad(view.yaw), 0)
		* CFrame.Angles(rad(-view.up), 0, 0)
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
			faces[which] = faces[which] or Wear.Face.paint(hero.face, which, FACE)
			picture = faces[which]
		elseif group.sheet then
			local one = painted[group.sheet]
			if not one then
				local began = os.clock()
				local sheet = hero.sheets[group.sheet]
				one = sheet:Paint(function(value)
					return value // 65536 / 255, value // 256 % 256 / 255, value % 256 / 255
				end, function() end)
				painted[group.sheet] = one
				print(
					string.format(
						"%s: %d islands, %.0f texels a stud, painted in %.2f s",
						group.sheet,
						#sheet.islands,
						sheet.scale,
						os.clock() - began
					)
				)
				png("build/shots/" .. out .. "_" .. group.sheet .. ".png", one, sheet.side, sheet.side)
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

local columns = math.min(#views, if set == "film" then 8 else 4)
local rows = math.ceil(#views / columns)
local sheet = buffer.create(columns * WIDE * rows * TALL * 4)
for i, view in views do
	local one = draw(view)
	local x, y = (i - 1) % columns * WIDE, (i - 1) // columns * TALL
	for row = 0, TALL - 1 do
		buffer.copy(sheet, ((y + row) * columns * WIDE + x) * 4, one, row * WIDE * 4, WIDE * 4)
	end
end
png("build/shots/" .. out .. ".png", sheet, columns * WIDE, rows * TALL)
print(string.format("drawn in %.2f s: build/shots/%s.png", os.clock() - made, out))
