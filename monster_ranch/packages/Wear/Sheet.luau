--!native
--!optimize 2
--[[
	Sheet: clothes painted like the face. The rules that would cut colours into the triangles (Cut.split, Cut.line, the drawn
	shade) are asked for every pixel of one opaque picture instead: stripes, folds and seams are crisp however few triangles
	there are, and one jacket can wear many paintings.

		local sheet = Sheet.new("cloth")
		sheet:Chart(shape, options) -> chart           cut open and laid flat, in studs
		    rules = shape.rules, back = CFrame?, tones?, late = rules over the shade, in the bind pose
		    base = fn(p, q, h) -> colour     instead of the colours of the corners, for a swept blade (Lock)
		    open = true                      its inside is left out: it keeps the colour of its corners
		    stuff = Stuff.new(..)            what it is made of: a pattern under the shade, a shine over it
		sheet:Slot(chart, i, uvs, known, mirrored) -> index       where corner i lies: its place in uvs is filled in by Pack
		sheet:Flat(colour, kind, uvs, known) -> index             the middle of a small field of that colour: what is in no
		    island (the inside of a lock). Under a glowing surface the paint of a corner counts for nothing
		sheet:Pack(side) -> texels a stud                          lays everything into the square. Again with another side:
		    the places in uvs follow, as long as no mesh is made of them
		sheet:Paint(tone(colour, kind) -> r, g, b, rest) -> buffer, RGBA

	Rules are functions (x, y, z, nx, ny, nz, p, q, h) of the space the shape was cut in; back brings a place of the bind pose
	there. p, q, h only on a blade: how far along, across and up. The corner at 0, 0 is white, beside it lie the flat fields.
]]

local Cut = require(script.Parent.Cut)
local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Sheet = {}
Sheet.__index = Sheet

local floor, ceil, sqrt, abs, max, min = math.floor, math.ceil, math.sqrt, math.abs, math.max, math.min
local mix = Shape.Colour.mix
local PAD = 2 -- texels around every island
local BIG = 1048576
local CELL = 0.12 -- studs: how finely one looks for triangles that lie on each other
local FIELD = 6 -- texels: a flat colour, and the white corner
local FIELDS = 160 -- one row of a sheet of 1024; more flat colours than that share the nearest one
Sheet.FIELDS = FIELDS
Sheet.WHITE = -1 -- a colour of a corner whose colour is in the picture

function Sheet.new(name: string): Any
	return setmetatable({
		name = name,
		charts = {},
		islands = {},
		slots = {},
		flats = {}, -- { colour, kind, x, y }
		flatOf = {},
		flatSlots = {},
	}, Sheet)
end

-- Do two triangles of the plane lie on each other? { x1, y1, x2, y2, x3, y3 }: no line between them, no.
local function meet(a: { number }, b: { number }): boolean
	for turn = 1, 2 do
		local one, two = if turn == 1 then a else b, if turn == 1 then b else a
		for i = 1, 5, 2 do
			local j = if i == 5 then 1 else i + 2
			local k = if j == 5 then 1 else j + 2
			local ex, ey = one[j] - one[i], one[j + 1] - one[i + 1]
			local own = ex * (one[k + 1] - one[i + 1]) - ey * (one[k] - one[i])
			local free = true
			for m = 1, 5, 2 do
				if (ex * (two[m + 1] - one[i + 1]) - ey * (two[m] - one[i])) * own > 0 then
					free = false
					break
				end
			end
			if free then
				return false
			end
		end
	end
	return true
end

-- ─── Laying flat ────────────────────────────────────────────────────────────────────

-- Islands grow from the largest triangle over the edges, as long as the skin faces the same way.
function Sheet:Chart(shape: Any, options: Any): Any
	local x, y, z, f = shape.x, shape.y, shape.z, shape.f
	local many = #f // 3
	local nx, ny, nz, size = table.create(many), table.create(many), table.create(many), table.create(many)
	local edges, order = {}, table.create(many)
	local beside = table.create(#f, 0)
	for t = 1, many do
		local i = t * 3 - 2
		local a, b, c = f[i], f[i + 1], f[i + 2]
		local ux, uy, uz = x[b] - x[a], y[b] - y[a], z[b] - z[a]
		local vx, vy, vz = x[c] - x[a], y[c] - y[a], z[c] - z[a]
		local px, py, pz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
		local long = max(sqrt(px * px + py * py + pz * pz), 1e-12)
		nx[t], ny[t], nz[t], size[t] = px / long, py / long, pz / long, long
		order[t] = t
		for e = 0, 2 do
			local p, q = f[i + e], f[i + (e + 1) % 3]
			local key = if p < q then p * BIG + q else q * BIG + p
			local other = edges[key]
			if other then
				beside[i + e], beside[other] = (other + 2) // 3, t
			else
				edges[key] = i + e
			end
		end
	end
	table.sort(order, function(a, b)
		return if size[a] == size[b] then a < b else size[a] > size[b]
	end)
	local island = table.create(many, 0)
	if options.open and shape.h then
		local h = shape.h
		for t = 1, many do
			if h[f[t * 3 - 2]] + h[f[t * 3 - 1]] + h[f[t * 3]] < -0.2 then
				island[t] = -1
			end
		end
	end
	local s, t2 = table.create(#f, 0), table.create(#f, 0)
	local chart = { shape = shape, island = island, s = s, t = t2, options = options }
	local function grow(
		seed: number,
		ax: number,
		ay: number,
		az: number,
		least: number,
		mark: number
	): { number }
		local list, at = { seed }, 1
		island[seed] = mark
		while at <= #list do
			local t = list[at]
			at += 1
			for i = t * 3 - 2, t * 3 do
				local other = beside[i]
				if
					other > 0
					and island[other] == 0
					and nx[other] * ax + ny[other] * ay + nz[other] * az > least
				then
					island[other] = mark
					list[#list + 1] = other
				end
			end
		end
		return list
	end
	for _, seed in order do
		if island[seed] ~= 0 then
			continue
		end
		local number = #self.islands + 1
		local list = grow(seed, nx[seed], ny[seed], nz[seed], 0.6, number)
		local ax, ay, az = 0, 0, 0
		for _, t in list do
			ax, ay, az = ax + nx[t] * size[t], ay + ny[t] * size[t], az + nz[t] * size[t]
			island[t] = 0
		end
		local long = max(sqrt(ax * ax + ay * ay + az * az), 1e-9)
		ax, ay, az = ax / long, ay / long, az / long
		if nx[seed] * ax + ny[seed] * ay + nz[seed] * az < 0.5 then
			ax, ay, az = nx[seed], ny[seed], nz[seed]
		end
		local grown = grow(seed, ax, ay, az, 0.45, number)
		-- Up stays up where there is one.
		local ux, uy, uz = -ax * ay, 1 - ay * ay, -az * ay
		long = sqrt(ux * ux + uy * uy + uz * uz)
		if long < 0.3 then
			ux, uy, uz = -ax * az, -ay * az, 1 - az * az
			long = sqrt(ux * ux + uy * uy + uz * uz)
		end
		ux, uy, uz = ux / long, uy / long, uz / long
		local rx, ry, rz = uy * az - uz * ay, uz * ax - ux * az, ux * ay - uy * ax
		-- A sleeve and the flank below it face the same way: laid flat they would share their place in the picture, and one
		-- would paint over the other. What lies on something waits for an island of its own.
		list = {}
		local cells: { [number]: { { number } } } = {}
		for _, t in grown do
			local flat, u, v = table.create(6), 0, 0
			for k = 1, 3 do
				local n = f[t * 3 - 3 + k]
				local p, q = x[n] * rx + y[n] * ry + z[n] * rz, x[n] * ux + y[n] * uy + z[n] * uz
				flat[k * 2 - 1], flat[k * 2] = p, q
				u, v = u + p / 3, v + q / 3
			end
			for k = 1, 5, 2 do -- a little smaller: neighbours only touch
				flat[k], flat[k + 1] = u + (flat[k] - u) * 0.97, v + (flat[k + 1] - v) * 0.97
			end
			local x0, x1 =
				floor(min(flat[1], flat[3], flat[5]) / CELL), floor(max(flat[1], flat[3], flat[5]) / CELL)
			local y0, y1 =
				floor(min(flat[2], flat[4], flat[6]) / CELL), floor(max(flat[2], flat[4], flat[6]) / CELL)
			local free = true
			for cx = x0, x1 do
				for cy = y0, y1 do
					for _, other in cells[cx * 4096 + cy] or {} do
						if meet(flat, other) then
							free = false
							break
						end
					end
				end
			end
			if free then
				list[#list + 1] = t
				for cx = x0, x1 do
					for cy = y0, y1 do
						local key = cx * 4096 + cy
						local cell = cells[key]
						if not cell then
							cell = {}
							cells[key] = cell
						end
						table.insert(cell, flat)
					end
				end
			else
				island[t] = 0
			end
		end
		-- The turn that needs the smallest box.
		local best, turn = math.huge, 0
		local box = { 0, 0, 0, 0 }
		for degrees = 0, 80, 10 do
			local c, d = math.cos(math.rad(degrees)), math.sin(math.rad(degrees))
			local a0, a1, b0, b1 = math.huge, -math.huge, math.huge, -math.huge
			for _, t in list do
				for i = t * 3 - 2, t * 3 do
					local n = f[i]
					local p = x[n] * rx + y[n] * ry + z[n] * rz
					local q = x[n] * ux + y[n] * uy + z[n] * uz
					local a, b = p * c + q * d, q * c - p * d
					a0, a1, b0, b1 = min(a0, a), max(a1, a), min(b0, b), max(b1, b)
				end
			end
			local area = (a1 - a0 + 0.02) * (b1 - b0 + 0.02)
			if area < best * 0.96 then
				best, turn, box = area, degrees, { a0, a1, b0, b1 }
			end
		end
		local c, d = math.cos(math.rad(turn)), math.sin(math.rad(turn))
		-- Lying ones stand up: rows of the picture fill better.
		local lies = box[2] - box[1] > box[4] - box[3]
		for _, t in list do
			for i = t * 3 - 2, t * 3 do
				local n = f[i]
				local p = x[n] * rx + y[n] * ry + z[n] * rz
				local q = x[n] * ux + y[n] * uy + z[n] * uz
				local a, b = p * c + q * d - box[1], q * c - p * d - box[3]
				if lies then
					a, b = b, box[2] - box[1] - a
				end
				s[i], t2[i] = a, b
			end
		end
		local wide, tall = box[2] - box[1], box[4] - box[3]
		self.islands[number] = {
			chart = chart,
			list = list,
			wide = if lies then tall else wide,
			tall = if lies then wide else tall,
			colour = shape.c[seed * 3 - 2],
			x = 0,
			y = 0,
		}
	end
	table.insert(self.charts, chart)
	return chart
end

-- Corner i of the shape, or of its mirror image (which turns every triangle round).
function Sheet:Slot(chart: Any, i: number, uvs: { number }, known: Any, mirrored: boolean): number
	local at = i
	if mirrored then
		local e = (i - 1) % 3
		at = if e == 1 then i + 1 elseif e == 2 then i - 1 else i
	end
	local number = chart.island[(at + 2) // 3]
	local key = chart.shape.f[at] * 65536 + number
	local slot = known[key]
	if not slot then
		slot = #uvs // 2 + 1
		uvs[slot * 2 - 1], uvs[slot * 2] = 0, 0
		known[key] = slot
		table.insert(self.slots, { uvs, slot, number, chart.s[at], chart.t[at] })
	end
	return slot
end

function Sheet:Flat(colour: number, kind: string?, uvs: { number }, known: Any): number
	local key = (kind or "") .. colour
	local number = self.flatOf[key]
	if not number then
		if #self.flats < FIELDS then
			number = #self.flats + 1
			self.flats[number] = { colour = colour, kind = kind, x = 0, y = 0 }
		else
			local least = math.huge
			for i, one in self.flats do
				local dr = one.colour // 65536 - colour // 65536
				local dg = one.colour // 256 % 256 - colour // 256 % 256
				local db = one.colour % 256 - colour % 256
				local far = dr * dr + dg * dg + db * db + (if one.kind == kind then 0 else 200)
				if far < least then
					least, number = far, i
				end
			end
		end
		self.flatOf[key] = number
	end
	local slot = known[number]
	if not slot then
		slot = #uvs // 2 + 1
		uvs[slot * 2 - 1], uvs[slot * 2] = 0, 0
		known[number] = slot
		table.insert(self.flatSlots, { uvs, slot, number })
	end
	return slot
end

--[[
	One island after the other, the big ones first, each where its top stays lowest on the skyline { x, y, wide } of what
	lies already; turned by a quarter when that is better. true when all fit at so many texels a stud.
]]
local function lay(islands: { Any }, order: { number }, side: number, scale: number, fields: number): boolean
	-- The white corner and the flat fields lie in the first rows.
	local row = side // FIELD
	local line = if fields < row
		then { { 0, FIELD, fields * FIELD }, { fields * FIELD, 0, side - fields * FIELD } }
		else { { 0, ceil(fields / row) * FIELD, side } }
	for _, number in order do
		local one = islands[number]
		local a, b = ceil(one.wide * scale) + 1 + PAD * 2, ceil(one.tall * scale) + 1 + PAD * 2
		local best, at, high, turned = math.huge, 0, 0, false
		for turn = 0, 1 do
			local wide, tall = if turn == 0 then a else b, if turn == 0 then b else a
			for i, part in line do
				if part[1] + wide > side then
					break
				end
				local y, k, left = 0, i, wide
				while left > 0 do
					y = max(y, line[k][2])
					left -= line[k][3]
					k += 1
				end
				local cost = (y + tall) * 4096 + part[1]
				if cost < best and y + tall <= side then
					best, at, high, turned = cost, i, y, turn == 1
				end
			end
		end
		if at == 0 then
			return false
		end
		local wide, tall = if turned then b else a, if turned then a else b
		local x = line[at][1]
		one.x, one.y, one.turned = x + PAD, high + PAD, turned
		-- The skyline over it.
		local left = wide
		while left > 0 do
			local part = line[at]
			if part[3] <= left then
				left -= part[3]
				table.remove(line, at)
			else
				part[1] += left
				part[3] -= left
				left = 0
			end
		end
		table.insert(line, at, { x, high + tall, wide })
		local i = max(at - 1, 1)
		while i < #line and i <= at + 1 do
			if line[i][2] == line[i + 1][2] then
				line[i][3] += line[i + 1][3]
				table.remove(line, i + 1)
			else
				i += 1
			end
		end
	end
	return true
end

-- A place of an island, in texels of the picture.
local function spot(one: Any, s: number, t: number, scale: number): (number, number)
	if one.turned then
		return one.x + 0.5 + t * scale, one.y + 0.5 + (one.wide - s) * scale
	end
	return one.x + 0.5 + s * scale, one.y + 0.5 + t * scale
end

function Sheet:Pack(side: number): number
	local islands = self.islands
	local order = table.create(#islands)
	for number in islands do
		order[number] = number
	end
	table.sort(order, function(a, b)
		local p, q = max(islands[a].tall, islands[a].wide), max(islands[b].tall, islands[b].wide)
		return if p == q then a < b else p > q
	end)
	local fields = #self.flats + 1
	local low, high = 4, 600
	for _ = 1, 12 do
		local middle = (low + high) / 2
		if lay(islands, order, side, middle, fields) then
			low = middle
		else
			high = middle
		end
	end
	lay(islands, order, side, low, fields)
	for i, flat in self.flats do
		flat.x, flat.y = i % (side // FIELD) * FIELD, i // (side // FIELD) * FIELD
	end
	for _, one in self.flatSlots do
		local flat = self.flats[one[3]]
		one[1][one[2] * 2 - 1], one[1][one[2] * 2] = (flat.x + FIELD / 2) / side, (flat.y + FIELD / 2) / side
	end
	for _, one in self.slots do
		local own = islands[one[3]]
		local u, v = spot(own, one[4], one[5], low)
		one[1][one[2] * 2 - 1], one[1][one[2] * 2] = u / side, v / side
	end
	self.side, self.scale = side, low
	return low
end

-- ─── Painting ───────────────────────────────────────────────────────────────────────

local LX, LY, LZ = Cut.LIGHT[1], Cut.LIGHT[2], Cut.LIGHT[3]

-- The shade of a piece as a rule: above 0 in the dark, and over how much of its measure the edge is soft.
local function dark(tones: Any, texel: number): (any, number)
	local drawn = tones.drawn
	if drawn then
		return drawn, texel
	end
	local level = tones.level or 0.06
	return function(_, _, _, a, b, c)
		return level - (a * LX + b * LY + (sqrt(c * c + 0.03) - 0.05) * LZ)
	end,
		0.03
end

-- What a rule says of a colour.
local function painted(with: any, colour: number, x, y, z, a, b, c, p, q, h): number
	if with == nil then
		return colour
	elseif type(with) == "function" then
		return with(x, y, z, a, b, c, colour, p, q, h)
	end
	return with
end

-- One rule after the other. much: 2 = holds for the whole triangle, 0 = nowhere in it, 1 = ask.
local function follow(
	list: any,
	much: { number },
	colour: number,
	scale: number,
	x,
	y,
	z,
	a,
	b,
	c,
	p,
	q,
	h
): number
	for k, rule in list do
		local here = much[k]
		local share = if here == 2 then 1 else 0
		if here == 1 then
			local value = rule.field(x, y, z, a, b, c, p, q, h)
			local half = rule.half
			if half then
				-- A line thinner than a texel is paler, not gone.
				share = math.clamp((half - abs(value)) * scale + 0.5, 0, min(1, half * 2 * scale))
			else
				share = math.clamp(value * scale + 0.5, 0, 1)
			end
		end
		if share > 0 and rule.only and not rule.only(x, y, z) then
			continue
		end
		if share >= 1 then
			colour = painted(rule.inside, colour, x, y, z, a, b, c, p, q, h)
		elseif share <= 0 then
			colour = painted(rule.outside, colour, x, y, z, a, b, c, p, q, h)
		else
			colour = mix(
				painted(rule.outside, colour, x, y, z, a, b, c, p, q, h),
				painted(rule.inside, colour, x, y, z, a, b, c, p, q, h),
				share
			)
		end
	end
	return colour
end

function Sheet:Paint(tone: (number, string?) -> (number, number, number), rest: () -> ()): buffer
	local side, scale = self.side, self.scale
	local texel = 1 / scale
	local pixels = buffer.create(side * side * 4)
	local own = buffer.create(side * side)
	local words, books, kind = {}, {}, nil :: string?
	local function open(of: string?)
		kind = of
		words = books[of or ""] or {}
		books[of or ""] = words
	end
	local function word(colour: number): number
		local value = words[colour]
		if not value then
			local r, g, b = tone(colour, kind)
			value = floor(r * 255 + 0.5)
				+ floor(g * 255 + 0.5) * 256
				+ floor(b * 255 + 0.5) * 65536
				+ 4278190080
			words[colour] = value
		end
		return value
	end
	for i = 0, side * side - 1 do
		buffer.writeu32(pixels, i * 4, 0xFFFFFFFF)
	end
	for _, flat in self.flats do
		open(flat.kind)
		local colour = word(flat.colour)
		for y = flat.y, flat.y + FIELD - 1 do
			for x = flat.x, flat.x + FIELD - 1 do
				buffer.writeu32(pixels, (y * side + x) * 4, colour)
			end
		end
	end
	for _, one in self.islands do
		open(one.chart.options.kind)
		local stuff = one.chart.options.stuff
		local base = word(if stuff then stuff.flat(one.colour) else one.colour)
		local wide, tall = one.wide, one.tall
		if one.turned then
			wide, tall = tall, wide
		end
		for py = max(one.y - PAD, 0), min(one.y + ceil(tall * scale) + PAD, side - 1) do
			for px = max(one.x - PAD, 0), min(one.x + ceil(wide * scale) + PAD, side - 1) do
				buffer.writeu32(pixels, (py * side + px) * 4, base)
			end
		end
	end
	rest()

	for _, chart in self.charts do
		local shape, options = chart.shape, chart.options
		open(options.kind)
		local x, y, z, f, c = shape.x, shape.y, shape.z, shape.f, shape.c
		local corners = shape:Corners()
		local id, cx, cy, cz = corners.id, corners.x, corners.y, corners.z
		local rules, back = options.rules or {}, options.back
		local base, pp, qq, hh = options.base, shape.p, shape.q, shape.h
		local late = options.late or {}
		local stuff = options.stuff
		local under, over = stuff and stuff.under, stuff and stuff.over
		local bx, by, bz, r1, r2, r3, r4, r5, r6, r7, r8, r9 = 0, 0, 0, 1, 0, 0, 0, 1, 0, 0, 0, 1
		if back then
			bx, by, bz, r1, r2, r3, r4, r5, r6, r7, r8, r9 = back:GetComponents()
		end
		local shade, soft, tint, depth = nil :: any, 0, nil :: any, 0
		if options.tones and (options.tones.depth or 1) > 0 then
			shade, soft = dark(options.tones, texel)
			tint, depth = options.tones.tint, options.tones.depth or 1
		end
		-- 1 in the mixed ones, 2 where a rule holds for the whole triangle, 0 where it does not.
		local state, after = table.create(#rules + 1, 0), table.create(#late + 1, 0)
		local sample = table.create(7 * 9, 0)
		for t = 1, #f // 3 do
			if chart.island[t] < 0 then
				continue
			end
			local i = t * 3 - 2
			local a, b, d = f[i], f[i + 1], f[i + 2]
			local ma, mb, md = id[i], id[i + 1], id[i + 2]
			local ax, ay, az, dx, dy, dz, ex, ey, ez = x[a], y[a], z[a], x[b], y[b], z[b], x[d], y[d], z[d]
			local nax, nay, naz = cx[ma], cy[ma], cz[ma]
			local nbx, nby, nbz = cx[mb], cy[mb], cz[mb]
			local ncx, ncy, ncz = cx[md], cy[md], cz[md]
			local long = sqrt(
				max(
					(ax - dx) ^ 2 + (ay - dy) ^ 2 + (az - dz) ^ 2,
					(ax - ex) ^ 2 + (ay - ey) ^ 2 + (az - ez) ^ 2,
					(dx - ex) ^ 2 + (dy - ey) ^ 2 + (dz - ez) ^ 2
				)
			)
			-- Seven places tell which rules matter here.
			for k = 0, 6 do
				local p, q = 1 / 3, 1 / 3
				if k < 3 then
					p, q = if k == 0 then 1 else 0, if k == 1 then 1 else 0
				elseif k < 6 then
					p, q = if k == 3 then 0 else 0.5, if k == 4 then 0 else 0.5
				end
				local r = 1 - p - q
				local o = k * 9
				if pp then
					sample[o + 7] = pp[a] * p + pp[b] * q + pp[d] * r
					sample[o + 8] = qq[a] * p + qq[b] * q + qq[d] * r
					sample[o + 9] = hh[a] * p + hh[b] * q + hh[d] * r
				end
				sample[o + 1] = ax * p + dx * q + ex * r
				sample[o + 2] = ay * p + dy * q + ey * r
				sample[o + 3] = az * p + dz * q + ez * r
				sample[o + 4] = nax * p + nbx * q + ncx * r
				sample[o + 5] = nay * p + nby * q + ncy * r
				sample[o + 6] = naz * p + nbz * q + ncz * r
			end
			local function decide(field: any, edge: number, off: number, there: boolean): number
				local low, high = math.huge, -math.huge
				for k = 0, 6 do
					local o = k * 9
					local px, py, pz = sample[o + 1], sample[o + 2], sample[o + 3]
					local qx, qy, qz = sample[o + 4], sample[o + 5], sample[o + 6]
					if there and back then
						px, py, pz =
							r1 * px + r2 * py + r3 * pz + bx,
							r4 * px + r5 * py + r6 * pz + by,
							r7 * px + r8 * py + r9 * pz + bz
						qx, qy, qz =
							r1 * qx + r2 * qy + r3 * qz,
							r4 * qx + r5 * qy + r6 * qz,
							r7 * qx + r8 * qy + r9 * qz
					end
					local value = field(px, py, pz, qx, qy, qz, sample[o + 7], sample[o + 8], sample[o + 9])
					low, high = min(low, value), max(high, value)
				end
				local reach = max(long, high - low) * 0.34 + edge + off
				return if low > reach then 2 elseif high < -reach then 0 else 1
			end
			for k, rule in rules do
				local much = decide(rule.field, texel, rule.half or 0, true)
				state[k] = if rule.half and much == 2 then 0 else much
			end
			local shaded = if shade then decide(shade, soft, 0, false) else 0
			local quiet = true
			for k, rule in late do
				after[k] = decide(rule.field, texel, rule.half or 0, false)
				quiet = quiet and after[k] == 0
			end
			-- One colour all over: most of the picture.
			local whole = -1
			if quiet and not base and not stuff and c[i] == c[i + 1] and c[i] == c[i + 2] and shaded ~= 1 then
				local colour: any = c[i]
				for k, rule in rules do
					local with = if state[k] == 0 then rule.outside else rule.inside
					if state[k] == 1 or rule.only or type(with) == "function" then
						colour = nil
						break
					end
					colour = with or colour
				end
				if colour then
					if shaded == 2 then
						colour = if tint then tint(colour) else Cut.shade(colour, depth)
					end
					whole = word(colour)
				end
			end

			local c1, c2, c3 = c[i], c[i + 1], c[i + 2]
			local flat = c1 == c2 and c2 == c3
			local one = self.islands[chart.island[t]]
			local s, v = chart.s, chart.t
			local sa, ta = spot(one, s[i], v[i], scale)
			local sb, tb = spot(one, s[i + 1], v[i + 1], scale)
			local sc, tc = spot(one, s[i + 2], v[i + 2], scale)
			local area = (sb - sa) * (tc - ta) - (sc - sa) * (tb - ta)
			if abs(area) < 1e-6 then
				continue
			end
			local la = abs(area) / max(sqrt((sc - sb) ^ 2 + (tc - tb) ^ 2), 1e-6)
			local lb = abs(area) / max(sqrt((sa - sc) ^ 2 + (ta - tc) ^ 2), 1e-6)
			local lc = abs(area) / max(sqrt((sb - sa) ^ 2 + (tb - ta) ^ 2), 1e-6)
			for py = max(floor(min(ta, tb, tc) - PAD), 0), min(ceil(max(ta, tb, tc) + PAD), side - 1) do
				local v0 = py + 0.5
				for px = max(floor(min(sa, sb, sc) - PAD), 0), min(ceil(max(sa, sb, sc) + PAD), side - 1) do
					local u0 = px + 0.5
					local p = ((sb - u0) * (tc - v0) - (sc - u0) * (tb - v0)) / area
					local q = ((sc - u0) * (ta - v0) - (sa - u0) * (tc - v0)) / area
					local r = 1 - p - q
					local inside = min(p * la, q * lb, r * lc)
					if inside < -PAD then
						continue
					end
					local near = if inside >= -0.02 then 255 else floor(200 + inside * 90)
					local at = py * side + px
					if buffer.readu8(own, at) >= near then
						continue
					end
					buffer.writeu8(own, at, near)
					if whole >= 0 then
						buffer.writeu32(pixels, at * 4, whole)
						continue
					end
					if near < 255 then
						p, q, r = max(p, 0), max(q, 0), max(r, 0)
						local sum = p + q + r
						p, q, r = p / sum, q / sum, r / sum
					end
					-- On the round skin, not on the flat triangle.
					local gx, gy, gz =
						ax * p + dx * q + ex * r, ay * p + dy * q + ey * r, az * p + dz * q + ez * r
					local ha = ((gx - ax) * nax + (gy - ay) * nay + (gz - az) * naz) * p * 0.75
					local hb = ((gx - dx) * nbx + (gy - dy) * nby + (gz - dz) * nbz) * q * 0.75
					local hc = ((gx - ex) * ncx + (gy - ey) * ncy + (gz - ez) * ncz) * r * 0.75
					gx -= ha * nax + hb * nbx + hc * ncx
					gy -= ha * nay + hb * nby + hc * ncy
					gz -= ha * naz + hb * nbz + hc * ncz
					local mx, my, mz =
						nax * p + nbx * q + ncx * r, nay * p + nby * q + ncy * r, naz * p + nbz * q + ncz * r
					local lx, ly, lz, kx, ky, kz = gx, gy, gz, mx, my, mz
					if back then
						lx, ly, lz =
							r1 * gx + r2 * gy + r3 * gz + bx,
							r4 * gx + r5 * gy + r6 * gz + by,
							r7 * gx + r8 * gy + r9 * gz + bz
						kx, ky, kz =
							r1 * mx + r2 * my + r3 * mz,
							r4 * mx + r5 * my + r6 * mz,
							r7 * mx + r8 * my + r9 * mz
					end
					local along, across, up = 0, 0, 0
					if pp then
						along = pp[a] * p + pp[b] * q + pp[d] * r
						across = qq[a] * p + qq[b] * q + qq[d] * r
						up = hh[a] * p + hh[b] * q + hh[d] * r
					end
					local colour = if base
						then base(along, across, up)
						elseif flat then c1
						else mix(mix(c1, c2, q / max(p + q, 1e-6)), c3, r)
					if rules[1] then
						colour =
							follow(rules, state, colour, scale, lx, ly, lz, kx, ky, kz, along, across, up)
					end
					if under then
						colour = under(colour, lx, ly, lz, kx, ky, kz, scale)
					end
					if shaded > 0 then
						local share = 1
						if shaded == 1 then
							share = math.clamp(shade(gx, gy, gz, mx, my, mz) / soft + 0.5, 0, 1)
						end
						if share > 0 then
							local deep = if tint then tint(colour) else Cut.shade(colour, depth)
							colour = if share >= 1 then deep else mix(colour, deep, share)
						end
					end
					if over then
						colour = over(colour, gx, gy, gz, mx, my, mz, scale)
					end
					if not quiet then
						colour = follow(late, after, colour, scale, gx, gy, gz, mx, my, mz, along, across, up)
					end
					buffer.writeu32(pixels, at * 4, word(colour))
				end
			end
			if t % 12 == 0 then
				rest()
			end
		end
		rest()
	end
	return pixels
end

return Sheet
