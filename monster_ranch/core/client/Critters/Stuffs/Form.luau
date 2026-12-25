--!native
--!optimize 2
--[[
	Form: what a recipe needs to know about a finished body, and the tools to change it. Only numbers in, numbers
	out: no Roblox object is touched here, so a program outside the engine can run it too (bench.luau).

		Form.read(parts, bones, rest) -> body         parts as Unpack.parts gives them, bones = names in the order of the rig
		    body.skins   { skin }    everything a stuff is put on       body.draws  { part }  eyes, mouths, brows: never touched
		    body.patches { skin }    the skin around a mouth or on a lid: only painted
		    body.other   { part }    what shines by itself (volt)       body.seams  { seam }  after Form.seams
		    skin = { part, faces, weld, count, places, normals, colours, hollow, group, joints, shares, still }
		           lists by welded corner; weld[corner of the part] = its number; still = 0 beside the face .. 1
		Form.seams(body)                               the lines where the parts of the body meet, and the one down the middle:
		    seam = { points = { { at, out, along, s, skin, corner } }, long, closed }   evenly spaced
		Form.near(points, cell) -> find                find(place) -> the nearest point and how far it is
		Form.push(skin, height)                        moves every corner by height(place, normal, corner) along its normal
		Form.unwrap(part, faces)                       a place in the picture of its own for each triangle (bodies painted from swatches)
		Form.paint(skin, shade, tint?, rest)           runs over the picture: shade(place, normal, colour, hollow, still) -> colour; with
		                                               tint each dot has the hue it had in the picture she came with (windows, markings)
		Form.pieces(skin, fn) -> { value }             for each corner fn(how wide the piece is it belongs to)
		Form.ball / Form.Extra                         small pieces that go into one more mesh

	1 = the body's height, she looks along -Z, colours are Vector3 0..1 as they are written in a picture.
]]

local Form = {}

local v3, v2 = Vector3.new, Vector2.new
local floor, max, min, abs, sqrt, clamp = math.floor, math.max, math.min, math.abs, math.sqrt, math.clamp
local readu8, writeu32, readu32 = buffer.readu8, buffer.writeu32, buffer.readu32
local ZERO = Vector3.zero

type Any = any
export type Skin = Any
export type Body = Any

-- ─── Which triangle is what ──────────────────────────────────────────────────────────

local DRAWN =
	{ open = 1, half = 1, happy = 1, shut = 1, heart = 1, dizzy = 1, zap = 1, dot = 1, iris = 1, brow = 1 }

-- The drawings of the face hang on bones of their own. Nothing else about them is certain: some faces bring ears along.
function Form.isDrawing(name: string): boolean
	return DRAWN[string.gsub(name, "[LR]$", "")] ~= nil or string.find(name, "^m%u") ~= nil
end

local CORE = { root = 1, hips = 1, spine = 1, chest = 1, neck = 1, bib = 1, belly = 1 }
local HEAD = { head = 1, cheek = 1, crown = 1, dome = 1, stache = 1, snout = 1, jaw = 1, chin = 1, nose = 1 }

local function groupOf(name: string): string
	local stem = string.gsub(name, "%d+$", "")
	local plain = string.gsub(stem, "[LR]$", "")
	return if CORE[plain] then "core" elseif HEAD[plain] then "head" else stem
end

local function luma(c: Vector3): number
	return c.X * 0.3 + c.Y * 0.55 + c.Z * 0.15
end
Form.luma = luma

local LINE = 0.28 -- darker than that is ink, if what is around it is not dark, too
local STROKE = 0.016 -- half as wide a black band is a line somebody drew and no colour of hers; 1 = the height of the body

local function dot(part: Any, u: number, v: number): Vector3
	local w = part.width
	local x, y = clamp(floor(u * w), 0, w - 1), clamp(floor(v * w), 0, w - 1)
	local at = (y * w + x) * 4
	return v3(readu8(part.pixels, at), readu8(part.pixels, at + 1), readu8(part.pixels, at + 2)) / 255
end

-- The colour a triangle has, without a black line that only runs through it.
local PLACES = { { 1 / 3, 1 / 3, 2 }, { 2 / 3, 1 / 6, 1 }, { 1 / 6, 2 / 3, 1 }, { 1 / 6, 1 / 6, 1 } }
local function coatOf(part: Any, a: Vector2, b: Vector2, c: Vector2): Vector3
	local seen, high = table.create(4), 0
	for k, place in PLACES do
		local wa, wb = place[1], place[2]
		local uv = a * wa + b * wb + c * (1 - wa - wb)
		local one = dot(part, uv.X, uv.Y)
		seen[k] = one
		high = max(high, luma(one))
	end
	local sum, share = ZERO, 0
	for k, one in seen do
		local light = luma(one)
		if light >= LINE or light >= high * 0.5 then
			sum += one * PLACES[k][3]
			share += PLACES[k][3]
		end
	end
	return sum / share
end

-- Jelly and film bodies carry closed skins that look inwards: a rim for one stuff, a black hole for every other. Pieces that
-- hang together are measured around their own middle; what holds less than nothing goes.
local function outward(part: Any, faces: { any }): { any }
	local places = part.places
	local up, known, id = {}, {}, {}
	local function root(i: number): number
		while up[i] ~= i do
			up[i] = up[up[i]]
			i = up[i]
		end
		return i
	end
	for _, f in faces do
		for k = 1, 3 do
			local v = f[k]
			if not id[v] then
				local p = places[v]
				local key = floor(p.X * 3000 + 0.5) * 67108864
					+ floor(p.Y * 3000 + 0.5) * 8192
					+ floor(p.Z * 3000 + 0.5)
				if not known[key] then
					known[key] = v
					up[v] = v
				end
				id[v] = known[key]
			end
		end
		local a = root(id[f[1]])
		up[root(id[f[2]])] = a
		up[root(id[f[3]])] = a
	end
	local pieces = {}
	for _, f in faces do
		local at = root(id[f[1]])
		local one = pieces[at]
		if not one then
			one = { from = places[f[1]], holds = 0, area = 0, many = 0 }
			pieces[at] = one
		end
		local a, b, c = places[f[1]] - one.from, places[f[2]] - one.from, places[f[3]] - one.from
		one.holds += a:Dot(b:Cross(c)) / 6
		one.area += (b - a):Cross(c - a).Magnitude / 2
		one.many += 1
	end
	local out = {}
	for _, f in faces do
		local one = pieces[root(id[f[1]])]
		if one.many < 60 or one.holds > -0.012 * one.area ^ 1.5 then
			table.insert(out, f)
		end
	end
	return out
end

-- Ink is a net of its own, turned inside out, all of it at one dark place of the picture.
local function split(part: Any, names: { string }): ({ any }, { any }, boolean)
	local uvs, faces = part.uvs, part.faces
	local dark, flat = {}, 0
	local inks = 0
	for i, f in faces do
		local a, b, c = uvs[f[1]], uvs[f[2]], uvs[f[3]]
		if a == b and b == c then
			flat += 1
			if luma(dot(part, a.X, a.Y)) < 0.24 then
				dark[i] = true
				inks += 1
			end
		end
	end
	local drawn = {}
	if part.bones then
		for i, name in names do
			drawn[i] = Form.isDrawing(name)
		end
	end
	local swatches = flat > inks * 1.02 + 40 and flat > #faces * 0.8
	local skins, draws = {}, {}
	local places, normals = part.places, part.normals
	for i, f in faces do
		local first = part.bones and part.bones[f[1]]
		if first and drawn[first[1]] then
			table.insert(draws, f)
		else
			local ink = dark[i] and inks > 60
			if ink and swatches then
				-- A black nose is painted from a dark swatch as well; ink looks the other way than its triangle does.
				local a, b, c = places[f[1]], places[f[2]], places[f[3]]
				local way = (b - a):Cross(c - a):Dot(normals[f[1]] + normals[f[2]] + normals[f[3]])
				ink = way < 0
			end
			if not ink then
				table.insert(skins, f)
			end
		end
	end
	return outward(part, skins), draws, swatches
end

-- ─── A place of its own in the picture ───────────────────────────────────────────────

-- Bodies whose triangles all point at swatches get charts: patches that look roughly one way, laid side by side.
function Form.unwrap(part: Any, faces: { any }, weld: { number }, width: number)
	local places, uvs = part.places, part.uvs
	local edges = {}
	for i, f in faces do
		for k = 1, 3 do
			local a, b = weld[f[k]], weld[f[k % 3 + 1]]
			local key = min(a, b) * 65536 + max(a, b)
			local list = edges[key]
			if not list then
				edges[key] = { i }
			else
				table.insert(list, i)
			end
		end
	end
	local ways = table.create(#faces)
	for i, f in faces do
		local a, b, c = places[f[1]], places[f[2]], places[f[3]]
		local n = (b - a):Cross(c - a)
		ways[i] = if n.Magnitude > 1e-12 then n.Unit else Vector3.yAxis
	end
	local chart = table.create(#faces, 0)
	local charts = {}
	for start = 1, #faces do
		if chart[start] == 0 then
			local way = ways[start]
			local side = (if abs(way.Y) < 0.8 then Vector3.yAxis else Vector3.xAxis):Cross(way).Unit
			local up = way:Cross(side)
			local id = #charts + 1
			chart[start] = id
			local queue, at = { start }, 1
			local lowX, lowY, highX, highY = math.huge, math.huge, -math.huge, -math.huge
			while at <= #queue do
				local f = faces[queue[at]]
				at += 1
				for k = 1, 3 do
					local p = places[f[k]]
					local x, y = p:Dot(side), p:Dot(up)
					lowX, lowY, highX, highY = min(lowX, x), min(lowY, y), max(highX, x), max(highY, y)
					local a, b = weld[f[k]], weld[f[k % 3 + 1]]
					for _, other in edges[min(a, b) * 65536 + max(a, b)] do
						if chart[other] == 0 and ways[other]:Dot(way) > 0.55 then
							chart[other] = id
							table.insert(queue, other)
						end
					end
				end
			end
			charts[id] =
				{ list = queue, side = side, up = up, x = lowX, y = lowY, w = highX - lowX, h = highY - lowY }
		end
	end
	local order = table.clone(charts)
	table.sort(order, function(a, b)
		return a.h > b.h
	end)
	-- The largest scale at which all of them fit, in rows.
	local gap = 2.5
	local function lay(scale: number, write: boolean): boolean
		local x, y, row = gap, gap, 0
		for _, one in order do
			local w, h = one.w * scale + gap, one.h * scale + gap
			if x + w > width then
				x, y, row = gap, y + row, 0
			end
			if y + h > width or w > width then
				return false
			end
			if write then
				one.px, one.py = x, y
			end
			x += w
			row = max(row, h)
		end
		return true
	end
	local low, high = 1, width * 4
	for _ = 1, 14 do
		local mid = (low + high) / 2
		if lay(mid, false) then
			low = mid
		else
			high = mid
		end
	end
	lay(low, true)
	-- Corners on a border belong to two charts: they are doubled.
	local bones, weights, normals = part.bones, part.weights, part.normals
	local colour = part.swatch or {}
	part.swatch = colour
	for _, one in charts do
		local mine = {}
		for _, i in one.list do
			local f = faces[i]
			local new = table.create(3)
			for k = 1, 3 do
				local v = f[k]
				local to = mine[v]
				if not to then
					to = #places + 1
					mine[v] = to
					places[to], normals[to] = places[v], normals[v]
					weld[to] = weld[v]
					colour[to] = dot(part, uvs[v].X, uvs[v].Y)
					if bones then
						bones[to], weights[to] = bones[v], weights[v]
					end
					local p = places[v]
					uvs[to] = v2(
						(one.px + (p:Dot(one.side) - one.x) * low) / width,
						(one.py + (p:Dot(one.up) - one.y) * low) / width
					)
				end
				new[k] = to
			end
			faces[i] = new
		end
	end
	part.width = width
	part.pixels = buffer.create(width * width * 4)
	part.blank = true
end

-- ─── Reading ─────────────────────────────────────────────────────────────────────────

local function nothing() end

local function skinOf(part: Any, faces: { any }, swatches: boolean, names: { string }, rest: () -> ()): Skin
	local places, normals = part.places, part.normals
	local weld, known, count = {}, {}, 0
	local wp, wn, owner = {}, {}, {}
	for _, f in faces do
		for k = 1, 3 do
			local v = f[k]
			if not weld[v] then
				local p = places[v]
				local key = floor(p.X * 3000 + 0.5) * 67108864
					+ floor(p.Y * 3000 + 0.5) * 8192
					+ floor(p.Z * 3000 + 0.5)
				local id = known[key]
				if not id then
					count += 1
					id = count
					known[key] = id
					wp[id], wn[id], owner[id] = p, ZERO, v
				end
				weld[v] = id
				wn[id] += normals[v]
			end
		end
	end
	rest()
	for id = 1, count do
		wn[id] = if wn[id].Magnitude > 0.01 then wn[id].Unit else normals[owner[id]]
	end
	if swatches then
		Form.unwrap(part, faces, weld, 512)
		rest()
	end

	-- Colours: the picture under each corner's triangles, then softened along the net. That takes strokes, hatching and
	-- printed ink out and leaves the coat: which region of her has which colour.
	local sum, share = table.create(count, ZERO), table.create(count, 0)
	local beside, sides = table.create(count, ZERO), table.create(count, 0)
	local uvs, swatch = part.uvs, part.swatch
	local mean = 0
	for _, f in faces do
		local a, b, c = f[1], f[2], f[3]
		local colour
		if swatch then
			colour = swatch[a]
		else
			colour = coatOf(part, uvs[a], uvs[b], uvs[c])
		end
		local ia, ib, ic = weld[a], weld[b], weld[c]
		local pa, pb, pc = wp[ia], wp[ib], wp[ic]
		local area = sqrt((pb - pa):Cross(pc - pa).Magnitude) + 1e-5
		mean += area * area
		sum[ia] += colour * area
		sum[ib] += colour * area
		sum[ic] += colour * area
		share[ia] += area
		share[ib] += area
		share[ic] += area
		beside[ia] += pb + pc
		beside[ib] += pa + pc
		beside[ic] += pa + pb
		sides[ia] += 2
		sides[ib] += 2
		sides[ic] += 2
	end
	rest()
	local colours = table.create(count)
	local wide = table.create(count) -- how much of her surface hangs on this corner: a brush has many, a belly few
	for i = 1, count do
		colours[i] = sum[i] / share[i]
		wide[i] = share[i] * share[i]
	end
	local function soften(from: { any }, zero: any): { any }
		local to, n = table.create(count, zero), table.create(count, 0)
		for _, f in faces do
			local a, b, c = weld[f[1]], weld[f[2]], weld[f[3]]
			local all = from[a] + from[b] + from[c]
			to[a] += all
			to[b] += all
			to[c] += all
			n[a] += 3
			n[b] += 3
			n[c] += 3
		end
		for i = 1, count do
			to[i] /= n[i]
		end
		return to
	end
	-- A line drawn along the rim of an ear is none of her colours either, or cloth would have a broad brown hem there (Bloomhare).
	-- What is dark, but nowhere wider than a stroke, takes the colour from beside it.
	do
		local around = colours
		for _ = 1, 6 do
			around = soften(around, ZERO)
		end
		rest()
		local far, dark, any = table.create(count, 0), table.create(count, false), false
		for i = 1, count do
			local light = luma(colours[i])
			if light < LINE and light < luma(around[i]) * 0.72 then
				far[i], dark[i], any = 1, true, true
			end
		end
		if any then
			local function along(fn: (number, number, number) -> ())
				for _, f in faces do
					local a, b, c = weld[f[1]], weld[f[2]], weld[f[3]]
					if dark[a] or dark[b] or dark[c] then
						local ab, bc, ca =
							(wp[a] - wp[b]).Magnitude, (wp[b] - wp[c]).Magnitude, (wp[c] - wp[a]).Magnitude
						fn(a, b, ab)
						fn(b, a, ab)
						fn(b, c, bc)
						fn(c, b, bc)
						fn(c, a, ca)
						fn(a, c, ca)
					end
				end
			end
			for _ = 1, 6 do
				along(function(a, b, long)
					far[a] = min(far[a], far[b] + long)
				end)
			end
			local wide = table.create(count, 1) -- how far the middle of a wide dark field is away
			for i = 1, count do
				wide[i] = if far[i] > STROKE then 0 else 1
			end
			for _ = 1, 6 do
				along(function(a, b, long)
					if dark[a] and dark[b] then
						wide[a] = min(wide[a], wide[b] + long)
					end
				end)
			end
			rest()
			for i = 1, count do
				dark[i] = dark[i] and wide[i] > STROKE * 1.6
			end
			for _ = 1, 8 do
				local to, n, left = {}, {}, false
				along(function(a, b)
					if dark[a] then
						left = true
						if not dark[b] then
							to[a] = (to[a] or ZERO) + colours[b]
							n[a] = (n[a] or 0) + 1
						end
					end
				end)
				for i, all in to do
					colours[i], dark[i] = all / n[i], false
				end
				if not left then
					break
				end
			end
		end
	end
	rest()
	local soft = soften(soften(colours, ZERO), ZERO)
	rest()
	-- Folds and rays painted into the picture are no coat. Where the colour jumps to and fro over a whole patch, and not only
	-- along one border, the coat is what is left after much more softening.
	local restless: { number } = table.create(count)
	for i = 1, count do
		restless[i] = (colours[i] - soft[i]).Magnitude
	end
	local calm = soft
	for k = 1, 10 do
		calm = soften(calm, ZERO)
		if k <= 4 then
			restless = soften(restless, 0)
		end
		rest()
	end
	for i = 1, count do
		soft[i] = soft[i]:Lerp(calm[i], clamp((restless[i] - 0.035) / 0.03, 0, 1))
	end
	rest()
	local hollow = table.create(count, 0)
	for i = 1, count do
		-- How deep a corner lies below its neighbours, softly between -1 and 1: folds are above 0, edges below.
		local d = (beside[i] / sides[i] - wp[i]):Dot(wn[i])
		hollow[i] = clamp(d * 60, -1, 1)
	end
	local joints, shares, group, much = nil, nil, table.create(count, "core"), table.create(count, 1)
	if part.bones then
		joints, shares = table.create(count), table.create(count)
		local of = table.create(#names)
		for i, name in names do
			of[i] = groupOf(name)
		end
		for i = 1, count do
			local list, own = part.bones[owner[i]], part.weights[owner[i]]
			joints[i], shares[i] = list, own
			local by, best = {}, "core"
			for k, bone in list do
				local g = of[bone]
				by[g] = (by[g] or 0) + own[k]
				if g == best or by[g] > (by[best] or 0) then
					best = g
				end
			end
			group[i], much[i] = best, by[best] or 0
		end
	end
	rest()
	return {
		part = part,
		name = part.name,
		faces = faces,
		weld = weld,
		count = count,
		places = wp,
		normals = wn,
		home = table.clone(wp),
		colours = soft,
		hollow = hollow,
		group = group,
		much = much,
		joints = joints,
		shares = shares,
		still = table.create(count, 1),
		wide = wide,
	}
end

local OTHER = { volt = true }
local WINDOW = { gel = true, glint = true, inside = true }
local HUE = 0.14 -- so far apart two colours of the same height are when they are no longer light and shadow of one
local OTHERS = 0.55
local THIN = 256 -- a stroke ends within the width of the picture / THIN to each side
local LOOSE = 0.075 -- so far from an eye or a mouth nothing is lifted, or the skin would come through the drawing

function Form.read(parts: { any }, names: { string }, rest: (() -> ())?, window: boolean?): Body
	local pause: () -> () = rest or nothing
	local body = { skins = {}, draws = {}, patches = {}, other = {}, windows = {}, seams = {} }
	local spots = {}
	for _, part in parts do
		if OTHER[part.name] then
			table.insert(body.other, part)
		elseif WINDOW[part.name] and (window or part.name ~= "gel") then
			table.insert(body.windows, part)
		else
			local skins, draws, swatches = split(part, names)
			if #draws > 0 then
				local draw: any = { part = part, faces = draws, swatches = swatches }
				table.insert(body.draws, draw)
				if part.name == "body" and not swatches then
					-- A mouth that opens and a lid that falls bring the skin around them along: that is skin like any other, painted
					-- like it, but nothing is put on it and it is not moved.
					local mine, rim, lines = {}, {}, {}
					for _, f in draws do
						-- (A brow is modelled, too, and has a colour of its own.)
						local bone = names[part.bones[f[1]][1]]
						if part.uvs[f[1]] ~= part.uvs[f[2]] and string.sub(bone, 1, 4) ~= "brow" then
							table.insert(mine, f)
						elseif part.uvs[f[1]] == part.uvs[f[2]] then
							table.insert(rim, f) -- its outline, inside out
						else
							table.insert(lines, f)
						end
					end
					if #mine > 0 then
						draw.faces, draw.rim, draw.skin = lines, rim, mine
						local patch = skinOf(part, mine, false, names, pause)
						patch.still = table.create(patch.count, 0)
						table.insert(body.patches, patch)
					end
				end
				local seen = {}
				for _, f in draws do
					local v = f[1]
					if not seen[v] then
						seen[v] = true
						table.insert(spots, { at = part.places[v] })
					end
				end
				if swatches then
					-- Two pictures from here on: the swatches of the drawings, and the new one of the skin around them.
					local copy = table.clone(part)
					copy.places, copy.normals, copy.uvs =
						table.clone(part.places), table.clone(part.normals), table.clone(part.uvs)
					copy.bones, copy.weights = table.clone(part.bones), table.clone(part.weights)
					part = copy
				end
			end
			if #skins > 0 then
				table.insert(body.skins, skinOf(part, skins, swatches, names, pause))
			end
		end
		pause()
	end
	if #spots > 0 then
		local find = Form.near(spots, LOOSE)
		for _, skin in body.skins do
			for i = 1, skin.count do
				local _, far = find(skin.places[i])
				if far < LOOSE then
					local u = far / LOOSE
					skin.still[i] = u * u * u
				end
			end
			pause()
		end
	end
	body.spots = spots
	return body
end

-- ─── Points in space ─────────────────────────────────────────────────────────────────

function Form.near(points: { any }, cell: number): (Vector3) -> (any, number)
	local grid = {}
	for _, one in points do
		local p = one.at
		local key = floor(p.X / cell) * 1048576 + floor(p.Y / cell) * 1024 + floor(p.Z / cell)
		local list = grid[key]
		if list then
			table.insert(list, one)
		else
			grid[key] = { one }
		end
	end
	-- What can be near lies in the cell itself or in the 26 around it: put together once, when somebody first asks there.
	local around = {}
	return function(p: Vector3): (any, number)
		local cx, cy, cz = floor(p.X / cell), floor(p.Y / cell), floor(p.Z / cell)
		local key = cx * 1048576 + cy * 1024 + cz
		local all = around[key]
		if all == nil then
			all = {}
			for x = cx - 1, cx + 1 do
				for y = cy - 1, cy + 1 do
					for z = cz - 1, cz + 1 do
						local list = grid[x * 1048576 + y * 1024 + z]
						if list then
							table.move(list, 1, #list, #all + 1, all)
						end
					end
				end
			end
			around[key] = if #all > 0 then all else false
		end
		if not all then
			return nil, cell
		end
		local best, far = nil, cell * cell
		for _, one in all do
			local d = one.at - p
			local f = d:Dot(d)
			if f < far then
				best, far = one, f
			end
		end
		return best, sqrt(far)
	end
end

-- ─── Seams ───────────────────────────────────────────────────────────────────────────

-- Lines on the net where `value` (by welded corner) is nothing. Crossing points are named by their edge, so pieces join.
local function lines(skin: Skin, value: { number }, allowed: ((number, number, number) -> boolean)?): { any }
	local places, normals, weld = skin.places, skin.normals, skin.weld
	local nodes, ties = {}, {}
	local function node(a: number, b: number): number
		if a > b then
			a, b = b, a
		end
		local key = a * 65536 + b
		if not nodes[key] then
			local va, vb = value[a], value[b]
			local t = va / (va - vb)
			nodes[key] = {
				at = places[a]:Lerp(places[b], t),
				out = normals[a]:Lerp(normals[b], t).Unit,
				corner = if t < 0.5 then a else b,
				skin = skin,
			}
			ties[key] = {}
		end
		return key
	end
	for _, f in skin.faces do
		local a, b, c = weld[f[1]], weld[f[2]], weld[f[3]]
		local x, y, z = value[a] >= 0, value[b] >= 0, value[c] >= 0
		if (x ~= y or y ~= z) and a ~= b and b ~= c and c ~= a and (not allowed or allowed(a, b, c)) then
			local p, q
			if x == y then
				p, q = node(b, c), node(c, a)
			elseif y == z then
				p, q = node(a, b), node(c, a)
			else
				p, q = node(a, b), node(b, c)
			end
			table.insert(ties[p], q)
			table.insert(ties[q], p)
		end
	end
	local out, used = {}, {}
	local function walk(start: number)
		local list, at, from = {}, start, -1
		while at and not used[at] do
			used[at] = true
			table.insert(list, nodes[at])
			local next = nil
			for _, other in ties[at] do
				if other ~= from and not used[other] then
					next = other
					break
				end
			end
			from, at = at, next
		end
		if #list > 2 then
			table.insert(out, { list = list, closed = (list[1].at - list[#list].at).Magnitude < 0.05 })
		end
	end
	for key, list in ties do
		if #list == 1 and not used[key] then
			walk(key)
		end
	end
	for key in ties do
		if not used[key] then
			walk(key)
		end
	end
	return out
end

local STEP = 0.012
local SHORT = 0.16 -- a line shorter than this is a wrinkle, not a seam

local function even(line: any): any
	local list = line.list
	if line.closed then
		table.insert(list, list[1])
	end
	-- Corners of the net make a line zigzag: three times the middle of the neighbours.
	local places = table.create(#list)
	for i, one in list do
		places[i] = one.at
	end
	for _ = 1, 3 do
		local next = table.clone(places)
		for i = 2, #places - 1 do
			next[i] = (places[i - 1] + places[i] * 2 + places[i + 1]) / 4
		end
		places = next
	end
	local points, s, left = {}, 0, 0
	for i = 1, #list - 1 do
		local a, b = places[i], places[i + 1]
		local way = b - a
		local long = way.Magnitude
		if long > 1e-6 then
			local t = left
			while t < long do
				local u = t / long
				local one = if u < 0.5 then list[i] else list[i + 1]
				table.insert(points, {
					at = a + way * u,
					out = list[i].out:Lerp(list[i + 1].out, u).Unit,
					along = way / long,
					s = s + t,
					skin = one.skin,
					corner = one.corner,
				})
				t += STEP
			end
			left = t - long
			s += long
		end
	end
	return { points = points, long = s, closed = line.closed }
end

function Form.seams(body: Body, rest: (() -> ())?)
	local pause: () -> () = rest or nothing
	local seams = {}
	local face = Form.near(body.spots, 0.07)
	local function add(line: any)
		local seam = even(line)
		if seam.long < SHORT then
			return
		end
		-- Not through a face: what lies there is cut out, the rest stays.
		local piece = {}
		local function done()
			if #piece * STEP > SHORT * 0.6 then
				table.insert(seams, { points = piece, long = #piece * STEP, closed = false })
			end
			piece = {}
		end
		for _, point in seam.points do
			local _, far = face(point.at)
			if far < 0.045 then
				done()
			else
				table.insert(piece, point)
			end
		end
		done()
	end
	for _, skin in body.skins do
		if skin.joints and skin.name ~= "hair" and skin.name ~= "fur" then
			local group, much = skin.group, skin.much
			local groups = {}
			for i = 1, skin.count do
				groups[group[i]] = (groups[group[i]] or 0) + 1
			end
			for name, many in groups do
				if name ~= "core" and many > 24 then
					local value = table.create(skin.count)
					for i = 1, skin.count do
						value[i] = if group[i] == name then much[i] - 0.4999 else -max(0.05, much[i] - 0.4999)
					end
					for _, line in lines(skin, value) do
						add(line)
					end
					pause()
				end
			end
			local value = table.create(skin.count)
			for i = 1, skin.count do
				local x = skin.places[i].X
				value[i] = if abs(x) < 1e-5 then 1e-5 else x
			end
			local mid = lines(skin, value, function(a, b, c)
				local ga, gb, gc = group[a], group[b], group[c]
				return (ga == "core" or ga == "head" or ga == "tail")
					and (gb == "core" or gb == "head" or gb == "tail")
					and (gc == "core" or gc == "head" or gc == "tail")
			end)
			for _, line in mid do
				add(line)
			end
			pause()
		end
	end
	body.seams = seams
	return seams
end

-- ─── Changing the shape ──────────────────────────────────────────────────────────────

local TINY = 0.006

-- height(place, normal, corner) says how far out; the light on it comes from how it changes sideways.
function Form.push(skin: Skin, height: (Vector3, Vector3, number) -> number, rest: (() -> ())?)
	local places, normals, still = skin.places, skin.normals, skin.still
	local count = skin.count
	local moved, turned = table.create(count), table.create(count)
	for i = 1, count do
		local p, n, s = places[i], normals[i], still[i]
		local h = height(p, n, i)
		moved[i] = p + n * (h * s)
		local a = (if abs(n.Y) < 0.8 then Vector3.yAxis else Vector3.xAxis):Cross(n).Unit
		local b = n:Cross(a)
		local da = (height(p + a * TINY, n, i) - h) / TINY
		local db = (height(p + b * TINY, n, i) - h) / TINY
		turned[i] = (n - (a * da + b * db) * s).Unit
		if rest and i % 256 == 0 then
			rest()
		end
	end
	Form.lay(skin, moved, turned)
end

-- Writes new places and directions back to the part; `turned` turns every corner's own normal the same way.
function Form.lay(skin: Skin, moved: { Vector3 }, turned: { Vector3 }?)
	local part, weld, old = skin.part, skin.weld, skin.normals
	local places, normals = part.places, part.normals
	for v, id in weld do
		places[v] = moved[id]
		if turned then
			normals[v] = (normals[v] + (turned[id] - old[id])).Unit
		end
	end
	skin.places = moved
	if turned then
		skin.normals = turned
	end
end

-- ─── Painting ────────────────────────────────────────────────────────────────────────

-- shade(place, normal, colour, hollow, still, slope) -> colour. slope = how fast the colour changes there, per height of the body. `home` places are used, so prints do not swim when a body is changed.
-- wash(colour) -> colour for what no triangle covers: it is seen from afar, where pixels run together.
function Form.paint(
	skin: Skin,
	shade: (Vector3, Vector3, Vector3, number, number, number) -> Vector3,
	tint: ((Vector3) -> Vector3)?,
	rest: (() -> ())?
)
	local part, weld = skin.part, skin.weld
	local width, pixels, uvs, normals = part.width, part.pixels, part.uvs, part.normals
	local home, colours, hollow, still = skin.home, skin.colours, skin.hollow, skin.still
	local covered = part.covered or buffer.create(width * width)
	part.covered = covered
	local pause: () -> () = rest or nothing
	local writeu8 = buffer.writeu8
	-- The corners know which region has which colour, but not where exactly it ends, and nothing of a window in a castle. Where the
	-- picture she came with has another hue than the corners say, the picture is right. A darker tone of the same hue is a shadow
	-- somebody painted in, something dark is an outline, something thin a stroke: these stay out as before.
	local first, own, thin = nil, {}, max(1, floor(width / THIN))
	if tint and not part.swatch then
		if not part.first then
			part.first = buffer.create(buffer.len(pixels))
			buffer.copy(part.first, 0, pixels)
		end
		first = part.first
	end
	local function read(value: number): any
		local c = v3(value % 256, value // 256 % 256, value // 65536 % 256) / 255
		local high = max(c.X, c.Y, c.Z)
		local one = if luma(c) < 0.3 then false else { hue = c / high, coat = (tint :: any)(c) }
		own[value] = one
		return one
	end
	local function exact(x: number, y: number, colour: Vector3): Vector3
		local value = readu32(first, (y * width + x) * 4)
		local one = own[value]
		if one == nil then
			one = read(value)
		end
		if not one then
			return colour
		end
		local coat = one.coat
		local high, mine = max(colour.X, colour.Y, colour.Z, 0.01), max(coat.X, coat.Y, coat.Z, 0.01)
		local apart = (coat / mine - colour / high).Magnitude
		if apart < HUE then
			return colour
		elseif apart > OTHERS then -- an ornament of quite another colour, however thin
			return coat
		end
		local same = 0
		for k = 1, 4 do
			local nx, ny =
				x + (if k == 1 then thin elseif k == 2 then -thin else 0),
				y + (if k == 3 then thin elseif k == 4 then -thin else 0)
			if nx >= 0 and ny >= 0 and nx < width and ny < width then
				local near = readu32(first, (ny * width + nx) * 4)
				local other = own[near]
				if other == nil then
					other = read(near)
				end
				if other and (other.hue - one.hue).Magnitude < 0.2 then
					same += 1
				end
			end
		end
		return if same >= 3 then colour:Lerp(coat, min(1, (apart - HUE) / HUE)) else colour
	end
	local due = 0 -- dots since the last rest: one large triangle costs as much as a hundred small ones
	for _, f in skin.faces do
		local a, b, c = f[1], f[2], f[3]
		local ua, ub, uc = uvs[a] * width, uvs[b] * width, uvs[c] * width
		local ax, ay, bx, by, cx, cy = ua.X - 0.5, ua.Y - 0.5, ub.X - 0.5, ub.Y - 0.5, uc.X - 0.5, uc.Y - 0.5
		local area = (bx - ax) * (cy - ay) - (cx - ax) * (by - ay)
		if abs(area) > 1e-4 then
			local ia, ib, ic = weld[a], weld[b], weld[c]
			local pa, pb, pc = home[ia], home[ib], home[ic]
			local na, nb, nc = normals[a], normals[b], normals[c]
			-- In some pictures a hidden collar lies on the same spot as the face: what looks to the front (2) is never painted
			-- over by what does not (3).
			local mark = if na.Z + nb.Z + nc.Z < -0.9 then 2 else 3
			local ca, cb, cc = colours[ia], colours[ib], colours[ic]
			local ha, hb, hc = hollow[ia], hollow[ib], hollow[ic]
			local sa, sb, sc = still[ia], still[ib], still[ic]
			local slope = max(
				(ca - cb).Magnitude / max(1e-4, (pa - pb).Magnitude),
				(cb - cc).Magnitude / max(1e-4, (pb - pc).Magnitude),
				(cc - ca).Magnitude / max(1e-4, (pc - pa).Magnitude)
			)
			-- How much one pixel is worth in each share, for a rim of a pixel and a half around the triangle.
			local ma = sqrt((cx - bx) ^ 2 + (cy - by) ^ 2) / abs(area) * 1.5
			local mb = sqrt((ax - cx) ^ 2 + (ay - cy) ^ 2) / abs(area) * 1.5
			local mc = sqrt((bx - ax) ^ 2 + (by - ay) ^ 2) / abs(area) * 1.5
			local lowX, highX =
				max(0, floor(min(ax, bx, cx) - 1)), min(width - 1, math.ceil(max(ax, bx, cx) + 1))
			for y = max(0, floor(min(ay, by, cy) - 1)), min(width - 1, math.ceil(max(ay, by, cy) + 1)) do
				local row = y * width
				for x = lowX, highX do
					local wb = ((x - ax) * (cy - ay) - (cx - ax) * (y - ay)) / area
					local wc = ((bx - ax) * (y - ay) - (x - ax) * (by - ay)) / area
					local wa = 1 - wb - wc
					if wa >= -ma and wb >= -mb and wc >= -mc then
						local inside = wa >= 0 and wb >= 0 and wc >= 0
						local was = readu8(covered, row + x)
						if was == 0 or inside and (was ~= 2 or mark == 2) then
							writeu8(covered, row + x, if inside then mark else 1)
							if not inside then -- its rim looks like its edge: beyond a sliver the shares would run far off the body
								wa, wb, wc = max(0, wa), max(0, wb), max(0, wc)
								local all = wa + wb + wc
								wa, wb, wc = wa / all, wb / all, wc / all
							end
							local coat = ca * wa + cb * wb + cc * wc
							local colour = shade(
								pa * wa + pb * wb + pc * wc,
								(na * wa + nb * wb + nc * wc).Unit,
								if first then exact(x, y, coat) else coat,
								ha * wa + hb * wb + hc * wc,
								sa * wa + sb * wb + sc * wc,
								slope
							)
							writeu32(
								pixels,
								(row + x) * 4,
								floor(clamp(colour.X, 0, 1) * 255 + 0.5)
									+ floor(clamp(colour.Y, 0, 1) * 255 + 0.5) * 256
									+ floor(clamp(colour.Z, 0, 1) * 255 + 0.5) * 65536
									+ 0xFF000000
							)
						end
					end
				end
			end
		end
		due += 8 + abs(area) / 2
		if due > 500 then
			due = 0
			pause()
		end
	end
end

-- What hangs together is one piece: for each corner fn(how wide its piece is: the root of half its surface).
function Form.pieces(skin: Skin, fn: (number) -> any): { any }
	local up = table.create(skin.count)
	for i = 1, skin.count do
		up[i] = i
	end
	local function top(i: number): number
		while up[i] ~= i do
			up[i] = up[up[i]]
			i = up[i]
		end
		return i
	end
	local weld, places = skin.weld, skin.places
	for _, f in skin.faces do
		local a = top(weld[f[1]])
		up[top(weld[f[2]])] = a
		up[top(weld[f[3]])] = a
	end
	local area, value = {}, {}
	for _, f in skin.faces do
		local a, b, c = weld[f[1]], weld[f[2]], weld[f[3]]
		local piece = top(a)
		area[piece] = (area[piece] or 0) + (places[b] - places[a]):Cross(places[c] - places[a]).Magnitude / 2
	end
	local out = table.create(skin.count)
	for i = 1, skin.count do
		local piece = top(i)
		local one = value[piece]
		if not one then
			one = fn(sqrt((area[piece] or 0) / 2))
			value[piece] = one
		end
		out[i] = one
	end
	return out
end

-- How round she is at each corner: the radius there, at most `most`; a bristle has a small one, a belly a large one. An average of
-- the corners around, so that the sharp rim of a leaf still belongs to the leaf.
function Form.round(skin: Skin, most: number): { number }
	local weld, places, normals = skin.weld, skin.places, skin.normals
	local value, share = table.create(skin.count, 0), table.create(skin.count, 0)
	local function radius(a: number, b: number): number
		return (places[a] - places[b]).Magnitude / max(1e-3, (normals[a] - normals[b]).Magnitude)
	end
	for _, f in skin.faces do
		local a, b, c = weld[f[1]], weld[f[2]], weld[f[3]]
		local area = (places[b] - places[a]):Cross(places[c] - places[a]).Magnitude + 1e-9
		local r = min(most, radius(a, b), radius(b, c), radius(c, a)) * area
		value[a] += r
		value[b] += r
		value[c] += r
		share[a] += area
		share[b] += area
		share[c] += area
	end
	for _ = 1, 3 do
		local sum, all = table.clone(value), table.clone(share)
		for _, f in skin.faces do
			local a, b, c = weld[f[1]], weld[f[2]], weld[f[3]]
			local v, s = value[a] + value[b] + value[c], share[a] + share[b] + share[c]
			sum[a] += v
			sum[b] += v
			sum[c] += v
			all[a] += s
			all[b] += s
			all[c] += s
		end
		for i = 1, skin.count do -- small numbers again, the share between them is what counts
			local s = max(1e-12, all[i])
			value[i], share[i] = sum[i] / s * share[i], share[i]
		end
	end
	for i = 1, skin.count do
		value[i] = if share[i] > 0 then value[i] / share[i] else most
	end
	return value
end

-- The outline of a cartoon body is modelled: black ribbons around ears and folds. Nothing sewn, kneaded or poured has these; there
-- they become a hem, a darker tone of the colour beside them. Real black (paws, a black cat) is wider and rounder than a ribbon.
function Form.hems(skins: { Skin })
	local lines, points = {}, {}
	for _, skin in skins do
		local round = Form.round(skin, 0.08)
		local pieces = {}
		local of = Form.pieces(skin, function(size): any
			local one = { size = size, count = 0, light = 0, round = 0 }
			table.insert(pieces, one)
			return one
		end) :: any
		for i = 1, skin.count do
			local one = of[i]
			one.count += 1
			one.light += luma(skin.colours[i])
			one.round += round[i]
			one.head = one.head or skin.group[i] == "head" -- a nose stays a nose
		end
		for _, one in pieces do
			local count = one.count
			one.line = not one.head
				and one.light / count < 0.12
				and (one.round / count < 0.011 or one.size < 0.022)
		end
		for i = 1, skin.count do
			if of[i].line then
				table.insert(lines, { skin = skin, corner = i })
			elseif luma(skin.colours[i]) > 0.12 then
				table.insert(points, { at = skin.places[i], colour = skin.colours[i] })
			end
		end
	end
	if #lines == 0 or #points == 0 then
		return
	end
	local near = Form.near(points, 0.09)
	for _, line in lines do
		local one = near(line.skin.places[line.corner])
		if one then
			line.skin.colours[line.corner] = one.colour * 0.74
		end
	end
end

-- Everything of the pictures no skin covers: the drawings of a face, and what lies between the pieces.
function Form.wash(part: Any, wash: (Vector3) -> Vector3, rest: (() -> ())?)
	local width, pixels, covered = part.width, part.pixels, part.covered
	local known = {}
	for y = 0, width - 1 do
		for i = y * width, y * width + width - 1 do
			if not covered or readu8(covered, i) == 0 then
				local value = readu32(pixels, i * 4)
				local to = known[value]
				if not to then
					local c = wash(v3(value % 256, value // 256 % 256, value // 65536 % 256) / 255)
					to = floor(clamp(c.X, 0, 1) * 255 + 0.5)
						+ floor(clamp(c.Y, 0, 1) * 255 + 0.5) * 256
						+ floor(clamp(c.Z, 0, 1) * 255 + 0.5) * 65536
						+ 0xFF000000
					known[value] = to
				end
				writeu32(pixels, i * 4, to)
			end
		end
		if rest and y % 16 == 15 then
			rest()
		end
	end
end

-- The few colours a coat really has: { Vector3 }, the most used first.
function Form.palette(body: Body, most: number, apart: number): { Vector3 }
	local list, weight, seen = {}, {}, {}
	for _, skin in body.skins do
		for i = 1, skin.count do
			local c = skin.colours[i]
			local best, far = 0, apart * apart
			for k, other in list do
				local d = c - other
				local f = d:Dot(d)
				if f < far then
					best, far = k, f
				end
			end
			local much = skin.wide[i]
			if best > 0 then
				weight[best] += much
				seen[best] += 1
				list[best] += (c - list[best]) / min(seen[best], 400)
			else
				table.insert(list, c)
				table.insert(weight, much)
				table.insert(seen, 1)
			end
		end
	end
	local order = {}
	for k in list do
		order[k] = k
	end
	-- Colourful ones come first: five bright tips of five arms are more to her than three tones of the same cream.
	for k, c in list do
		weight[k] *= 0.15 + max(c.X, c.Y, c.Z) - min(c.X, c.Y, c.Z)
	end
	table.sort(order, function(a, b)
		return weight[a] > weight[b]
	end)
	local out = {}
	for k = 1, min(most, #order) do
		out[k] = list[order[k]]
	end
	return out
end

-- still: near the face something small may have a colour nobody else has, a pink nose: it keeps it.
function Form.snap(palette: { Vector3 }, colour: Vector3, still: number?): Vector3
	local best, far = palette[1], math.huge
	for _, other in palette do
		local d = colour - other
		local f = d:Dot(d)
		if f < far then
			best, far = other, f
		end
	end
	return if still and still < 0.5 and far > 0.035 then colour else best
end

-- ─── Small pieces of their own ───────────────────────────────────────────────────────

local Extra = {}
Extra.__index = Extra
Form.Extra = Extra

-- A part like the ones Unpack gives; its picture is a row of swatches.
function Extra.new(name: string)
	return setmetatable({
		name = name,
		width = 32,
		pixels = buffer.create(32 * 32 * 4),
		places = {},
		normals = {},
		uvs = {},
		faces = {},
		bones = {},
		weights = {},
		_swatch = {},
		_count = 0,
	}, Extra)
end

function Extra:Colour(colour: Vector3): Vector2
	local value = floor(clamp(colour.X, 0, 1) * 31 + 0.5) * 1024
		+ floor(clamp(colour.Y, 0, 1) * 31 + 0.5) * 32
		+ floor(clamp(colour.Z, 0, 1) * 31 + 0.5)
	local uv = self._swatch[value]
	if not uv then
		local k = self._count % 64
		self._count += 1
		local x, y = k % 8 * 4, k // 8 * 4
		local dotOf = floor(clamp(colour.X, 0, 1) * 255 + 0.5)
			+ floor(clamp(colour.Y, 0, 1) * 255 + 0.5) * 256
			+ floor(clamp(colour.Z, 0, 1) * 255 + 0.5) * 65536
			+ 0xFF000000
		for j = 0, 3 do
			for i = 0, 3 do
				writeu32(self.pixels, ((y + j) * 32 + x + i) * 4, dotOf)
			end
		end
		uv = v2((x + 2) / 32, (y + 2) / 32)
		self._swatch[value] = uv
	end
	return uv
end

function Extra:Corner(
	at: Vector3,
	out: Vector3,
	uv: Vector2,
	bones: { number }?,
	weights: { number }?
): number
	local i = #self.places + 1
	self.places[i], self.normals[i], self.uvs[i] = at, out, uv
	self.bones[i], self.weights[i] = bones, weights
	return i
end

function Extra:Face(a: number, b: number, c: number)
	table.insert(self.faces, { a, b, c })
end

local BALL = {}
do -- an octahedron cut once: 32 triangles, round enough for what is small
	local corners = { v3(1, 0, 0), v3(-1, 0, 0), v3(0, 1, 0), v3(0, -1, 0), v3(0, 0, 1), v3(0, 0, -1) }
	local first = {
		{ 1, 3, 5 },
		{ 5, 3, 2 },
		{ 2, 3, 6 },
		{ 6, 3, 1 },
		{ 5, 4, 1 },
		{ 2, 4, 5 },
		{ 6, 4, 2 },
		{ 1, 4, 6 },
	}
	local faces, mids = {}, {}
	local function mid(a: number, b: number): number
		local key = min(a, b) * 100 + max(a, b)
		if not mids[key] then
			table.insert(corners, (corners[a] + corners[b]).Unit)
			mids[key] = #corners
		end
		return mids[key]
	end
	for _, f in first do
		-- Counter-clockwise seen from outside, as the engine wants it.
		local a, b, c = f[1], f[2], f[3]
		local way = (corners[b] - corners[a]):Cross(corners[c] - corners[a])
		if way:Dot(corners[a]) < 0 then
			b, c = c, b
		end
		local x, y, z = mid(a, b), mid(b, c), mid(c, a)
		for _, g in { { a, x, z }, { x, b, y }, { z, y, c }, { x, y, z } } do
			table.insert(faces, g)
		end
	end
	BALL.corners, BALL.faces = corners, faces
end

-- A ball or an egg: size = its three half lengths along the axes of `frame`.
function Extra:Ball(frame: CFrame, size: Vector3, colour: Vector3, bones: { number }?, weights: { number }?)
	local uv = self:Colour(colour)
	local base = #self.places
	for _, c in BALL.corners do
		self:Corner(frame * (c * size), frame:VectorToWorldSpace((c / size).Unit), uv, bones, weights)
	end
	for _, f in BALL.faces do
		self:Face(base + f[1], base + f[2], base + f[3])
	end
end

return Form
