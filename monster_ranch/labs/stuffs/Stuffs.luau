--!native
--!optimize 2
--[[
	Stuffs: what a monster is made of. A finished body goes in, the same body made of ink, jelly, clay, plush, foil, paint,
	film, fluff or moon comes out. No new model, no upload: shape, picture and small pieces are made on this client from the
	body's own numbers, a little a frame.

		Stuffs.List                                      the nine names, in the order of the book
		Stuffs.Of[name]                                  the recipe, one row (below)
		Stuffs.make(line, stage, name, far, rest) -> template     what Shapes.make gives, so Puppet:Wear takes it; yields
		    also: frames = { picture }  (film)   triangles, bytes, seconds, parts[i].look = { Material, Reflectance ... }

		local stuffs = Stuffs.new()                      the same shape of API as Skins
		stuffs:Get(form, name, fn, far?) -> giveBack     form = "staticat/3"; fn(template) when it is made
		stuffs:Destroy()

		local dressed = Stuffs.wear(critter, template)   puts it on; dressed:Step(t) every frame, dressed:Destroy()

	A RECIPE (all lengths in body heights, colours Vector3 0..1; `k` is described at `context`):
	  colours   { most, apart }   snaps the coat to so many colours; nil = it keeps its soft changes
	  tint      fn(colour) -> colour                   the coat's colours in this stuff
	  height    fn(k) -> fn(place, normal) -> number   how far the skin moves out
	  shade     fn(k) -> fn(place, normal, colour, hollow, still) -> colour      the picture
	  drawing   fn(colour) -> colour                   what happens to eyes and mouth (nil = nothing)
	  add       fn(k, skin, extra)                     small pieces: stitches, tufts, a knot
	  look      properties of the parts                shell = the body once more, see-through (jelly) or as a rim
	  move      { beat = pictures a second, wobble, float, flicker, glow }
	A tenth stuff is one more row; it needs no line of code outside of its own functions.
]]

local AssetService = game:GetService("AssetService") :: any
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Here = script.Parent
if not Here:FindFirstChild("Unpack") then -- in the lab it lives outside of Critters
	local player = game:GetService("Players").LocalPlayer
	Here = if player
		then player:WaitForChild("PlayerScripts"):WaitForChild("Core"):WaitForChild("Critters")
		else game:GetService("StarterPlayer").StarterPlayerScripts.Core.Critters -- Studio, Edit mode
end

local Form = require(script.Parent.Form)
local Shapes = require(Here.Shapes)
local Unpack = require(Here.Unpack)
local Tiles = require(ReplicatedStorage.Packages.Craft.Tiles)

local Stuffs = {}
Stuffs.__index = Stuffs

type Any = any

local v3, v2 = Vector3.new, Vector2.new
local floor, max, min, abs, sqrt, exp, sin, cos =
	math.floor, math.max, math.min, math.abs, math.sqrt, math.exp, math.sin, math.cos
local clamp, noise, pi = math.clamp, math.noise, math.pi
local luma = Form.luma
local ZERO, WHITE = Vector3.zero, Vector3.one
local LIGHT = v3(-0.42, 0.72, -0.55).Unit -- the light painted in: from the upper left in front of her

Stuffs.List = { "ink", "jelly", "clay", "plush", "foil", "paint", "film", "fluff", "moon" }
local Of: { [string]: Any } = {}
Stuffs.Of = Of
Stuffs.Side = 1024 -- widest picture of one part; 512 paints four times as fast

-- ─── Colours ─────────────────────────────────────────────────────────────────────────

local function hex(value: number): Vector3
	return v3(value // 65536, value // 256 % 256, value % 256) / 255
end

local function smooth(a: number, b: number, x: number): number
	local u = clamp((x - a) / (b - a), 0, 1)
	return u * u * (3 - 2 * u)
end

-- More or less colour, brighter or darker, around the colour's own grey.
local function vivid(c: Vector3, much: number, light: number?): Vector3
	local g = luma(c)
	local out = (WHITE * g + (c - WHITE * g) * much) * (light or 1)
	return v3(clamp(out.X, 0, 1), clamp(out.Y, 0, 1), clamp(out.Z, 0, 1))
end

local function mix(a: Vector3, b: Vector3, u: number): Vector3
	return a + (b - a) * u
end

-- The same colour at another brightness (0..1); pale ones and dark ones come closer together.
local function valued(c: Vector3, low: number, high: number): Vector3
	local g = max(luma(c), 0.02)
	local want = low + (high - low) * g
	local out = c * (want / g)
	local top = max(out.X, out.Y, out.Z)
	return if top > 1 then mix(out / top, WHITE, min(1, (top - 1) * 0.6)) else out
end

-- ─── Chance: the same body looks the same on every device ────────────────────────────

local function stream(seed: number): () -> number
	local s = seed * 7919 + 12345
	return function()
		s = (s * 16807) % 2147483647
		return s / 2147483647
	end
end

local function hash(x: number, y: number, z: number): number
	return (sin(x * 127.1 + y * 311.7 + z * 74.7) * 43758.5453) % 1
end

-- So many points on a skin, at least `apart` from each other: { { at, out, i (welded corner), size } }
local function scatter(
	skin: Any,
	many: number,
	apart: number,
	random: () -> number,
	allowed: ((Vector3, Vector3, number) -> boolean)?
): { Any }
	local faces, weld, places, normals = skin.faces, skin.weld, skin.places, skin.normals
	local total, sums = 0, table.create(#faces)
	for i, f in faces do
		local a, b, c = places[weld[f[1]]], places[weld[f[2]]], places[weld[f[3]]]
		total += (b - a):Cross(c - a).Magnitude
		sums[i] = total
	end
	skin.area = total / 2
	local out, grid = {}, {}
	for _ = 1, many * 4 do
		if #out >= many then
			break
		end
		local goal, low, high = random() * total, 1, #faces
		while low < high do
			local mid = (low + high) // 2
			if sums[mid] < goal then
				low = mid + 1
			else
				high = mid
			end
		end
		local f = faces[low]
		local a, b, c = weld[f[1]], weld[f[2]], weld[f[3]]
		local u, w = random(), random()
		if u + w > 1 then
			u, w = 1 - u, 1 - w
		end
		local at = places[a] * (1 - u - w) + places[b] * u + places[c] * w
		local way = normals[a] * (1 - u - w) + normals[b] * u + normals[c] * w
		if way.Magnitude > 0.05 then
			way = way.Unit
			local i = if u > 0.5 then b elseif w > 0.5 then c else a
			if not allowed or allowed(at, way, i) then
				local free = true
				local x, y, z = floor(at.X / apart), floor(at.Y / apart), floor(at.Z / apart)
				for dx = -1, 1 do
					for dy = -1, 1 do
						for dz = -1, 1 do
							local other = grid[(x + dx) * 1048576 + (y + dy) * 1024 + z + dz]
							if other and (other - at).Magnitude < apart then
								free = false
							end
						end
					end
				end
				if free then
					grid[x * 1048576 + y * 1024 + z] = at
					table.insert(out, { at = at, out = way, i = i })
				end
			end
		end
	end
	return out
end

-- Two directions along the skin; the second runs down as far as the skin lets it.
local function lay(n: Vector3): (Vector3, Vector3)
	local down = -Vector3.yAxis + n * n.Y
	if down.Magnitude < 0.12 then
		down = Vector3.zAxis - n * n.Z
	end
	down = down.Unit
	return n:Cross(down), down
end

-- ─── The crafts' own small pictures (packages/Craft/Tiles), wrapped around a body ─────

local worn: { [string]: { number } } = {}
local function tileOf(name: string, rest: () -> ()): { number }
	local list = worn[name]
	if not list then
		local base = Tiles.paint(name, rest).base
		list = table.create(65536)
		local sum = 0
		for i = 0, 65535 do
			local l = (
				buffer.readu8(base, i * 4) * 0.3
				+ buffer.readu8(base, i * 4 + 1) * 0.55
				+ buffer.readu8(base, i * 4 + 2) * 0.15
			) / 255
			list[i + 1] = l
			sum += l
		end
		local mean = sum / 65536
		for i = 1, 65536 do
			list[i] /= mean
		end
		worn[name] = list
	end
	return list
end

-- 1 = as bright as the paint. span = body heights one picture covers.
local function wrap(list: { number }, span: number): (Vector3, Vector3) -> number
	local scale = 256 / span
	local band = bit32.band
	return function(p, n)
		local x, y, z = abs(n.X), abs(n.Y), abs(n.Z)
		x, y, z = x * x * x, y * y * y, z * z * z
		local px, py, pz = floor(p.X * scale) + 65536, floor(p.Y * scale) + 65536, floor(p.Z * scale) + 65536
		return (
			list[band(py, 255) * 256 + band(pz, 255) + 1] * x
			+ list[band(pz, 255) * 256 + band(px, 255) + 1] * y
			+ list[band(py, 255) * 256 + band(px, 255) + 1] * z
		) / (x + y + z)
	end
end

--[[ context: what a recipe is given
	k.body, k.skins    from Form.read, k.skin the one it is at      k.far    the light copy: fewer and larger pieces
	k.palette          the coat's colours after `tint`              k.random()  the same numbers for the same body
	k.seam(place)      nearest seam point, distance (SEAM at most)  k.tile(name, span)  a craft's picture as fn(place, normal)
	k.scatter(...)     points on k.skin ]]
local SEAM = 0.09

-- ─── Ink: flat colours, two tones and a line ─────────────────────────────────────────

local INK = v3(0.075, 0.045, 0.12)

-- The body once more, larger and inside out: from every side one sees only its rim.
local function hull(k: Any, skin: Any, extra: Any, thick: number, colour: Vector3)
	local uv = extra:Colour(colour)
	local made = {}
	local places, normals, weld = skin.places, skin.normals, skin.weld
	for _, f in skin.faces do
		local ids = table.create(3)
		for c = 1, 3 do
			local i = weld[f[c]]
			local id = made[i]
			if not id then
				-- A line drawn by hand swells and thins out.
				local p, n = places[i], normals[i]
				local wide = thick
					* (1 + 0.45 * noise(p.X * 4, p.Y * 4, p.Z * 4))
					* (0.45 + 0.55 * skin.still[i])
				id = extra:Corner(
					p + n * wide,
					n,
					uv,
					skin.joints and skin.joints[i],
					skin.shares and skin.shares[i]
				)
				made[i] = id
			end
			ids[c] = id
		end
		extra:Face(ids[1], ids[3], ids[2])
	end
end

Of.ink = {
	colours = { 8, 0.17 },
	tint = function(c)
		return vivid(valued(mix(c, hex(0x5A4A86), 0.10), 0.17, 1.02), 1.25)
	end,
	shade = function(k)
		local palette = k.palette
		return function(p, n, c, hollow)
			local one, two, near, next = palette[1], palette[1], math.huge, math.huge
			for _, other in palette do
				local d = c - other
				local f = d:Dot(d)
				if f < near then
					one, two, near, next = other, one, f, near
				elseif f < next then
					two, next = other, f
				end
			end
			local edge = sqrt(next) - sqrt(near)
			if two ~= one and edge < 0.05 * (one - two).Magnitude + 0.004 then
				return INK
			end
			local tone = n:Dot(LIGHT) - max(0, hollow) * 0.5 + 0.06 * noise(p.X * 9, p.Y * 9, p.Z * 9)
			if tone < -0.12 then
				return one * v3(0.6, 0.52, 0.74)
			elseif tone < 0.08 then
				-- Between shadow and light: the dots of a printed comic, smaller the lighter it gets.
				local a, b = lay(n)
				local x, y = p:Dot(a) * 27, p:Dot(b) * 27
				local row = floor(y)
				x += row % 2 * 0.5
				local dx, dy = x % 1 - 0.5, y % 1 - 0.5
				local r = 0.62 * sqrt(clamp((0.08 - tone) / 0.2, 0, 1))
				return if dx * dx + dy * dy < r * r then one * v3(0.6, 0.52, 0.74) else one
			elseif tone > 0.955 then
				return mix(one, WHITE, 0.8)
			end
			return one
		end
	end,
	add = function(k, skin, extra)
		hull(k, skin, extra, if k.far then 0.019 else 0.014, INK)
	end,
	look = { Material = Enum.Material.SmoothPlastic },
}

-- ─── Jelly: a clear skin, a core that lights, air in between ─────────────────────────

Of.jelly = {
	tint = function(c)
		local bright = valued(vivid(c, 1.5), 0.3, 1)
		return bright
	end,
	height = function(k)
		return function(p, n)
			return 0.010 + 0.006 * noise(p.X * 5, p.Y * 5, p.Z * 5)
		end
	end,
	shade = function(k)
		return function(p, n, c, hollow)
			-- Light goes in at the top and gathers at the other side.
			local through = 0.5 - 0.5 * n:Dot(LIGHT)
			local deep = c * v3(0.86, 0.8, 0.92)
			local out = mix(deep, mix(c, WHITE, 0.45), smooth(0.35, 1, through) * 0.75 + max(0, n.Y) * 0.3)
			return out + WHITE * (0.10 * smooth(0.8, 0.95, n:Dot(LIGHT)))
		end
	end,
	core = 0.6,
	add = function(k, skin, extra)
		if skin.part.rigid then
			return
		end
		local random = k.random
		-- Air bubbles just under the skin.
		for _, one in
			k.scatter(skin, if k.far then 8 else 34, 0.07, function(_, way)
				return way.Y < 0.75
			end)
		do
			local r = 0.008 + 0.02 * random() ^ 2
			extra:Ball(
				CFrame.new(one.at - one.out * (r + 0.012)),
				v3(r, r, r),
				hex(0xFFFFFF),
				k.hold(skin, one.i)
			)
		end
		-- Wet lights on top, where the light falls on her.
		local lit = k.scatter(skin, if k.far then 3 else 7, 0.17, function(_, way, i)
			return way:Dot(LIGHT) > 0.93 and skin.still[i] > 0.95
		end)
		for i, one in lit do
			local a = one.out:Cross(v3(0.6, 0.2, 0.7)).Unit
			local r = 0.026 / (1 + i * 0.22)
			local frame = CFrame.fromMatrix(one.at + one.out * 0.002, a, one.out)
			extra:Ball(frame, v3(r * 1.9, 0.005, r), WHITE, k.hold(skin, one.i))
		end
	end,
	look = { Material = Enum.Material.SmoothPlastic },
	shell = { Material = Enum.Material.Glass, Transparency = 0.5, Reflectance = 0.1, CastShadow = true },
	move = { wobble = 1 },
}

-- ─── Clay: kneaded lumps, prints of thumbs, a crease where two pieces were pressed together ────

Of.clay = {
	colours = { 7, 0.2 },
	tint = function(c)
		return vivid(valued(mix(c, hex(0xB9532C), 0.22), 0.14, 0.84), 1.12)
	end,
	before = function(k)
		k.prints = {}
		for _, skin in k.skins do
			for _, one in
				k.scatter(
					skin,
					floor((if k.far then 9 else 15) * max(0.4, k.areaOf(skin))) + 3,
					0.15,
					function(at, way, i)
						return skin.still[i] > 0.98
					end
				)
			do
				local a, b = lay(one.out)
				local turn = k.random() * 6.28
				one.a, one.b = a * cos(turn) + b * sin(turn), b * cos(turn) - a * sin(turn)
				one.r = 0.055 + 0.03 * k.random()
				table.insert(k.prints, one)
			end
		end
		k.print = Form.near(k.prints, 0.1)
	end,
	height = function(k)
		return function(p, n)
			local h = 0.012 * noise(p.X * 4.3, p.Y * 4.3, p.Z * 4.3)
				+ 0.006 * noise(p.X * 10, p.Y * 10 + 5, p.Z * 10)
			local one, far = k.print(p)
			if one and far < one.r * 1.35 and n:Dot(one.out) > 0.2 then
				local u = far / one.r
				h += -0.02 * max(0, 1 - u * u) + 0.007 * exp(-((u - 1.08) / 0.18) ^ 2)
			end
			local _, near = k.seam(p)
			return h - 0.014 * exp(-(near / 0.016) ^ 2) + 0.006 * exp(-((near - 0.036) / 0.016) ^ 2)
		end
	end,
	shade = function(k)
		local tile = k.tile("clay", 1.15)
		local palette = k.palette
		return function(p, n, c, hollow)
			local out = Form.snap(palette, c)
			local value = tile(p, n)
			local light = 0.84 + 0.2 * n:Dot(LIGHT) + (value - 1) * 1.1
			local one, far = k.print(p)
			if one and far < one.r and n:Dot(one.out) > 0.2 then
				-- Loops that open to one side, as a finger leaves them.
				local d = p - one.at
				local a, b = d:Dot(one.a) / one.r, d:Dot(one.b) / one.r
				local loop = sqrt(a * a * 1.5 + (b + 0.5) ^ 2 * 0.6) + 0.05 * noise(a * 3, b * 3, one.r * 90)
				light += 0.13 * cos(loop * 38) * smooth(1, 0.72, far / one.r) - 0.05
			end
			local _, near = k.seam(p)
			light -= 0.34 * exp(-(near / 0.012) ^ 2) + max(0, hollow) * 0.12
			return out * light + v3(0.03, 0.012, 0) * light
		end
	end,
	look = { Material = Enum.Material.Plaster },
	move = { beat = 12, boil = 1 },
}

-- ─── Plush: stuffed cloth, sewn together with a thick thread ─────────────────────────

local function bar(
	extra: Any,
	uv: Vector2,
	a: Vector3,
	b: Vector3,
	out: Vector3,
	wide: number,
	tall: number,
	bones: Any,
	weights: Any
)
	local way = (b - a).Unit
	local side = way:Cross(out).Unit
	local rings = { { 0, 0.55, -0.6 }, { 0.22, 1, 0.75 }, { 0.78, 1, 0.75 }, { 1, 0.55, -0.6 } }
	local base = #extra.places
	for _, ring in rings do
		local mid = a:Lerp(b, ring[1]) + out * (tall * ring[3])
		for q = 0, 3 do
			local angle = q * pi / 2
			local d = side * (cos(angle) * wide * ring[2]) + out * (sin(angle) * tall * ring[2])
			extra:Corner(mid + d, d.Unit, uv, bones, weights)
		end
	end
	for r = 0, 2 do
		for q = 0, 3 do
			local p, o = base + r * 4 + q + 1, base + r * 4 + (q + 1) % 4 + 1
			extra:Face(p, o, p + 4)
			extra:Face(o, o + 4, p + 4)
		end
	end
end

Of.plush = {
	colours = { 7, 0.17 },
	tint = function(c)
		return vivid(valued(mix(c, hex(0xFFEBDD), 0.36), 0.36, 1.04), 1.0)
	end,
	before = function(k)
		-- One patch of another cloth, on her left flank.
		local best, most = nil, -1
		for _, skin in k.skins do
			if skin.joints then
				for i = 1, skin.count do
					local p, n = skin.places[i], skin.normals[i]
					if skin.group[i] == "core" and skin.still[i] > 0.99 then
						local value = -n.X * 0.8 - n.Z * 0.45 + n.Y * 0.2 - abs(p.Y - 0.36) * 1.3
						if value > most then
							best, most = { at = p, out = n }, value
						end
					end
				end
			end
		end
		k.patch = best
		if best then
			best.a, best.b = lay(best.out)
			best.colour = k.palette[min(#k.palette, 3)]
			local own = Form.snap(k.palette, k.colourAt(best.at))
			if (best.colour - own).Magnitude < 0.2 then
				best.colour = mix(own * 0.8, hex(0xFF6F91), 0.75)
			end
		end
	end,
	height = function(k)
		return function(p, n)
			local _, near = k.seam(p)
			return 0.044 * (1 - exp(-(near / 0.03))) - 0.018 + 0.004 * noise(p.X * 7, p.Y * 7, p.Z * 7)
		end
	end,
	shade = function(k)
		local tile = k.tile("plush", 0.45)
		local palette, patch = k.palette, k.patch
		return function(p, n, c, hollow)
			local out = Form.snap(palette, c)
			local value = tile(p, n)
			local light = 0.88
				+ 0.14 * n:Dot(LIGHT)
				+ (value - 1) * 0.42
				+ 0.05 * noise(p.X * 9, p.Y * 9, p.Z * 9)
			if patch then
				local d = p - patch.at
				if d:Dot(d) < 0.03 and n:Dot(patch.out) > 0.1 then
					local x, y = d:Dot(patch.a), d:Dot(patch.b)
					local edge = max(abs(x), abs(y))
					if edge < 0.085 then
						out = patch.colour
						-- Running stitches along its rim.
						if
							edge > 0.066
							and edge < 0.075
							and ((if abs(x) > abs(y) then y else x) * 34) % 1 < 0.6
						then
							out = hex(0xFFF6E4)
						end
						if edge > 0.08 then
							light *= 0.7
						end
					end
				end
			end
			local _, near = k.seam(p)
			light -= 0.42 * exp(-(near / 0.014) ^ 2) + max(0, hollow) * 0.10
			return out * light
		end
	end,
	add = function(k, skin, extra)
		if skin.part.rigid then
			return
		end
		for _, seam in k.seams do
			if seam.points[1].skin == skin then
				local points = seam.points
				local own = Form.snap(k.palette, skin.colours[points[#points // 2 + 1].corner])
				-- Thread one sees, in a colour she wears anyway: a red one would be a wound.
				local thread, most = vivid(own, 1.6, 0.62), 0.22
				for _, other in k.palette do
					local d = (other - own).Magnitude
					if d > most then
						thread, most = other, d
					end
				end
				thread = if luma(own) > 0.5
					then mix(vivid(thread, 1.1), thread * 0.6, 0.5)
					else mix(thread, hex(0xFFF4DE), 0.7)
				local uv = extra:Colour(thread)
				local step = if k.far then 11 else 8
				local big = if k.far then 1.35 else 1
				for i = 3, #points - 2, step do
					local one = points[i]
					local at = one.at + one.out * 0.022 -- it bridges the groove
					local side = one.along:Cross(one.out).Unit * (0.046 * big) + one.along * 0.012
					local bones, weights = k.hold(skin, one.corner)
					bar(extra, uv, at - side, at + side, one.out, 0.020 * big, 0.016 * big, bones, weights)
				end
			end
		end
	end,
	look = { Material = Enum.Material.Fabric },
}

-- ─── Foil: a balloon; welded edges, puckers, the sky in it ───────────────────────────

Of.foil = {
	tint = function(c)
		return valued(vivid(c, 1.55), 0.14, 0.9)
	end,
	height = function(k)
		return function(p, n)
			local one, near = k.seam(p)
			local h = 0.042 * (1 - exp(-near / 0.05)) - 0.012
			if one then
				-- Pulled together at the weld: short folds that run away from it.
				h += 0.0075 * sin(one.s * 170 + 2 * noise(one.s * 20, 1, 1)) * exp(-(near / 0.045) ^ 2) * smooth(
					0,
					0.012,
					near
				)
			end
			return h
		end
	end,
	shade = function(k)
		local tile = k.tile("foil", 1.1)
		return function(p, n, c, hollow)
			-- A bright room painted into it, bent by the folds: sky above, a dark line of land, light from below.
			local value = tile(p, n)
			local up = n.Y + (value - 1) * 1.1 + 0.10 * noise(p.X * 3, p.Y * 3, p.Z * 3)
			local side = n:Dot(LIGHT)
			local land = exp(-((up + 0.12) / 0.15) ^ 2)
			local light = 0.92 + 0.22 * smooth(0.05, 0.8, up) + 0.12 * smooth(-0.3, -0.85, up)
			local deep = v3(c.X * (0.35 + 0.5 * c.X), c.Y * (0.25 + 0.5 * c.Y), c.Z * (0.35 + 0.5 * c.Z))
			local out = mix(c * light, deep, 0.72 * land)
			out = mix(
				out,
				WHITE,
				0.95 * smooth(0.89, 0.94, side) + 0.5 * smooth(0.60, 0.66, up) * smooth(0.86, 0.78, up)
			)
			local one, near = k.seam(p)
			if one then
				out *= 1 - 0.35 * exp(-(near / 0.010) ^ 2) - 0.16 * (0.5 + 0.5 * sin(one.s * 170 + 2)) * exp(
					-(near / 0.04) ^ 2
				)
			end
			return out
		end
	end,
	add = function(k, skin, extra)
		if skin.part.rigid then
			return
		end
		-- The weld stands out as a flat, crimped rim: that is what tells a balloon from a toy car.
		for _, seam in k.seams do
			if seam.points[1].skin == skin then
				local points = seam.points
				local own = skin.colours[points[#points // 2 + 1].corner]
				local pale, deep = extra:Colour(mix(own, WHITE, 0.7)), extra:Colour(mix(own, WHITE, 0.15))
				local step = if k.far then 3 else 2
				local before
				local n = 0
				for i = 1, #points, step do
					local one = points[i]
					local fade = min(1, i / 6, (#points - i) / 6)
					local bones, weights = k.hold(skin, one.corner)
					local side = one.along:Cross(one.out).Unit
					local at = one.at + one.out * k.lift(one)
					local tall = (0.046 + (if n % 2 == 0 then 0.004 else -0.002)) * fade
					local lean = side * (if n % 2 == 0 then 0.0035 else -0.0035)
					local uv = if n % 2 == 0 then pale else deep
					local low, top = at - one.out * 0.006, at + one.out * tall + lean
					local now = {
						extra:Corner(low, side, uv, bones, weights),
						extra:Corner(top, side, uv, bones, weights),
						extra:Corner(low, -side, uv, bones, weights),
						extra:Corner(top, -side, uv, bones, weights),
					}
					if before then
						extra:Face(before[1], now[1], before[2])
						extra:Face(now[1], now[2], before[2])
						extra:Face(before[3], before[4], now[3])
						extra:Face(now[3], before[4], now[4])
					end
					before = now
					n += 1
				end
			end
		end
		if skin == k.main then
			k.knot(skin, extra)
		end
	end,
	look = { Material = Enum.Material.Foil, Reflectance = 0.12 },
	move = { float = 1 },
}

-- ─── Paint: thick wet strokes that follow the form ───────────────────────────────────

Of.paint = {
	tint = function(c)
		return vivid(valued(c, 0.1, 0.97), 1.35)
	end,
	before = function(k)
		-- Every stroke is a point with a way to go. Large ones first; small ones lie over them.
		k.strokes = {}
		for layer, size in { { 0.13, 0.040, 0.066 }, { 0.095, 0.026, 0.066 } } do
			local list = {}
			for _, skin in k.skins do
				for _, one in
					k.scatter(skin, if k.far then 260 else 900, size[3] * (if k.far then 1.5 else 1), nil)
				do
					local a, b = lay(one.out)
					local turn = 0.9 * noise(one.at.X * 2.2 + 7, one.at.Y * 2.2, one.at.Z * 2.2) * 2
						+ (k.random() - 0.5) * 0.5
						+ 0.35
					one.way = b * cos(turn) + a * sin(turn)
					one.side = one.out:Cross(one.way)
					local broad = if k.far then 1.5 else 1
					one.long, one.wide =
						size[1] * broad * (0.8 + 0.5 * k.random()), size[2] * broad * (0.8 + 0.5 * k.random())
					one.lift, one.seed = k.random(), k.random() * 50
					local c = skin.colours[one.i]
					local r = k.random()
					-- A painter never uses one yellow: next to it lies a warmer, a cooler and now and then a wrong one.
					local cool = one.out:Dot(LIGHT)
					local tone = 0.95 + 0.2 * cool + (k.random() - 0.5) * 0.2
					c = c * tone
					if cool < 0 then
						c = mix(c, v3(c.X * 0.8, c.Y * 0.62, max(c.Z, 0.4)), 0.3)
					elseif r < 0.18 then
						c = mix(c, hex(0xFFF3C9), 0.4)
					end
					if r > 0.96 then
						c = mix(c, k.palette[floor(k.random() * #k.palette) + 1], 0.35)
					end
					one.colour = c
					table.insert(list, one)
				end
			end
			k.strokes[layer] = { list = list, cell = 0.075 }
		end
		-- All strokes that may reach a place, by cells.
		local cell = 0.08
		local grid = {}
		for layer, set in k.strokes do
			for _, one in set.list do
				for t = -1, 1 do
					local q = one.at + one.way * (one.long * 0.55 * t)
					local key = floor(q.X / cell + 0.5) * 1048576
						+ floor(q.Y / cell + 0.5) * 1024
						+ floor(q.Z / cell + 0.5)
					local bin = grid[key]
					if not bin then
						bin = {}
						grid[key] = bin
					end
					if bin[#bin] ~= one then
						table.insert(bin, one)
					end
				end
				one.lift += layer - 1
			end
		end
		k.at = function(p: Vector3): { Any }
			local out = {}
			local x, y, z = floor(p.X / cell), floor(p.Y / cell), floor(p.Z / cell)
			for i = 0, 7 do
				local bin = grid[(x + i % 2) * 1048576 + (y + i // 2 % 2) * 1024 + z + i // 4]
				if bin then
					for _, one in bin do
						table.insert(out, one)
					end
				end
			end
			return out
		end
		local last, found = v3(9e9, 0, 0), nil
		k.stroke = function(p: Vector3, n: Vector3): (Any, number, number)
			local c = v3(floor(p.X / cell), floor(p.Y / cell), floor(p.Z / cell))
			if c ~= last then
				last, found = c, k.at(p)
			end
			local best, high, over, along = nil, -1, 0, 0
			for _, one in found do
				if one.lift > high then
					local d = p - one.at
					local u, w = d:Dot(one.way) / one.long, d:Dot(one.side) / one.wide
					if u > -1 and u < 1 and w > -1 and w < 1 and n:Dot(one.out) > 0.1 then
						-- Round where the brush was set down, dry line by line where it was lifted.
						local bristle = noise(w * 5 + one.seed, one.seed, 0)
						local stop = if u > 0 then 1 - 0.55 * w * w + 0.5 * bristle else sqrt(1 - w * w)
						if abs(u) < stop then
							best, high, over, along = one, one.lift, w, u
						end
					end
				end
			end
			return best, over, along
		end
	end,
	height = function(k)
		return function(p, n)
			local one, w = k.stroke(p, n)
			return if one then 0.004 + 0.006 * (one.lift % 1) - 0.004 * w * w else 0
		end
	end,
	shade = function(k)
		return function(p, n, c, hollow)
			local one, w, u = k.stroke(p, n)
			if not one then
				return c * (0.62 + 0.2 * n:Dot(LIGHT))
			end
			local hair = noise(w * 5 + one.seed, one.seed, u * 0.6)
			-- Paint that was pushed aside stands up along both edges: light on one, shade on the other.
			local rim = smooth(0.6, 0.92, abs(w)) * (if w * one.side:Dot(LIGHT) > 0 then 0.24 else -0.24)
			local out = one.colour * (1 + 0.30 * hair + rim - 0.14 * u)
			local wet = smooth(0.35, 0.5, hair) * smooth(0.55, 0.9, n:Dot(LIGHT))
			return mix(out, WHITE, 0.55 * wet)
		end
	end,
	add = function(k, skin, extra)
		if skin.part.rigid then
			return
		end
		-- Too much paint runs together below and hangs there in drops.
		for _, one in
			k.scatter(skin, if k.far then 7 else 16, 0.10, function(at, way, i)
				return way.Y < -0.25 and at.Y > 0.12 and skin.still[i] > 0.99
			end)
		do
			local c = skin.colours[one.i] * 0.95
			local bones, weights = k.hold(skin, one.i)
			local r, long = 0.011 + 0.008 * k.random(), 0.02 + 0.045 * k.random()
			extra:Ball(
				CFrame.new(one.at - v3(0, long * 0.7, 0)),
				v3(r * 0.55, long, r * 0.55),
				c,
				bones,
				weights
			)
			extra:Ball(CFrame.new(one.at - v3(0, long * 1.6, 0)), v3(r, r * 1.25, r), c, bones, weights)
		end
	end,
	look = { Material = Enum.Material.SmoothPlastic, Reflectance = 0.05 },
}

-- ─── Film: black and white, a lamp that flickers, scratches ──────────────────────────

local function grey(c: Vector3): Vector3
	local g = luma(c)
	return v3(g, g, g)
end

Of.film = {
	colours = { 5, 0.2 },
	tint = function(c)
		local g = luma(vivid(c, 1))
		g = smooth(0.08, 0.86, g) * 0.93 + 0.04
		return v3(g, g * 0.985, g * 0.95)
	end,
	drawing = function(c)
		local g = smooth(0.02, 0.92, luma(c))
		return v3(g, g * 0.985, g * 0.95)
	end,
	most = 512, -- of its picture: there are several of them
	frames = 3,
	shade = function(k)
		local palette, frame = k.palette, k.frame
		local lines = {}
		for i = 1, 5 do
			lines[i] = {
				(hash(i, frame, 3) - 0.5) * 1.3,
				0.0022 + 0.003 * hash(i, frame, 5),
				if hash(i, frame, 8) < 0.7 then 0.97 else 0.05,
			}
		end
		local lamp = 0.94 + 0.09 * hash(frame, 2, 9)
		return function(p, n, c, hollow)
			local out = Form.snap(palette, c)
			local tone = n:Dot(LIGHT) - max(0, hollow) * 0.4
			local g = out.X * (if tone < -0.05 then 0.52 else 1)
			-- Grain: clumps of silver, other ones in every picture.
			local q = 210
			g += (hash(floor(p.X * q), floor(p.Y * q) + frame * 17, floor(p.Z * q)) - 0.5) * 0.24
			g += 0.10 * noise(p.X * 40, p.Y * 40 + frame * 9, p.Z * 40)
			g *= lamp
			-- A scratch runs down the film, not down her: it is where it is, whatever is behind it.
			local x = p.X + 0.006 * noise(p.Y * 3, frame * 7.3, 0)
			for _, line in lines do
				if abs(x - line[1]) < line[2] then
					g = line[3]
				end
			end
			return v3(g, g * 0.985, g * 0.95)
		end
	end,
	add = function(k, skin, extra)
		hull(k, skin, extra, if k.far then 0.022 else 0.017, v3(0.03, 0.03, 0.03))
	end,
	look = { Material = Enum.Material.Plaster },
	move = { beat = 12, flicker = 1 },
}

-- ─── Fluff: long hair ────────────────────────────────────────────────────────────────

Of.fluff = {
	colours = { 12, 0.12 },
	tint = function(c)
		return vivid(valued(c, 0.16, 0.98), 1.06)
	end,
	height = function(k)
		return function()
			return 0.008
		end
	end,
	shade = function(k)
		local tile = k.tile("fluff", 0.8)
		return function(p, n, c, hollow, still)
			local light = 0.86 + 0.12 * n:Dot(LIGHT) + (tile(p, n) - 1) * 1.6 - 0.16 * still
			return c * light
		end
	end,
	add = function(k, skin, extra)
		local far = k.far
		local many = floor((if far then 420 else 2100) * k.shareOf(skin))
		local apart = if far then 0.052 else 0.021
		local long0, wide0 = if far then 0.15 else 0.125, if far then 0.060 else 0.030
		local palette = k.palette
		local random = k.random
		for _, one in
			k.scatter(skin, many, apart, function(at, way, i)
				return skin.still[i] > 0.55 and at.Y > 0.02
			end)
		do
			local n = one.out
			local a, down = lay(n)
			local p = one.at
			-- Whirls: hair has a will of its own, but its neighbours want the same.
			local turn = 2.2 * noise(p.X * 2.6, p.Y * 2.6, p.Z * 2.6) + (random() - 0.5) * 0.7
			local flow = down * cos(turn) + a * sin(turn)
			local still = skin.still[one.i]
			local size = (0.7 + 0.6 * random()) * (0.35 + 0.65 * still)
			local long, wide = long0 * size, wide0 * (0.7 + 0.3 * size)
			local side = n:Cross(flow).Unit
			local first = (flow * 0.62 + n * 0.78).Unit
			local second = (flow * 1.0 + n * 0.22 + side * (random() - 0.5) * 0.7).Unit
			local bones, weights = k.hold(skin, one.i)
			local c = Form.snap(palette, skin.colours[one.i])
			local shade = 0.92 + 0.16 * random()
			local root, middle, tip = extra:Fade(c * (0.70 * shade), mix(c * shade, WHITE, 0.34))
			local at = p - n * 0.006
			local knee = at + first * (long * 0.5)
			local out1, out2 = (n + flow * -0.15).Unit, (n * 0.8 + flow * 0.5).Unit
			-- A leaf with a back: it is bent across as well, so light rolls over it.
			local v1 = extra:Corner(at - side * (wide * 0.42), (out1 - side * 0.5).Unit, root, bones, weights)
			local v2of =
				extra:Corner(at + side * (wide * 0.42), (out1 + side * 0.5).Unit, root, bones, weights)
			local v3of =
				extra:Corner(knee - side * (wide * 0.5), (out1 - side * 0.6).Unit, middle, bones, weights)
			local v4 =
				extra:Corner(knee + side * (wide * 0.5), (out1 + side * 0.6).Unit, middle, bones, weights)
			local v5 = extra:Corner(knee + n * (wide * 0.22), out1, middle, bones, weights)
			local v6 = extra:Corner(knee + second * (long * 0.62), out2, tip, bones, weights)
			local faces =
				{ { v1, v2of, v5 }, { v1, v5, v3of }, { v2of, v4, v5 }, { v3of, v5, v6 }, { v5, v4, v6 } }
			local way = (extra.places[v2of] - extra.places[v1])
				:Cross(extra.places[v5] - extra.places[v1])
				:Dot(n)
			for _, f in faces do
				if way > 0 then
					extra:Face(f[1], f[2], f[3])
				else
					extra:Face(f[1], f[3], f[2])
				end
			end
		end
	end,
	look = { Material = Enum.Material.Plaster },
	move = { wind = 1 },
}

-- ─── Moon: pale dust, craters, a light of its own ────────────────────────────────────

Of.moon = {
	tint = function(c)
		local g = luma(c)
		local pale = mix(c, v3(g * 1.02, g * 0.99, g * 0.98), 0.78)
		return valued(pale, 0.55, 0.94)
	end,
	before = function(k)
		k.craters = {}
		for _, skin in k.skins do
			local area = k.areaOf(skin)
			for layer, row in { { 13, 0.19, 0.085, 0.045 }, { 34, 0.085, 0.032, 0.020 } } do
				if not (k.far and layer == 2) then
					for _, one in
						k.scatter(
							skin,
							floor(row[1] * area) + (if layer == 1 then 2 else 0),
							row[2],
							function(_, _, i)
								return skin.still[i] > 0.97
							end
						)
					do
						one.r = row[3] + row[4] * k.random()
						table.insert(k.craters, one)
					end
				end
			end
		end
		k.crater = Form.near(k.craters, 0.13)
	end,
	height = function(k)
		return function(p, n)
			local h = 0.008 * noise(p.X * 5, p.Y * 5, p.Z * 5) + 0.004 * noise(p.X * 14, p.Y * 14, p.Z * 14)
			local one, far = k.crater(p)
			if one and far < one.r * 1.5 and n:Dot(one.out) > 0 then
				local u = far / one.r
				h += one.r * (if u < 0.86 then -0.38 * (1 - (u / 0.86) ^ 2) else 0) + one.r * 0.20 * exp(
					-((u - 1) / 0.16) ^ 2
				)
			end
			return h
		end
	end,
	shade = function(k)
		local tile = k.tile("moon", 0.9)
		return function(p, n, c, hollow)
			local light = 0.86 + 0.16 * n:Dot(LIGHT) + (tile(p, n) - 1) * 1.1
			local out = c * light
			local one, far = k.crater(p)
			if one and far < one.r * 1.4 and n:Dot(one.out) > 0 then
				local u = far / one.r
				local d = (p - one.at) / one.r
				-- The bowl lies in shade on the side of the light, its rim catches it.
				local slope = d:Dot(LIGHT)
				if u < 0.9 then
					out = out
						* mix(
							WHITE,
							v3(0.66, 0.66, 0.76),
							clamp(smooth(0.95, 0.7, u) * 0.7 + 0.75 * slope * u, 0, 1)
						)
				end
				out += WHITE * (0.30 * exp(-((u - 1) / 0.12) ^ 2) * (0.7 - 0.5 * slope))
			end
			-- Dust lies on what looks up.
			return mix(out, v3(0.96, 0.96, 1), 0.28 * smooth(0.45, 0.95, n.Y))
		end
	end,
	look = { Material = Enum.Material.Plaster },
	move = { glow = 1 },
}

-- ─── Making one ──────────────────────────────────────────────────────────────────────

local FADE = 16 -- colours of hair on one picture
function Form.Extra:Fade(root: Vector3, tip: Vector3): (Vector2, Vector2, Vector2)
	self._fades = self._fades or {}
	local function key(c: Vector3): number
		return floor(clamp(c.X, 0, 1) * 7 + 0.5) * 64
			+ floor(clamp(c.Y, 0, 1) * 7 + 0.5) * 8
			+ floor(clamp(c.Z, 0, 1) * 7 + 0.5)
	end
	local id = key(root) * 512 + key(tip)
	local x = self._fades[id]
	if not x then
		self._many = (self._many or 0) + 1
		if self.width ~= 64 then
			self.width, self.pixels = 64, buffer.create(64 * 64 * 4)
		end
		if self._many > FADE then
			-- No room for one more: the nearest there is.
			local best, far = 0, math.huge
			for _, one in self._rows do
				local d = (one[1] - root).Magnitude + (one[2] - tip).Magnitude
				if d < far then
					best, far = one[3], d
				end
			end
			x = best
		else
			x = self._many - 1
			self._rows = self._rows or {}
			table.insert(self._rows, { root, tip, x })
			for y = 0, 63 do
				local c = mix(root, tip, smooth(0, 1, y / 63))
				local value = floor(clamp(c.X, 0, 1) * 255 + 0.5)
					+ floor(clamp(c.Y, 0, 1) * 255 + 0.5) * 256
					+ floor(clamp(c.Z, 0, 1) * 255 + 0.5) * 65536
					+ 0xFF000000
				for i = 0, 3 do
					buffer.writeu32(self.pixels, (y * 64 + x * 4 + i) * 4, value)
				end
			end
		end
		self._fades[id] = x
	end
	local u = (x * 4 + 2) / 64
	return v2(u, 0.03), v2(u, 0.5), v2(u, 0.97)
end

local function open(line: string, stage: string, far: boolean): { Any }
	local all = ReplicatedStorage.Content:FindFirstChild("pets")
	local folder = all and all:FindFirstChild(line)
	local function pieces(stem: string)
		local out = {}
		for _, piece in if folder then folder:GetChildren() else {} do
			if string.match(piece.Name, "^(.+)%-%d+$") == stem then
				table.insert(out, piece)
			end
		end
		return out
	end
	local found = if far then pieces(stage .. "_far") else {}
	if #found == 0 then
		found = pieces(stage)
	end
	if #found > 0 then
		return Unpack.open(found)
	end
	return Unpack.inflate((Shapes :: any).Packed(line, if far then stage .. "_far" else stage)) -- the game: from the server
end

local CHUNK = 900
local function hand(count: number, rest: () -> (), add: (number, number) -> { number }): { number }
	local ids = table.create(count)
	for from = 1, count, CHUNK do
		table.move(add(from, min(from + CHUNK - 1, count)), 1, CHUNK, from, ids)
		rest()
	end
	return ids
end

-- entries = { { part, faces } } that move together -> an editable mesh around its middle.
local function fill(
	mesh: any,
	entries: { any },
	rig: any,
	at: any,
	rest: () -> ()
): (Vector3, Vector3, { number }, number)
	local places, normals, uvs, faces, bones, weights = {}, {}, {}, {}, {}, {}
	local low, high = v3(math.huge, math.huge, math.huge), v3(-math.huge, -math.huge, -math.huge)
	local ids, used = {}, {}
	for _, entry in entries do
		local part, place, to = entry.part, at[entry.part], {}
		for _, f in entry.faces do
			local face = table.create(3)
			for c = 1, 3 do
				local v = f[c]
				local id = to[v]
				if not id then
					id = #places + 1
					to[v] = id
					local p = part.places[v]
					places[id], normals[id] = p, part.normals[v]
					uvs[id] = v2(place.x + part.uvs[v].X * place.share, place.y + part.uvs[v].Y * place.share)
					low, high = low:Min(p), high:Max(p)
					if part.bones and not entry.rigid then
						bones[id], weights[id] = part.bones[v], part.weights[v]
						for _, bone in part.bones[v] do
							if not ids[bone] then
								ids[bone] = true
								table.insert(used, bone)
							end
						end
					end
				end
				face[c] = id
			end
			table.insert(faces, face)
		end
		rest()
	end
	local mid = (low + high) / 2
	table.sort(used)
	for _, bone in used do
		local x = rig.bones[bone]
		ids[bone] = mesh:AddBone({
			Name = x.name,
			CFrame = CFrame.new(v3(x.at[1], x.at[2], x.at[3]) - mid),
			Virtual = false,
		})
	end
	local Attribute = Enum.MeshAttribute :: any
	local vertex = hand(#places, rest, function(a, b)
		local out = table.create(b - a + 1)
		for i = a, b do
			out[i - a + 1] = places[i] - mid
		end
		return mesh:BatchAdd(Attribute.Vertex, out)
	end)
	local normal = hand(#places, rest, function(a, b)
		return mesh:BatchAdd(Attribute.Normal, table.move(normals, a, b, 1, table.create(b - a + 1)))
	end)
	local uv = hand(#places, rest, function(a, b)
		return mesh:BatchAdd(Attribute.UV, table.move(uvs, a, b, 1, table.create(b - a + 1)))
	end)
	local function corners(of: { number }, a: number, b: number)
		local out = table.create(b - a + 1)
		for i = a, b do
			local f = faces[i]
			out[i - a + 1] = { of[f[1]], of[f[2]], of[f[3]] }
		end
		return out
	end
	hand(#faces, rest, function(a, b)
		local made = mesh:BatchAdd(Attribute.Face, corners(vertex, a, b))
		mesh:BatchSetFaceAttributes(made, corners(normal, a, b))
		mesh:BatchSetFaceAttributes(made, corners(uv, a, b))
		return made
	end)
	if #used > 0 then
		for i = 1, #places do
			local list = bones[i]
			local own = table.create(#list)
			for n, bone in list do
				own[n] = ids[bone]
			end
			mesh:SetVertexBones(vertex[i], own)
			mesh:SetVertexBoneWeights(vertex[i], weights[i])
			if i % 300 == 0 then
				rest()
			end
		end
	end
	return mid, high - low, used, #places
end

local OPTIONS =
	{ CollisionFidelity = Enum.CollisionFidelity.Box, RenderFidelity = Enum.RenderFidelity.Automatic }

local function bake(object: any): any
	local result, content = AssetService:CreateDataModelContentAsync((Content :: any).fromObject(object))
	if result ~= (Enum :: any).CreateContentResult.Success then
		error("the bake gave " .. tostring(result), 0)
	end
	return content
end

local MESH, SOME = 19900, 5000 -- triangles one mesh may have, and how many of one piece go in together

local function halve(part: any, rest: (() -> ())?)
	local width = part.width
	local half = width // 2
	local small = buffer.create(half * half * 4)
	local read = buffer.readu8
	for y = 0, half - 1 do
		for x = 0, half - 1 do
			local a = (y * 2 * width + x * 2) * 4
			local b, c, d = a + 4, a + width * 4, a + width * 4 + 4
			for q = 0, 2 do
				buffer.writeu8(
					small,
					(y * half + x) * 4 + q,
					(
						read(part.pixels, a + q)
						+ read(part.pixels, b + q)
						+ read(part.pixels, c + q)
						+ read(part.pixels, d + q)
					) // 4
				)
			end
			buffer.writeu8(small, (y * half + x) * 4 + 3, 255)
		end
		if rest and y % 16 == 15 then
			rest()
		end
	end
	part.pixels, part.width = small, half
end

-- All pictures in one, the largest first; the largest ones give up half of their dots until it fits.
local function arrange(parts: { any }, most: number, rest: () -> ()): (any, number)
	while true do
		local area, side = 0, 32
		for _, one in parts do
			area += one.width * one.width
			side = max(side, one.width)
		end
		while side * side < area do
			side *= 2
		end
		if side <= most then
			table.sort(parts, function(a, b)
				return if a.width == b.width then a.name < b.name else a.width > b.width
			end)
			-- Squares of half and half of half fill a square without a hole when they lie along a Z.
			local at, spot = {}, 0
			for _, one in parts do
				local unit = one.width
				local index = spot // (unit * unit)
				local x, y, bit = 0, 0, 1
				while index > 0 do
					x += index % 2 * bit
					y += index // 2 % 2 * bit
					index //= 4
					bit *= 2
				end
				at[one] = {
					px = x * unit,
					py = y * unit,
					x = x * unit / side,
					y = y * unit / side,
					share = unit / side,
				}
				spot += unit * unit
			end
			return at, side
		end
		local widest = 0
		for _, one in parts do
			widest = max(widest, one.width)
		end
		for _, one in parts do
			if one.width == widest then
				halve(one, rest)
			end
		end
	end
end

local function nothing() end

function Stuffs.make(line: string, stage: string, name: string, far: boolean, rest: (() -> ())?): any
	local pause: () -> () = rest or nothing
	local recipe = Of[name]
	assert(recipe, "there is no stuff called " .. tostring(name))
	local began = os.clock()
	local rig = Shapes.rig(line, stage)
	local names = table.create(#rig.bones)
	for i, bone in rig.bones do
		names[i] = bone.name
	end
	local parts = Unpack.parts(open(line, stage, far), pause, 1)
	local clears = rig.clear or {}
	do
		-- Painting is the dear part: what is seen small, or on a phone, starts from a smaller picture.
		for _, part in parts do
			while part.width > (if far then 256 else Stuffs.Side) do
				halve(part, pause)
			end
		end
	end
	local body = Form.read(parts, names, pause, recipe.shell ~= nil and name == "jelly")
	Form.seams(body, pause)

	local seed = 0
	for i = 1, #line do
		seed = (seed * 31 + string.byte(line, i)) % 99991
	end
	local k: Any =
		{ body = body, skins = body.skins, seams = body.seams, far = far, random = stream(seed), frame = 1 }
	local everything = {}
	for _, seam in body.seams do
		table.move(seam.points, 1, #seam.points, #everything + 1, everything)
	end
	k.seam = Form.near(everything, SEAM)
	function k.scatter(skin: Any, many: number, apart: number, allowed: any)
		return scatter(skin, many, apart, k.random, allowed)
	end
	function k.areaOf(skin: Any): number
		if not skin.area then
			scatter(skin, 0, 1, k.random)
		end
		return skin.area
	end
	-- Its share of the whole body: what has a budget (hair) is spread by it.
	function k.shareOf(skin: Any): number
		local all = 0
		for _, one in body.skins do
			all += if one.name == "burr" then 0 else k.areaOf(one)
		end
		return if skin.name == "burr" then 0 else k.areaOf(skin) / all
	end
	function k.hold(skin: Any, i: number): (any, any)
		if skin.joints then
			return skin.joints[i], skin.shares[i]
		end
		return nil, nil
	end
	function k.tile(tile: string, span: number)
		return wrap(tileOf(tile, pause), span)
	end
	function k.colourAt(p: Vector3): Vector3
		local best, near = WHITE, math.huge
		for _, skin in body.skins do
			for i = 1, skin.count do
				local d = (skin.home[i] - p).Magnitude
				if d < near then
					best, near = skin.colours[i], d
				end
			end
		end
		return best
	end
	-- What is inside of a clear body is seen through it: the light body is enough for that.
	local inner = { skins = {} }
	if recipe.core then
		local small = Unpack.parts(open(line, stage, true), pause, 1)
		for _, part in small do
			while part.width > 128 do
				halve(part, pause)
			end
		end
		inner = Form.read(small, names, pause, true)
	end
	k.main = body.skins[1]
	for _, skin in body.skins do
		if skin.joints and (not k.main.joints or skin.count > k.main.count) then
			k.main = skin
		end
	end

	-- The coat in the colours of the stuff.
	for _, all in { body.skins, inner.skins } do
		for _, skin in all do
			for i = 1, skin.count do
				skin.colours[i] = recipe.tint(skin.colours[i])
			end
			pause()
		end
	end
	k.palette = Form.palette(
		body,
		if recipe.colours then recipe.colours[1] else 8,
		if recipe.colours then recipe.colours[2] else 0.18
	)
	pause()
	if recipe.before then
		recipe.before(k)
		pause()
	end
	local height = recipe.height and recipe.height(k)
	function k.lift(point: Any): number
		return if height then height(point.at, point.out) * point.skin.still[point.corner] else 0
	end
	if height then
		for _, skin in body.skins do
			Form.push(skin, height, pause)
		end
	end
	k.knot = function(skin: Any, extra: Any)
		Stuffs.knot(k, skin, extra)
	end

	-- What becomes a mesh of its own: all that bends, each stiff part, the clear skin, what shines.
	local groups = { { name = "skin", entries = {}, look = recipe.look } }
	local stiff = {}
	for _, skin in body.skins do
		local extra = Form.Extra.new(skin.name .. "+")
		if recipe.add then
			recipe.add(k, skin, extra)
			pause()
		end
		local group = groups[1]
		if skin.part.rigid then
			group = { name = skin.name, rigid = true, entries = {}, look = recipe.look }
			table.insert(groups, group)
			stiff[skin.name] = group
			extra.bones, extra.weights = nil, nil
		end
		skin.entry = { part = skin.part, faces = skin.faces, rigid = skin.part.rigid }
		if recipe.shell and recipe.core and not skin.part.rigid then
			-- She is clear: what one sees inside is herself, thinner.

			groups.clear = groups.clear or { name = "shell", entries = {}, look = recipe.shell }
			table.insert(groups.clear.entries, skin.entry)
		else
			table.insert(group.entries, skin.entry)
			if recipe.shell and not recipe.core and not skin.part.rigid then
				groups.clear = groups.clear or { name = "shell", entries = {}, look = recipe.shell }
				table.insert(
					groups.clear.entries,
					{ part = Stuffs.outer(skin, recipe.shell.out), faces = skin.faces }
				)
			end
		end
		if #extra.faces > 0 then
			table.insert(group.entries, { part = extra, faces = extra.faces, rigid = skin.part.rigid })
		end
	end
	for _, skin in inner.skins do
		if skin.joints then
			table.insert(
				groups[1].entries,
				{ part = Stuffs.core(skin, rig, recipe.core), faces = skin.faces }
			)
		end
	end
	for _, one in body.draws do
		table.insert(groups[1].entries, { part = one.part, faces = one.faces })
	end
	for _, part in body.windows do
		if part.name == "inside" then
			table.insert(groups[1].entries, { part = part, faces = part.faces })
		end
	end
	if groups.clear then
		table.insert(groups, groups.clear)
	end
	for _, part in body.other do
		table.insert(groups, {
			name = part.name,
			entries = { { part = part, faces = part.faces } },
			look = { Material = Enum.Material.Neon },
			alone = true,
		})
	end

	-- The pictures. A core and a shell of light share the one of the skin they were made from.
	local pictures, seen, own = {}, {}, {}
	for _, group in groups do
		if not group.alone then
			for _, entry in group.entries do
				local source = entry.part.like or entry.part
				own[entry.part] = source
				if not seen[source] then
					seen[source] = true
					table.insert(pictures, source)
				end
			end
		end
	end
	local clean = {}
	local frames = if far then 1 else recipe.frames or 1
	if frames > 1 then
		for _, one in pictures do
			local copy = buffer.create(buffer.len(one.pixels))
			buffer.copy(copy, 0, one.pixels)
			clean[one] = { copy, one.width }
		end
	end
	local template: any =
		{ parts = {}, triangles = 0, corners = 0, live = {}, frames = {}, stuff = name, far = far }
	function template.Destroy()
		for _, one in template.parts do
			one.part:Destroy()
		end
	end
	local at, side
	for frame = 1, frames do
		k.frame = frame
		if frame > 1 then
			for one, was in clean do
				one.pixels, one.width, one.covered = buffer.create(buffer.len(was[1])), was[2], nil
				buffer.copy(one.pixels, 0, was[1])
			end
		end
		local shade = recipe.shade(k)
		for _, skin in body.skins do
			Form.paint(skin, shade, nil, pause)
		end
		for _, skin in inner.skins do
			Form.paint(skin, shade, nil, pause)
		end
		if recipe.drawing then
			for _, one in pictures do
				if one.uvs and not string.find(one.name, "+", 1, true) then
					Form.wash(one, recipe.drawing, pause)
				end
			end
		end
		at, side = arrange(pictures, if far then 512 else recipe.most or 1024, pause)
		local pixels = buffer.create(side * side * 4)
		for _, one in pictures do
			local place = at[one]
			for y = 0, one.width - 1 do
				buffer.copy(
					pixels,
					((place.py + y) * side + place.px) * 4,
					one.pixels,
					y * one.width * 4,
					one.width * 4
				)
			end
			pause()
		end
		template.frames[frame] = Shapes.paint(pixels, side)
		pause()
	end
	template.picture, template.side = template.frames[1], side
	for part, source in own do
		at[part] = at[source]
	end
	template.painted = os.clock() - began

	local fine, problem = pcall(function()
		for _, group in groups do
			-- What is too much for one mesh goes on in a second one.
			local lists, now, many = {}, {}, 0
			local cut = {}
			for _, entry in group.entries do
				for from = 1, #entry.faces, SOME do
					local some = table.move(entry.faces, from, min(from + SOME - 1, #entry.faces), 1, {})
					table.insert(cut, { part = entry.part, faces = some, rigid = entry.rigid })
				end
			end
			for _, entry in cut do
				if many + #entry.faces > MESH and many > 0 then
					table.insert(lists, now)
					now, many = {}, 0
				end
				table.insert(now, entry)
				many += #entry.faces
			end
			table.insert(lists, now)
			for index, entries in lists do
				if group.alone then
					at[entries[1].part] = { x = 0, y = 0, share = 1 }
				end
				local mesh = AssetService:CreateEditableMesh()
				if not mesh then
					error("no memory left for editable meshes", 0)
				end
				local ok, result = pcall(function()
					local mid, size, bones, corners = fill(mesh, entries, rig, at, pause)
					local part = AssetService:CreateMeshPartAsync(bake(mesh), OPTIONS)
					part.Name = group.name
					part.Anchored = true
					part.CanCollide, part.CanTouch, part.CanQuery = false, false, false
					part.Color = Color3.new(1, 1, 1)
					part.Size = size
					template.corners += corners
					return {
						name = if index > 1 then group.name .. index else group.name,
						part = part,
						mid = mid,
						size = size,
						rigid = group.rigid,
						bones = bones,
					}
				end)
				mesh:Destroy()
				if not ok then
					error(result, 0)
				end
				pause()
				for _, entry in entries do
					template.triangles += #entry.faces
				end
				result.look = table.clone(group.look)
				result.look.out = nil
				if group.alone then
					local tint = Stuffs.middle(entries[1].part.pixels)
					result.tint = if recipe.drawing then grey(v3(tint.R, tint.G, tint.B)) else nil
					result.tint = if result.tint
						then Color3.new(result.tint.X, result.tint.Y, result.tint.Z)
						else tint
				elseif not (group.look.Material == Enum.Material.ForceField) then
					result.part.TextureContent = template.picture
				end
				for key, value in result.look do
					result.part[key] = value
				end
				result.clear = result.look.Transparency
				table.insert(template.parts, result)
			end
		end
	end)
	if not fine then
		template.Destroy()
		error(problem, 0)
	end
	template.seconds = os.clock() - began
	template.bytes = template.triangles * 90 + frames * side * side * 4 * 1.33
	return template
end

function Stuffs.middle(pixels: buffer): Color3
	local r, g, b, n = 0, 0, 0, 0
	for i = 0, buffer.len(pixels) - 4, 4 * 37 do
		r += buffer.readu8(pixels, i)
		g += buffer.readu8(pixels, i + 1)
		b += buffer.readu8(pixels, i + 2)
		n += 255
	end
	return Color3.new(r / n, g / n, b / n)
end

-- The same net drawn together towards the bones: a body inside of the body. It uses the picture of its skin.
function Stuffs.core(skin: Any, rig: any, thick: number): any
	local part = skin.part
	local places = table.clone(part.places)
	local moved = table.create(skin.count)
	for i = 1, skin.count do
		local p = skin.places[i]
		local middle, all = ZERO, 0
		for q, bone in skin.joints[i] do
			local x = rig.bones[bone]
			local a = v3(x.at[1], x.at[2], x.at[3])
			local b = if x.tip then v3(x.tip[1], x.tip[2], x.tip[3]) else a
			local d = b - a
			local long = d:Dot(d)
			local t = if long > 1e-6 then clamp((p - a):Dot(d) / long, 0, 1) else 0
			local w = skin.shares[i][q]
			middle += (a + d * t) * w
			all += w
		end
		middle /= max(all, 1e-4)
		local d = p - middle
		local far = d.Magnitude
		-- Never thinner than a skin: what is thin anyway (an ear, a fin) keeps most of itself.
		local new = middle + d * thick
		local gap = (new - p).Magnitude
		moved[i] = if far > 0.4 then p - d.Unit * min(gap, 0.12) else new
	end
	for v, i in skin.weld do
		places[v] = moved[i]
	end
	return {
		name = part.name .. "core",
		like = part,
		places = places,
		normals = part.normals,
		uvs = part.uvs,
		bones = part.bones,
		weights = part.weights,
		width = part.width,
	}
end

function Stuffs.outer(skin: Any, out: number): any
	local part = skin.part
	local places = table.clone(part.places)
	for v, i in skin.weld do
		places[v] = skin.places[i] + skin.normals[i] * out
	end
	return {
		name = part.name .. "rim",
		like = part,
		places = places,
		normals = part.normals,
		uvs = part.uvs,
		bones = part.bones,
		weights = part.weights,
		width = part.width,
	}
end

-- Where a balloon was filled: the knot at her back, and a curl of ribbon.
function Stuffs.knot(k: Any, skin: Any, extra: Any)
	local best, most = nil, -math.huge
	for i = 1, skin.count do
		if skin.group[i] == "core" then
			local p, n = skin.places[i], skin.normals[i]
			local value = n.Z * 1.2 + p.Z * 1.5 - abs(p.X) * 4 - abs(p.Y - 0.22) * 1.2
			if value > most then
				best, most = i, value
			end
		end
	end
	if not best then
		return
	end
	local p, n = skin.places[best], skin.normals[best]
	local bones, weights = k.hold(skin, best)
	local own = skin.colours[best]
	local a, b = lay(n)
	local frame = CFrame.fromMatrix(p + n * 0.012, a, n)
	extra:Ball(frame, v3(0.024, 0.026, 0.024), own * 0.8, bones, weights)
	extra:Ball(frame * CFrame.new(0, 0.032, 0), v3(0.042, 0.010, 0.042), own, bones, weights)
	-- A flat ribbon in a screw, seen from both sides.
	local uv, dark = extra:Colour(hex(0xFF5FA2)), extra:Colour(hex(0xC93A7C))
	local before
	local start = p + n * 0.05
	for i = 0, 44 do
		local t = i / 44
		local turn = t * 6.28 * 3.2
		local r = 0.012 + 0.030 * t
		local at = start
			+ n * (0.05 * t)
			+ v3(0, -min(0.34, p.Y - 0.02) * t, 0)
			+ a * (cos(turn) * r)
			+ n * (sin(turn) * r)
		local wide = v3(0, 0.011, 0)
		local out = (a * cos(turn) + n * sin(turn)).Unit
		local now = {
			extra:Corner(at - wide, out, uv, bones, weights),
			extra:Corner(at + wide, out, uv, bones, weights),
			extra:Corner(at - wide, -out, dark, bones, weights),
			extra:Corner(at + wide, -out, dark, bones, weights),
		}
		if before then
			extra:Face(before[1], before[2], now[1])
			extra:Face(now[1], before[2], now[2])
			extra:Face(before[3], now[3], before[4])
			extra:Face(now[3], now[4], before[4])
		end
		before = now
	end
end

-- ─── Many, shared ────────────────────────────────────────────────────────────────────

local SLICE = 0.003
local KEEP = 8

function Stuffs.new()
	return setmetatable({ made = {}, queue = {}, idle = 0, dead = false }, Stuffs)
end

function Stuffs:_work()
	if self.working then
		return
	end
	self.working = true
	task.spawn(function()
		while #self.queue > 0 and not self.dead do
			local one = table.remove(self.queue, 1)
			if one.users > 0 then
				local since = os.clock()
				local line, stage = string.match(one.form, "^(.-)/(.+)$")
				local ok, made = pcall(Stuffs.make, line, stage, one.name, one.far, function()
					if os.clock() - since > SLICE then
						task.wait()
						since = os.clock()
					end
				end)
				if ok and not self.dead then
					one.template = made
					for fn in one.waiting do
						fn(made)
					end
				else
					one.failed = true
					self.failed = made
				end
				table.clear(one.waiting)
			else
				self.made[one.key] = nil
			end
		end
		self.working = false
	end)
end

function Stuffs:Get(form: string, name: string, fn: (any) -> (), far: boolean?): () -> ()
	local key = form .. "/" .. name .. (if far then "/far" else "")
	local one = self.made[key]
	if not one then
		one = { key = key, form = form, name = name, far = far == true, users = 0, waiting = {} }
		self.made[key] = one
		table.insert(self.queue, one)
	elseif one.users == 0 and one.template then
		self.idle -= 1
	end
	one.users += 1
	if one.template then
		fn(one.template)
	elseif not one.failed then
		one.waiting[fn] = true
		self:_work()
	end
	local back = false
	return function()
		if back then
			return
		end
		back = true
		one.waiting[fn] = nil
		one.users -= 1
		if one.users == 0 and one.template then
			self.idle += 1
			if self.idle > KEEP then
				for other, it in self.made do
					if it.users == 0 and it.template then
						it.template.Destroy()
						self.made[other] = nil
						self.idle -= 1
						break
					end
				end
			end
		end
	end
end

function Stuffs:Destroy()
	self.dead = true
	for _, one in self.made do
		if one.template then
			one.template.Destroy()
		end
	end
	table.clear(self.made)
	table.clear(self.queue)
end

-- ─── On a critter ────────────────────────────────────────────────────────────────────

local Dressed = {}
Dressed.__index = Dressed

-- Critter does this for its own bodies in `put`; the game would hand it the template of the stuff there.
function Stuffs.wear(critter: any, template: any): any
	local puppet = critter.puppet
	critter:_drop()
	critter.light = template.far
	critter.mesh = puppet:Wear(template)
	critter.fresh = true
	for i, one in puppet.parts do
		for key, value in template.parts[i].look do
			one.part[key] = value
		end
	end
	local recipe = Of[template.stuff]
	local self = setmetatable(
		{ critter = critter, puppet = puppet, template = template, move = recipe.move or {}, frame = 1 },
		Dressed
	)
	if self.move.beat then
		critter.every = 1 / self.move.beat
	end
	if self.move.glow and not template.far then
		local light = Instance.new("PointLight")
		light.Color, light.Brightness, light.Range, light.Shadows =
			Color3.fromRGB(196, 210, 255), 0.3, critter.height * 1.6, false
		light.Parent = critter:Anchor("back")
		self.light = light
	end
	return self
end

-- t = seconds. What moves by itself; everything else is Critter's.
function Dressed:Step(t: number)
	local move, critter = self.move, self.critter
	if move.flicker and #self.template.frames > 1 then
		local frame = floor(t * 12) % #self.template.frames + 1
		if frame ~= self.frame then
			self.frame = frame
			for _, one in self.puppet.parts do
				if one.name ~= "volt" then
					one.part.TextureContent = self.template.frames[frame]
				end
			end
		end
	end
	if move.wobble then
		-- The one spring every body has is kept ringing, stronger after a step or a landing.
		critter.squashV += sin(t * 7.3) * 0.014 * (1 + min(2, critter.speed or 0))
	end
end

-- How far she hangs in the air above where she stands, for whoever places her: a balloon never quite stands.
function Dressed:Offset(t: number): CFrame
	if self.move.float then
		local h = self.critter.height
		return CFrame.new(0, h * (0.06 + 0.035 * sin(t * 1.5)), 0)
			* CFrame.Angles(0.03 * sin(t * 1.1), 0, 0.045 * sin(t * 0.9))
	end
	return CFrame.identity
end

function Dressed:Destroy()
	if self.light then
		self.light:Destroy()
	end
end

return Stuffs
