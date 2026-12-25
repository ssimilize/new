--!native
--!optimize 2
--[[
	Solids: what a body bumps into, stands on and goes under, without the physics of the engine: the things of the kit do not
	collide (they are only on the clients, and thousands). A thing is the upright drums and boxes and the top map that
	labs/body/solids cut from its real mesh (Shapes), turned and scaled to where it stands now.

		local solids = Solids.new()
		solids:Set(id, recipe, x, y, z, yaw, scale, tag) -> thing | nil     y = its lowest point; the same id again moves it
		solids:Drop(id)       solids:Get(id)
		solids:Floor(x, z, top, tall) -> y | nil, thing          the highest place to stand that is not above `top`
		solids:Push(x, z, r, low, high, tall) -> x, z, thing | nil, how far      out of every wall
		solids:Roof(x, z, r, low, tall) -> y, thing              the lowest underside above `low` (math.huge)
		solids:Near(x, z, reach, fn(thing, distance))            distance to its rim, 0 or less inside
		solids:Hit(ox, oy, oz, dx, dy, dz, far) -> thing | nil, distance        the first one a look or a finger meets
		solids:Cast(from, dir, far, fat, fn(thing, distance, how broad there))        everything on a line so thick, true to its shape

		Solids.Aside(list, x, z, r, tall, low) -> x, z           past the round feet { x, z, r, top } of large ones: softly, one slides round them

	`tall` is the height of who asks: a thing lower than SOLID of it is nothing to him (Config).
	thing = { id, recipe, tag, x, y, z, yaw, scale, tall, wide (radius around x z) }
]]

local Config = require(script.Parent.Config)
local Shapes = require(script.Parent.Shapes)

local abs, max, min, floor, sqrt, cos, sin, huge, clamp =
	math.abs, math.max, math.min, math.floor, math.sqrt, math.cos, math.sin, math.huge, math.clamp

local CELL, MAP, FIRST, LEVELS = 48, 16, 36, 88

local Solids = {}
Solids.__index = Solids

type Shape = {
	tall: number,
	foot: number,
	x0: number,
	x1: number,
	z0: number,
	z1: number,
	rows: { { number } },
	map: buffer,
}

local read: { [string]: any } = {}

-- One line of Shapes, read once. The map keeps shares of 255, 0 = nothing there.
local function shapeOf(recipe: string): any
	local have = read[recipe]
	if have ~= nil then
		return have
	end
	local line = Shapes[recipe]
	if not line then
		read[recipe] = false
		return false
	end
	local head, body, letters = string.match(line, "^([^|]*)|([^|]*)|(.*)$")
	local n = {}
	for word in string.gmatch(head :: string, "%S+") do
		table.insert(n, tonumber(word))
	end
	local rows = {}
	for part in string.gmatch(body :: string, "[^;]+") do
		local row = {}
		for word in string.gmatch(part, "%S+") do
			table.insert(row, tonumber(word))
		end
		table.insert(rows, row)
	end
	local map = buffer.create(MAP * MAP)
	for i = 1, MAP * MAP do
		local code = string.byte(letters :: string, i) or 35
		if code >= FIRST then
			buffer.writeu8(map, i - 1, 1 + floor((code - FIRST) / LEVELS * 254 + 0.5))
		end
	end
	local shape =
		{ tall = n[1], foot = n[2], x0 = n[3], x1 = n[4], z0 = n[5], z1 = n[6], rows = rows, map = map }
	read[recipe] = shape
	return shape
end
Solids.Shape = shapeOf

local function named(words: { string }): (recipe: string) -> boolean
	local known: { [string]: boolean } = {}
	return function(recipe: string): boolean
		local is = known[recipe]
		if is == nil then
			is = false
			for _, word in words do
				is = is or string.find(recipe, word, 1, true) ~= nil
			end
			known[recipe] = is
		end
		return is
	end
end
Solids.soft = named(Config.SOFT)
local deck = named(Config.DECK)

function Solids.new(): any
	return setmetatable({ cells = {}, things = {}, mark = 0, wide = 0 }, Solids)
end

local function cellsOf(self: any, thing: any, fn: (list: { any }) -> ())
	for cx = floor((thing.x - thing.wide) / CELL), floor((thing.x + thing.wide) / CELL) do
		for cz = floor((thing.z - thing.wide) / CELL), floor((thing.z + thing.wide) / CELL) do
			local key = cx * 65536 + cz
			local list = self.cells[key]
			if not list then
				list = {}
				self.cells[key] = list
			end
			fn(list)
		end
	end
end

function Solids:Get(id: string): any
	return self.things[id]
end

function Solids:Drop(id: string)
	local thing = self.things[id]
	if thing then
		self.things[id] = nil
		cellsOf(self, thing, function(list)
			local at = table.find(list, thing)
			if at then
				list[at] = list[#list]
				list[#list] = nil
			end
		end)
	end
end

function Solids:Set(
	id: string,
	recipe: string,
	x: number,
	y: number,
	z: number,
	yaw: number,
	scale: number,
	tag: any?
): any
	self:Drop(id)
	local shape = shapeOf(recipe)
	if not shape then
		return nil
	end
	local reach = max(abs(shape.x0), abs(shape.x1))
	local deep = max(abs(shape.z0), abs(shape.z1))
	local thing = {
		id = id,
		recipe = recipe,
		tag = tag,
		x = x,
		y = y,
		z = z,
		yaw = yaw,
		scale = scale,
		tall = shape.tall * scale,
		wide = sqrt(reach * reach + deep * deep) * scale,
		shape = shape,
		c = cos(yaw),
		s = sin(yaw),
		soft = Solids.soft(recipe),
		deck = deck(recipe), -- a floor, but no wall and no roof
		seen = 0,
	}
	self.things[id] = thing
	cellsOf(self, thing, function(list)
		table.insert(list, thing)
	end)
	return thing
end

-- Where its middle is: many things do not stand around their own point.
function Solids.middle(thing: any): (number, number)
	local shape, scale = thing.shape, thing.scale
	local mx, mz = (shape.x0 + shape.x1) / 2 * scale, (shape.z0 + shape.z1) / 2 * scale
	return thing.x + thing.c * mx + thing.s * mz, thing.z - thing.s * mx + thing.c * mz
end

-- Into the thing's own studs: CFrame.Angles(0, yaw, 0) turns (x, z) to (c x + s z, -s x + c z).
local function into(thing: any, x: number, z: number): (number, number)
	local dx, dz = (x - thing.x) / thing.scale, (z - thing.z) / thing.scale
	return thing.c * dx - thing.s * dz, thing.s * dx + thing.c * dz
end

-- How high its top is here, from its foot, in the thing's own studs; nil beside it. Between the squares it goes straight.
local function topOf(shape: any, lx: number, lz: number): number?
	local u = (lx - shape.x0) / (shape.x1 - shape.x0) * MAP
	local v = (lz - shape.z0) / (shape.z1 - shape.z0) * MAP
	if u < 0 or v < 0 or u >= MAP or v >= MAP then
		return nil
	end
	local map = shape.map
	if buffer.readu8(map, floor(v) * MAP + floor(u)) == 0 then
		return nil
	end
	u -= 0.5
	v -= 0.5
	local i, j = floor(u), floor(v)
	local fu, fv = u - i, v - j
	local sum, weight = 0, 0
	for di = 0, 1 do
		for dj = 0, 1 do
			local a, b = i + di, j + dj
			if a >= 0 and b >= 0 and a < MAP and b < MAP then
				local value = buffer.readu8(map, b * MAP + a)
				if value > 0 then
					local w = (if di == 1 then fu else 1 - fu) * (if dj == 1 then fv else 1 - fv) + 1e-6
					sum += value * w
					weight += w
				end
			end
		end
	end
	return if weight > 0 then (sum / weight - 1) / 254 * shape.tall else nil
end

local function around(self: any, x: number, z: number, reach: number): { any }
	self.mark += 1
	local mark, found = self.mark, {}
	for cx = floor((x - reach) / CELL), floor((x + reach) / CELL) do
		for cz = floor((z - reach) / CELL), floor((z + reach) / CELL) do
			local list = self.cells[cx * 65536 + cz]
			if list then
				for _, thing in list do
					if thing.seen ~= mark then
						thing.seen = mark
						local dx, dz = thing.x - x, thing.z - z
						local far = reach + thing.wide
						if dx * dx + dz * dz < far * far then
							table.insert(found, thing)
						end
					end
				end
			end
		end
	end
	return found
end

local function counts(thing: any, tall: number): boolean
	return not thing.soft and thing.tall > tall * Config.SOLID
end

function Solids:Floor(x: number, z: number, top: number, tall: number): (number?, any)
	local best, on = nil, nil
	for _, thing in around(self, x, z, 0) do
		if counts(thing, tall) then
			local lx, lz = into(thing, x, z)
			local shape = thing.shape
			local h = topOf(shape, lx, lz)
			if h then
				local y = thing.y + h * thing.scale
				if y > top then -- under it, or inside: the highest shape below
					y = -huge
					for _, row in shape.rows do
						local high = thing.y + row[2] * thing.scale
						if high <= top and high > y then
							local u, v = (lx - row[3]) / row[5], (lz - row[4]) / row[6]
							if if row[7] == 1 then u * u + v * v < 1 else abs(u) < 1 and abs(v) < 1 then
								y = high
							end
						end
					end
				end
				if y > (best or -huge) then
					best, on = y, thing
				end
			end
		end
	end
	return best, on
end

-- Where the body has to go so that it does not stand in this shape: the change of place in the thing's own studs.
local function out(row: { number }, lx: number, lz: number, r: number): (number, number, number)
	local px, pz, hx, hz = lx - row[3], lz - row[4], row[5], row[6]
	if row[7] == 1 then
		-- an ellipse, wider by r: along the way out from its middle
		local ax, az = hx + r, hz + r
		local u, v = px / ax, pz / az
		local d = u * u + v * v
		if d >= 1 then
			return 0, 0, 0
		end
		d = sqrt(d)
		if d < 1e-3 then
			return ax, 0, ax
		end
		local gx, gz = u / ax, v / az -- the way its rim falls away
		local g = sqrt(gx * gx + gz * gz)
		local far = (1 - d) * d / g
		return gx / g * far, gz / g * far, far
	end
	local dx, dz = hx - abs(px), hz - abs(pz) -- inside: above 0
	if dx > 0 and dz > 0 then
		if dx < dz then
			return (dx + r) * (if px < 0 then -1 else 1), 0, dx + r
		end
		return 0, (dz + r) * (if pz < 0 then -1 else 1), dz + r
	end
	local nx, nz = max(-dx, 0), max(-dz, 0)
	local d = sqrt(nx * nx + nz * nz)
	if d >= r then
		return 0, 0, 0
	end
	local far = r - d
	return nx / d * far * (if px < 0 then -1 else 1), nz / d * far * (if pz < 0 then -1 else 1), far
end

function Solids:Push(
	x: number,
	z: number,
	r: number,
	low: number,
	high: number,
	tall: number
): (number, number, any, number)
	local hit, most = nil, 0
	for _ = 1, 3 do
		local moved = false
		for _, thing in around(self, x, z, r) do
			if not thing.deck and counts(thing, tall) and thing.y < high and thing.y + thing.tall > low then
				local scale, shape = thing.scale, thing.shape
				local lr = r / scale
				for _, row in shape.rows do
					if thing.y + row[1] * scale < high and thing.y + row[2] * scale > low then
						local lx, lz = into(thing, x, z)
						local ox, oz, far = out(row, lx, lz, lr)
						if far > 1e-4 then
							-- a slope one can walk up is no wall: how high is it where the body touches it?
							local inx, inz = lx - ox / far * lr, lz - oz / far * lr
							local h = topOf(shape, inx, inz)
							if not h or thing.y + h * scale > low then
								local step = far * scale
								x += (thing.c * ox + thing.s * oz) * scale
								z += (-thing.s * ox + thing.c * oz) * scale
								moved = true
								if step > most then
									hit, most = thing, step
								end
							end
						end
					end
				end
			end
		end
		if not moved then
			break
		end
	end
	return x, z, hit, most
end

-- Large wild ones breathe, turn and walk: no wall, but nobody runs through them. Whoever comes in is let out a share of the way at a time and
-- a little to one side, so that also who runs straight at the middle slides past.
local BULK = 0.38 -- the r of Wild:Bulks is this share of its height
local SOFT, SIDE, MOST = 0.25, 0.2, 1.6
function Solids.Aside(
	list: { any },
	x: number,
	z: number,
	r: number,
	tall: number,
	low: number
): (number, number)
	for _, one in list do
		local dx, dz, reach = x - one.x, z - one.z, one.r + r
		local d = dx * dx + dz * dz
		if d < reach * reach and one.r > tall * BULK and low < one.top then -- whoever is as large as it goes where she likes
			d = sqrt(d)
			local step = min((reach - d) * SOFT, MOST)
			if d < 1e-3 then
				dx, dz = 1, 0
			else
				dx, dz = dx / d, dz / d
			end
			x += (dx - dz * SIDE) * step
			z += (dz + dx * SIDE) * step
		end
	end
	return x, z
end

function Solids:Roof(x: number, z: number, r: number, low: number, tall: number): (number, any)
	local best, hit = huge, nil
	for _, thing in around(self, x, z, r) do
		if not thing.deck and counts(thing, tall) then
			local lx, lz = into(thing, x, z)
			local lr = r * 0.6 / thing.scale
			for _, row in thing.shape.rows do
				local y = thing.y + row[1] * thing.scale
				if y > low and y < best then
					local u, v = (lx - row[3]) / (row[5] + lr), (lz - row[4]) / (row[6] + lr)
					if if row[7] == 1 then u * u + v * v < 1 else abs(u) < 1 and abs(v) < 1 then
						best, hit = y, thing
					end
				end
			end
		end
	end
	return best, hit
end

function Solids:Near(x: number, z: number, reach: number, fn: (any, number) -> ())
	for _, thing in around(self, x, z, reach) do
		local dx, dz = thing.x - x, thing.z - z
		fn(thing, sqrt(dx * dx + dz * dz) - thing.wide)
	end
end

-- The first thing on a line: its drum from foot to top, as wide as it is on average. Good enough for a finger.
function Solids:Hit(
	ox: number,
	oy: number,
	oz: number,
	dx: number,
	dy: number,
	dz: number,
	far: number
): (any, number)
	local best, found = far, nil
	self.mark += 1
	local mark = self.mark
	local flat = max(abs(dx), abs(dz), 1e-4)
	local stride = CELL * 0.5 / flat
	local t = 0
	while t <= best do
		local list = self.cells[floor((ox + dx * t) / CELL) * 65536 + floor((oz + dz * t) / CELL)]
		if list then
			for _, thing in list do
				if thing.seen ~= mark then
					thing.seen = mark
					local shape = thing.shape
					local r =
						clamp((shape.x1 - shape.x0 + shape.z1 - shape.z0) / 4 * thing.scale, 0.6, thing.wide)
					local mx, mz =
						(shape.x0 + shape.x1) / 2 * thing.scale, (shape.z0 + shape.z1) / 2 * thing.scale
					local cx, cz =
						thing.x + thing.c * mx + thing.s * mz, thing.z - thing.s * mx + thing.c * mz
					local px, pz = ox - cx, oz - cz
					local a, b, c = dx * dx + dz * dz, px * dx + pz * dz, px * px + pz * pz - r * r
					local d = b * b - a * c
					if d > 0 and a > 1e-9 then
						d = sqrt(d)
						local enter, leave = (-b - d) / a, (-b + d) / a
						if abs(dy) > 1e-6 then
							local y0, y1 = (thing.y - oy) / dy, (thing.y + thing.tall - oy) / dy
							enter = max(enter, min(y0, y1))
							leave = min(leave, max(y0, y1))
						elseif oy < thing.y or oy > thing.y + thing.tall then
							leave = -1
						end
						enter = max(enter, 0)
						if enter <= leave and enter < best then
							best, found = enter, thing
						end
					end
				end
			end
		end
		t += stride
	end
	return found, best
end

-- Everything on a line: against the drums and boxes of its shape, not against the one around it (a mushroom is a thin stem and a
-- wide hat). distance <= 0: the line begins inside it. broad: how wide the piece is that stands in the way, studs.
function Solids:Cast(
	from: Vector3,
	dir: Vector3,
	far: number,
	fat: number,
	fn: (any, number, number, boolean) -> ()
)
	self.mark += 1
	local mark = self.mark
	local ox, oy, oz, dx, dy, dz = from.X, from.Y, from.Z, dir.X, dir.Y, dir.Z
	local stride = CELL * 0.5 / max(abs(dx), abs(dz), 1e-4)
	local t = 0
	while t < far + stride do
		local at = min(t, far)
		local list = self.cells[floor((ox + dx * at) / CELL) * 65536 + floor((oz + dz * at) / CELL)]
		for _, thing in list or {} do
			if thing.seen == mark then
				continue
			end
			thing.seen = mark
			-- far from it?
			local px, pz = thing.x - ox, thing.z - oz
			local along = clamp(px * dx + pz * dz, 0, far)
			local qx, qz = px - dx * along, pz - dz * along
			local r = thing.wide + fat + abs(dy) * along
			if qx * qx + qz * qz > r * r then
				continue
			end
			local scale = thing.scale
			local lx, lz = into(thing, ox, oz)
			local vx, vz = (thing.c * dx - thing.s * dz) / scale, (thing.s * dx + thing.c * dz) / scale
			local pad = fat / scale
			local first, broad, last = huge, 0, 0
			for _, row in thing.shape.rows do
				local enter, leave = -huge, far
				local low, high = thing.y + row[1] * scale - fat - oy, thing.y + row[2] * scale + fat - oy
				if abs(dy) > 1e-6 then
					enter, leave = max(enter, min(low / dy, high / dy)), min(leave, max(low / dy, high / dy))
				elseif low > 0 or high < 0 then
					continue
				end
				local hx, hz = row[5] + pad, row[6] + pad
				local ux, uz = lx - row[3], lz - row[4]
				if row[7] == 1 then
					local gx, gz, wx, wz = ux / hx, uz / hz, vx / hx, vz / hz
					local a, b, c = wx * wx + wz * wz, gx * wx + gz * wz, gx * gx + gz * gz - 1
					if a > 1e-12 then
						local d = b * b - a * c
						if d <= 0 then
							continue
						end
						d = sqrt(d)
						enter, leave = max(enter, (-b - d) / a), min(leave, (-b + d) / a)
					elseif c > 0 then
						continue
					end
				else
					for _, side in { { ux, vx, hx }, { uz, vz, hz } } do
						if abs(side[2]) > 1e-9 then
							local a, b = (-side[3] - side[1]) / side[2], (side[3] - side[1]) / side[2]
							enter, leave = max(enter, min(a, b)), min(leave, max(a, b))
						elseif abs(side[1]) > side[3] then
							leave = -1
						end
					end
				end
				if leave > max(enter, 0) then
					if enter < first then
						first = enter
					end
					broad, last = max(broad, 2 * max(row[5], row[6]) * scale), max(last, leave)
				end
			end
			if first < huge then
				fn(thing, first, broad, last >= far) -- true: the far end lies inside of it
			end
		end
		t += stride
	end
end

return Solids
