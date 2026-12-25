--!native
--!optimize 2
--[[
	Things: what stands in the lands, a pure function of the land id: the same on the server and on every client, so nothing
	about it is ever sent. The rows are in Rows/<land>.luau, one thing a line, places in studs from the middle of the land:

	  at <recipe> x,z [options]                    one
	  on <recipe> dx,dy,dz [options]               fastened to the one before (front +z, before scaling): grows and turns with it
	  ring <recipe> count x,z r [options]          around a place, evenly; `from` and `to` in degrees leave a gap
	  line <recipe> every x,z x,z .. [options]     along a line, one every so many studs, front to its right side
	  strew <a,b,c> count x,z r [options]          by itself inside a circle: never in water, on roads, cliffs or spots
	  free x,z r                                   nothing is strewn there (another system wants the place)

	  options   kitten | horse | house | hill     its natural size: it has a key, a golden rim, and can be shrunk and pocketed
	            x1.5 or x1-2 scale      turn30 (0 = front to the south, 90 = east)      in, out (rings)      pitch-90   roll5
	            y12  its lowest point so much above the ground      up30  its origin at this height of the world      float  on water
	            sway3 bob2 spin0.1 breathe0.03 hop2      how it lives (core World/Life)      wheel6  turns round its front, degrees a second
	            far  seen from everywhere      flat  no shadow      within110  (on) only for who is so close: tiles, planks, handles
	            lost0  under the sleeping dog: there only while he stands (server: state gone). lost1 to lost4: every fourth week

	A recipe without a slash is one of the land's own world. A toy of content/Decor (decor_bouncer) brings its other parts (its cap)
	by itself; whoever writes them down too does not get them twice.

		Things.of(land) -> { row }             everything there      Things.keyed(land) -> { [n] = row }, Things.list(land) -> { row }    only what has a key
		Things.get("t_toon_12") -> row | nil   Things.near(x, z, reach) -> { row }      with a key
		Things.natural(recipe) -> 0..3 | nil   the size it has out there      Things.seams(rest?) -> { row }   thread and buttons
		Things.presents() -> { row }           what stands on the 24 home sites as long as nobody lives there; row.site = "s1"
		Things.place(row, factor?) -> CFrame   where its origin stands, at scale row.scale * factor
	row = { key | false, recipe, land, x, z, r, natural | false, scale, wide, tall, live, far, flat, within, on = row | nil,
	        from = so high the eye must be to see it (only the clouds of a fold have it) }
	Strewn things reserve their numbers: one that finds no room is missing, and nobody else changes his key.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Decor = require(ReplicatedStorage.Content.Decor)
local Lands = require(ReplicatedStorage.Content.Lands)
local Stuffs = require(ReplicatedStorage.Content.Stuffs)
local Rng = require(ReplicatedStorage.Packages.Rng)
local Dog = require(script.Parent.Dog)
local Fold = require(script.Parent.Fold)
local Ground = require(script.Parent.Ground)
local Seam = require(script.Parent.Seam)
local Sizes = require(script.Parent.Sizes)
local Spots = require(script.Parent.Spots)
local Words = require(script.Parent.Words)
local Hues = require(ReplicatedStorage.Systems.WorldJelly.Hues)

local abs, clamp, max, min, sqrt, cos, sin, rad, atan2 =
	math.abs, math.clamp, math.max, math.min, math.sqrt, math.cos, math.sin, math.rad, math.atan2

local NATURAL = { kitten = 0, horse = 1, house = 2, hill = 3 }
local NUMBER = {
	"turn",
	"pitch",
	"roll",
	"sway",
	"bob",
	"spin",
	"breathe",
	"hop",
	"lost",
	"wheel",
	"within",
	"up",
	"from",
	"to",
	"x",
	"y",
}
local TRIES = 10
local EVERY = 21 -- studs between two stitches of a seam
local EDGE = Lands.SIDE / 2 - 34 -- nothing is strewn on a seam

Ground.RegisterTop("dog", Dog.top, Dog.X, Dog.Z, 420) -- also while he stands and turns round

-- The bridge over the south brook (story, "toon/bridge", 44 long, 20 wide): its deck.
local BRIDGE = { x = -10, z = 356, y = 9.1, turn = rad(-75) }
Ground.RegisterTop("bridge", function(x, z)
	local dx, dz = x - BRIDGE.x, z - BRIDGE.z
	if dx * dx + dz * dz > 600 then
		return nil
	end
	local along = (dx * sin(BRIDGE.turn) + dz * cos(BRIDGE.turn)) / 22
	local aside = dx * cos(BRIDGE.turn) - dz * sin(BRIDGE.turn)
	if abs(along) > 1 or abs(aside) > 9.5 then
		return nil
	end
	return BRIDGE.y + 5.4 * (1 - along * along) ^ 0.6 - 1.1 * math.exp(-(along * 22 / 7) ^ 2) + 0.15
end, BRIDGE.x, BRIDGE.z, 25)

local Things = {}

local function options(row: { any }, first: number): any
	local o: any = { low = 1, high = 1 }
	for i = first, #row do
		local word = tostring(row[i])
		if NATURAL[word] then
			o.natural = NATURAL[word]
		elseif word == "in" or word == "out" or word == "float" or word == "far" or word == "flat" then
			o[word] = true
		else
			local found = false
			for _, name in NUMBER do
				local rest = string.match(word, "^" .. name .. "(%-?[%d%.]+.*)$")
				if rest then
					if name == "x" then
						local a, b = string.match(rest, "^([%d%.]+)%-?([%d%.]*)$")
						o.low = tonumber(a)
						o.high = tonumber(b) or o.low
					else
						o[name] = tonumber(rest)
					end
					found = true
					break
				end
			end
			assert(found, "Things: what is " .. word .. " in " .. table.concat(row, " "))
		end
	end
	if o.sway or o.bob or o.spin or o.breathe or o.hop then
		o.live = { sway = o.sway, bob = o.bob, spin = o.spin, breathe = o.breathe, hop = o.hop }
	end
	return o
end

local function point(word: any): (number, number, number)
	local a, b, c = string.match(tostring(word), "^(%-?[%d%.]+),(%-?[%d%.]+),?(%-?[%d%.]*)$")
	assert(a, "Things: no place: " .. tostring(word))
	return tonumber(a) :: number, tonumber(b) :: number, tonumber(c) or 0
end

local made: { [string]: { all: { any }, keyed: { [number]: any } } } = {}
local natural: { [string]: number } = {}
local bare: { [string]: { { number } } } = {} -- the rows `free` of each land: x, z, r from its middle

local UNKNOWN = { 6, 6, 6, 0 }

-- rest is called now and then: lets a frame pass.
-- other: these rows instead of those of the land.
local function build(id: string, rest: () -> (), other: string?): any
	local home = Lands.ById[id]
	bare[id] = {}
	local all, keyed, count, gone = {}, {}, 0, {}
	local rows = script.Parent.Rows:FindFirstChild(id)
	local text = other or (if rows then require(rows) :: any else "")
	local last

	local function full(name: string): string
		return if string.find(name, "/", 1, true) then name else id .. "/" .. name
	end
	local function add(name: string, x: number, z: number, turn: number, o: any, scale: number): any
		local recipe = full(name)
		local size = Sizes[recipe]
		if not size then -- a land must not stay empty because of one thing; tools/check and the spec stop it
			warn("[Things] run tools/sizes.py, no size of " .. recipe)
			size = UNKNOWN
		end
		local row: any = {
			key = false,
			recipe = recipe,
			land = id,
			x = home.x + x,
			z = home.z + z,
			r = turn,
			natural = if o.natural then o.natural else false,
			scale = scale,
			wide = max(size[1], size[3]) * scale,
			tall = size[2] * scale,
			foot = size[4] * scale,
			pitch = o.pitch and rad(o.pitch),
			roll = o.roll and rad(o.roll),
			y = o.y,
			up = o.up,
			float = o.float,
			live = o.live,
			wheel = o.wheel,
			within = o.within,
			far = o.far,
			flat = o.flat,
			lost = o.lost,
			colour = Hues.of(recipe, x, z), -- what is made white: gummy bears, moulds
		}
		return row
	end
	-- The other parts of a toy, as content/Decor puts it together.
	local function whole(row: any)
		local world, name = string.match(row.recipe, "^(%l+)/decor_([%w_]+)$")
		local toy = world and Decor.ById[world .. "_" .. name]
		if not toy or toy.parts[1][1] ~= name then
			return
		end
		local body = toy.parts[1]
		local bx, by, bz = body[2] or 0, body[3] or 0, body[4] or 0
		if by ~= 0 and not row.on then -- its origin hangs so high over the ground
			row.y = (row.y or 0) + by * row.scale + row.foot
		end
		row.parts = {}
		for i = 2, #toy.parts do
			local part = toy.parts[i]
			local scale = (part[8] or 1) * row.scale
			local recipe = world .. "/decor_" .. part[1]
			local own: any = {
				key = false,
				natural = false,
				recipe = recipe,
				land = id,
				on = row,
				dx = (part[2] or 0) - bx,
				dy = (part[3] or 0) - by,
				dz = (part[4] or 0) - bz,
				x = row.x,
				z = row.z,
				r = rad(part[5] or 0),
				pitch = rad(part[6] or 0),
				roll = rad(part[7] or 0),
				toy = true,
				scale = scale,
				wide = if Sizes[recipe] then max(Sizes[recipe][1], Sizes[recipe][3]) * scale else row.wide,
				tall = if Sizes[recipe] then Sizes[recipe][2] * scale else row.tall,
				foot = 0,
				far = row.far,
				colour = part.colour
					and Color3.fromRGB(part.colour // 65536, part.colour // 256 % 256, part.colour % 256),
			}
			table.insert(row.parts, own)
			table.insert(all, own)
			if row.on then
				table.insert(row.on.parts, own)
			end
		end
	end
	local beds = Spots.of(id, "bed")
	local function keep(row: any, n: number)
		last = row
		for _, bed in beds do -- a ranch may lie down there any time
			if
				not row.up
				and max(abs(row.x - bed.x), abs(row.z - bed.z)) < Lands.BED / 2 + min(row.wide * 0.3, 20)
			then
				row.none = true
				table.insert(gone, row)
				return
			end
		end
		if row.natural then
			row.key = "t_" .. id .. "_" .. n
			row.n = n
			keyed[n] = row
			natural[row.recipe] = natural[row.recipe] or row.natural
		end
		table.insert(all, row)
		whole(row)
	end
	local function number(o: any): number
		if o.natural then
			count += 1
		end
		return count
	end

	local said: { [string]: number } = {}
	-- What has a place comes first; what is strewn looks for room between it.
	local rows, strewn = {}, {}
	for _, words in Words.rows(text) do
		table.insert(if words[1] == "strew" then strewn else rows, words)
	end
	table.move(strewn, 1, #strewn, #rows + 1, rows)
	for _, words in rows do
		local verb, name = words[1], words[2]
		-- What falls where depends on the words of the row alone, never on its number: so another row can come and go without
		-- everything else in the land moving.
		local own = table.concat(words, " ")
		said[own] = (said[own] or 0) + 1
		local seed = Rng.seed("things", id, own, said[own])
		local rng = Rng.new(seed)
		rest()
		if verb == "at" then
			local x, z = point(words[3])
			local o = options(words, 4)
			keep(add(name, x, z, rad(o.turn or 0), o, rng:Float(o.low, o.high)), number(o))
		elseif verb == "free" then
			local x, z = point(name)
			table.insert(bare[id], { x, z, words[3] })
		elseif verb == "on" then
			local dx, dy, dz = point(words[3])
			local o = options(words, 4)
			o.natural = nil
			local mine = full(name)
			local twice = false
			for _, part in last.parts or {} do
				twice = twice or (part.recipe == mine and string.find(name, "^decor_") ~= nil)
			end
			if twice then
				continue
			end
			local under = if last.on then last.on else last
			if under.none then
				continue
			end
			local row = add(name, 0, 0, rad(o.turn or 0), o, o.low * under.scale)
			row.on, row.dx, row.dy, row.dz = under, dx, dy, dz
			row.x, row.z, row.far = under.x, under.z, under.far
			under.parts = under.parts or {}
			table.insert(under.parts, row)
			table.insert(all, row)
			whole(row)
		elseif verb == "ring" then
			local many, r = words[3], words[5]
			local x, z = point(words[4])
			local o = options(words, 6)
			local from, to = o.from or 0, o.to or 360
			for i = 0, many - 1 do
				local a = rad(from + (to - from) * i / (if to - from >= 360 then many else max(many - 1, 1)))
				local px, pz = x + cos(a) * r, z + sin(a) * r
				-- front = +z turned by r around y is (sin r, cos r)
				local turn = if o["in"]
					then atan2(-cos(a), -sin(a))
					elseif o.out then atan2(cos(a), sin(a))
					else rad(o.turn or 0)
				keep(add(name, px, pz, turn, o, rng:Float(o.low, o.high)), number(o))
			end
		elseif verb == "line" then
			local every, points, i = words[3], {}, 4
			while type(words[i]) == "string" and string.find(words[i], "^%-?[%d%.]+,") do
				local x, z = point(words[i])
				table.insert(points, { x, z })
				i += 1
			end
			local o = options(words, i)
			local left = every / 2
			for k = 1, #points - 1 do
				local a, b = points[k], points[k + 1]
				local dx, dz = b[1] - a[1], b[2] - a[2]
				local long = sqrt(dx * dx + dz * dz)
				while left <= long do
					local t = left / long
					local turn = atan2(-dz, dx) + rad(o.turn or 0)
					keep(
						add(name, a[1] + dx * t, a[2] + dz * t, turn, o, rng:Float(o.low, o.high)),
						number(o)
					)
					left += every
				end
				left -= long
			end
		elseif verb == "strew" then
			local names = string.split(name, ",")
			local many, r = words[3], words[5]
			local x, z = point(words[4])
			local o = options(words, 6)
			for i = 1, many do
				local own = Rng.new(Rng.seed(seed, i))
				local pick = names[own:Int(1, #names)]
				local n = number(o)
				local scale, turn = own:Float(o.low, o.high), own:Float(0, 2 * math.pi)
				for _ = 1, TRIES do
					local a, far = own:Float(0, 2 * math.pi), sqrt(own:Next()) * r
					local row = add(pick, x + cos(a) * far, z + sin(a) * far, turn, o, scale)
					local room = min(row.wide * 0.4, 30)
					if Things.free(id, row.x, row.z, room, all) then
						keep(row, n)
						break
					end
				end
			end
		else
			error("Things: what is " .. tostring(verb))
		end
	end
	return { all = all, keyed = keyed, gone = gone }
end

-- Is there room for something so wide: dry, level, beside the roads, away from the places that mean something?
function Things.free(id: string, x: number, z: number, room: number, others: { any }?): boolean
	local home = Lands.ById[id]
	if max(abs(x - home.x), abs(z - home.z)) > EDGE - room or Spots.near(id, x, z, room) then
		return false
	end
	for _, d in { { 0, 0 }, { room + 4, 0 }, { -room - 4, 0 }, { 0, room + 4 }, { 0, -room - 4 } } do
		local h, road = Ground.Fine(x + d[1], z + d[2])
		-- Other tops (a Hill asleep) are registered when their systems start, on each side in its own moment: they keep strewn
		-- things away through their spots, or server and client would number them differently.
		if h < 1.5 or road > 0 or (id == "toon" and Dog.lying(x + d[1], z + d[2])) then
			return false
		end
	end
	if Ground.Slope(x, z) > 0.6 then
		return false
	end
	for _, one in bare[id] or {} do
		if (home.x + one[1] - x) ^ 2 + (home.z + one[2] - z) ^ 2 < (one[3] + room) ^ 2 then
			return false
		end
	end
	for _, other in others or {} do
		local apart = room + min(other.wide * 0.4, 40)
		if not other.on and (other.x - x) ^ 2 + (other.z - z) ^ 2 < apart * apart then
			return false
		end
	end
	return true
end

local function nothing() end

local FOLDED = { all = {}, keyed = {}, gone = {} } -- a land that is not open yet (shared/Fold)

local function get(id: string, rest: (() -> ())?): any
	if not Lands.open(id) then
		return FOLDED
	end
	if not made[id] then
		if rest then -- most of the time goes into the ground under it: square by square
			local home = Lands.ById[id]
			for x = home.x - EDGE, home.x + EDGE, 32 do
				Ground.Floor(x, home.z)
				for z = home.z - EDGE, home.z + EDGE, 64 do
					Ground.Floor(x, z)
					rest()
				end
			end
		end
		local new = build(id, rest or nothing)
		made[id] = made[id] or new -- somebody who could not wait was faster: there is only one list
	end
	return made[id]
end

-- With rest it is read a little at a time (the client, while one walks); without, at once.
function Things.of(id: string, rest: (() -> ())?): { any }
	return get(id, rest).all
end

-- What the rows have on the bed of a walking ranch, and what is therefore not there.
function Things.gone(id: string): { any }
	return get(id).gone
end

function Things.keyed(id: string): { [number]: any }
	return get(id).keyed
end

-- land, recipe, x, z, height of its origin, turn, scale, how it lives
local GIANTS: { { any } } = {
	{ "plush", "plush/elephant", -2290, 190, -70, 90, 13, { breathe = 0.015 } },
	{ "plush", "plush/yarn", -2250, -430, 40, 30, 20 },
	{ "plush", "plush/needle", -2275, -400, 60, 0, 1.7 },
	{ "plush", "plush/bunny", -2260, 720, -60, 110, 11, { breathe = 0.02 } },
	{ "jelly", "jelly/bear_glad", -250, 2330, 30, 180, 4.6, { bob = 4 } },
	{ "jelly", "jelly/duck", 330, 2290, -12, 215, 5, { bob = 3 } },
}

-- The hem of the lands that are not open yet (shared/Fold): stitches along the first roll, at each gate a needle as tall as a house with
-- its thread, whose loop lies before the gate, a button that holds the cloth down; behind it the cloud, and somebody who looks out of it.
local THREAD = {
	painted = Color3.fromRGB(255, 111, 168),
	fluff = Color3.fromRGB(104, 172, 246),
	clay = Color3.fromRGB(255, 240, 216),
	foil = Color3.fromRGB(255, 92, 200),
	film = Color3.fromRGB(240, 72, 62),
	moon = Color3.fromRGB(255, 219, 106),
}
-- At a seam: along it, studs behind it, height of its foot.
local PEEKS: { [string]: { { any } } } = {
	toon_painted = { { "painted/rabbit_sketch", -250, 232, 48 }, { "painted/owl_sketch", 330, 210, 52 } },
	fluff_toon = { { "fluff/llama_curlers", 270, 236, 20 } },
	foil_plush = { { "foil/wheel", -210, 260, -6 } },
	plush_clay = { { "clay/hand", 190, 250, -30 } },
	clay_jelly = { { "clay/mound_3", -200, 250, 0 } },
	jelly_film = { { "film/house_clock", -230, 236, 62 } },
}
-- Heights out of Ground.Fine, not Floor: that one works out a whole square of 128 studs for one of them, in lands nobody has been to.
local function hem(add: (...any) -> (), list: { any }, rest: () -> ())
	local function up(y: number, flat: boolean?)
		local row = list[#list]
		row.up, row.far, row.flat = y, true, flat
		return row
	end
	for _, seam in Lands.SEAMS do
		local a, b = Lands.open(seam.a), Lands.open(seam.b)
		if a == b then
			continue
		end
		local shut = if a then seam.b else seam.a
		local out = if a then 1 else -1 -- the way into the cloud: south or east, or back
		local ox, oz = if seam.along == "z" then out else 0, if seam.along == "x" then out else 0
		local r = math.atan2(-ox, -oz) -- fronts look at the open land
		local rx, rz = cos(r), -sin(r) -- and this is their right
		local function put(
			recipe: string,
			along: number,
			deep: number,
			turn: number,
			wide: number,
			tall: number,
			scale: number
		)
			add(
				recipe,
				shut,
				seam.x + ox * deep + rx * along,
				seam.z + oz * deep + rz * along,
				r + turn,
				wide,
				tall,
				scale
			)
		end
		for along = -616, 616, 44 do
			if along == 44 or along == 88 then
				continue -- the needle
			end
			rest()
			local best, deep = -1, Fold.CREST
			for d = Fold.CREST - 12, Fold.CREST + 12, 3 do
				local h = Ground.Fine(seam.x + ox * d + rx * along, seam.z + oz * d + rz * along)
				if h > best then
					best, deep = h, d
				end
			end
			put("toon/fold_stitch", along, deep, 0.24 * math.noise(along / 30, seam.x, seam.z), 26, 5, 1.1)
			list[#list].up, list[#list].colour = best + 0.4, THREAD[shut]
		end
		local crest = Fold.BASE + Fold.TOP
		put("toon/fold_needle", 66, Fold.CREST, 0, 20, 90, 1)
		up(crest)
		put("toon/fold_thread", 66, Fold.CREST, 0, 90, 100, 1)
		up(crest).colour = THREAD[shut]
		put("toon/button", -76, Fold.CREST - 20, 0, 46, 12, 0.9)
		up(Fold.BASE + Fold.TOP * 0.72).pitch = rad(48)
		for _, one in PEEKS[seam.id] or {} do
			local size = Sizes[one[1]]
			put(one[1], one[2], one[3], 0, max(size[1], size[3]), size[2], 1)
			up(one[4])
		end
	end
	-- Balls of cloud over the whole of it, small ones at the hem, where one sees them from near.
	local n = 0
	for _, land in Lands.List do
		for i = 0, if Lands.open(land.id) then -1 else 99 do
			local rng = Rng.new(Rng.seed("fold cloud", land.id, i))
			local x = land.x + ((i % 10 + rng:Float(0.1, 0.9)) / 10 - 0.5) * Lands.SIDE
			local z = land.z + ((i // 10 + rng:Float(0.1, 0.9)) / 10 - 0.5) * Lands.SIDE
			local d = Fold.depth(x, z)
			if d < Fold.CLOUD + 26 or d > 420 and i % 3 > 0 then
				continue
			end
			n += 1
			local scale = if d > 420 then rng:Float(18, 26) else rng:Float(9, 15)
			add("toon/cloud_far_" .. n % 2 + 1, land.id, x, z, rng:Float(0, 6.28), 10, 4, scale)
			up(Fold.BASE + rng:Float(26, 44), true)
		end
	end
end

-- What holds the lands together (Kit/seam): the thread over every seam, except where a road crosses, a button at the four
-- corners inside the map, and the clouds around it. Rows as above, without a key; `land` is the one north or west of it.
local sewn: { [string]: { any } } = {} -- by the lands that are open
function Things.seams(given: (() -> ())?): { any }
	local rest = given or function() end
	local open = ""
	for _, land in Lands.List do
		open ..= if Lands.open(land.id) then land.id else "-"
	end
	if sewn[open] then
		return sewn[open]
	end
	local list = {}
	local function add(
		recipe: string,
		land: string,
		x: number,
		z: number,
		turn: number,
		wide: number,
		tall: number,
		scale: number
	)
		local row = {
			key = false,
			natural = false,
			recipe = recipe,
			land = land,
			x = x,
			z = z,
			r = turn,
			scale = scale,
		}
		row.wide, row.tall, row.foot, row.up = wide * scale, tall * scale, 0, (Ground.Fine(x, z))
		rest()
		table.insert(list, row)
	end
	for _, seam in Lands.SEAMS do
		if not (Lands.open(seam.a) and Lands.open(seam.b)) then
			continue
		end
		local n = 0
		for along = -EVERY * 28, EVERY * 28, EVERY do
			n += 1
			rest()
			local x = seam.x + (if seam.along == "x" then along else 0)
			local z = seam.z + (if seam.along == "z" then along else 0)
			local clear = true
			for d = -10, 10, 5 do
				local px, pz =
					x + (if seam.along == "x" then d else 0), z + (if seam.along == "z" then d else 0)
				local _, road = Ground.Fine(px, pz)
				clear = clear and road < 0.1 and not Ground.Patch(px, pz)
			end
			if clear then
				-- a zigzag, as one sews by hand: not two alike
				local lean = (if n % 2 == 0 then 1 else -1) * (0.3 + 0.1 * math.noise(x / 60, z / 60, 0.5))
				add(
					"toon/stitch",
					seam.a,
					x,
					z,
					(if seam.along == "x" then math.pi / 2 else 0) + lean,
					34,
					7,
					1.02
				)
			end
		end
		for _, patch in Seam.patches(seam) do
			rest()
			Seam.hems(patch, 12, function(x, z, turn)
				local h, road = Ground.Fine(x, z)
				if road < 0.1 and h > 1 then
					add(
						"toon/patch_stitch",
						seam.a,
						x,
						z,
						turn + 0.3 * math.noise(x / 9, z / 9, 2.5),
						10,
						3,
						1
					)
				end
			end)
		end
		for _, one in Seam.lost(seam) do
			local size = Sizes[one.recipe]
			add(one.recipe, seam.a, one.x, one.z, one.turn, max(size[1], size[3]), size[2], one.scale)
			local row = list[#list]
			row.up += one.up
			row.pitch = one.pitch
		end
	end
	for _, x in { -Lands.SIDE / 2, Lands.SIDE / 2 } do
		for _, z in { -Lands.SIDE / 2, Lands.SIDE / 2 } do
			add("toon/button", Ground.At(x - 1, z - 1), x, z, 0.4, 46, 12, 1)
		end
	end
	-- A bath at every place for one (content/lands), as soon as the land of its stuff has the recipe. At an open gate the neighbour
	-- leaks: that one is half as large.
	for _, land in Lands.List do
		for _, spot in if Lands.open(land.id) then Spots.of(land.id, "bath") else {} do
			local stuff = Stuffs.ById[spot.id]
			local of = if stuff then stuff.land else land.id
			local size, scale = Sizes[of .. "/bath"], if of == land.id then 1 else 0.5
			if size then
				-- Its front looks to the road beside it, else to the middle of the land.
				local ax, az, most = land.x - spot.x, land.z - spot.z, 0.3
				for i = 0, 7 do
					local dx, dz = sin(i * math.pi / 4), cos(i * math.pi / 4)
					local road = Ground.Road(spot.x + dx * (spot.r + 8), spot.z + dz * (spot.r + 8))
					if road > most then
						ax, az, most = dx, dz, road
					end
				end
				add(
					of .. "/bath",
					land.id,
					spot.x,
					spot.z,
					atan2(ax, az),
					size[1] * scale,
					size[2] * scale,
					scale
				)
			end
		end
	end
	hem(add, list, rest)
	-- Below the hanging edge lie the clouds one looks over from a hill: a ring of them, two deep.
	local count = 40
	for i = 0, count * 2 - 1 do
		local outer = i >= count
		local side = i % 4
		local along = ((i % count) // 4 + 0.5) / (count / 4) * 2 - 1
		local rng = Rng.new(Rng.seed("cloud", i))
		local off = Lands.HALF + (if outer then 420 else 130) + rng:Float(0, 90)
		local at = (along + rng:Float(-0.06, 0.06)) * (Lands.HALF + (if outer then 480 else 160))
		local x = if side == 0 then at elseif side == 1 then off elseif side == 2 then -at else -off
		local z = if side == 0 then -off elseif side == 1 then at elseif side == 2 then off else -at
		local scale = rng:Float(24, 40) * (if outer then 1.5 else 1)
		if not Lands.open(Ground.At(x, z)) then -- the land itself is a cloud
			continue
		end
		add("toon/cloud_far_" .. i % 2 + 1, "toon", x, z, rng:Float(0, 6.28), 10, 4, scale)
		local row = list[#list]
		row.up, row.far, row.flat = rng:Float(-130, -60) - (if outer then 70 else 0), true, true
	end
	-- Where the map ends stand giants in the clouds and in the sea and look in: else that horizon would be bare.
	for _, one in GIANTS do
		local size = Sizes[one[2]]
		if Lands.open(one[1]) then
			add(one[2], one[1], one[3], one[4], rad(one[6]), max(size[1], size[3]), size[2], one[7])
			local row = list[#list]
			row.up, row.far, row.flat, row.live = one[5], true, true, one[8]
		end
	end
	-- And a few high over the lands, where a leap goes through them.
	for i = 1, 18 do
		local rng = Rng.new(Rng.seed("high cloud", i))
		local a, far = i * 2.4, Lands.HALF * 0.95 * math.sqrt((i - 0.5) / 18)
		add(
			"toon/cloud_far_" .. i % 2 + 1,
			"toon",
			math.cos(a) * far,
			math.sin(a) * far,
			rng:Float(0, 6.28),
			10,
			4,
			rng:Float(9, 19)
		)
		local row = list[#list]
		row.up, row.far, row.flat, row.from = rng:Float(330, 460), true, true, 170 -- from below one would only see their shade
	end
	sewn[open] = list
	return list
end

local given: { any }?
function Things.presents(): { any }
	if given then
		return given
	end
	local list, kinds = {}, require(script.Parent.Rows.homes) :: any
	for n, site in Lands.SITES do
		-- Its gate looks to the dog: +z of the rows points there.
		local turn = if abs(site.x) > abs(site.z)
			then (if site.x > 0 then -90 else 90)
			else (if site.z > 0 then 180 else 0)
		local c, s = cos(rad(turn)), sin(rad(turn))
		local text, instead = {}, 0
		local side = (n - 1) // #kinds
		for _, words in Words.rows(kinds[(n - 1) % #kinds + 1]) do
			if words[1] == "or" then
				instead += 1
				if instead == side then
					text[#text] = string.gsub(text[#text], "^at %S+", "at " .. words[2])
				end
				continue
			elseif words[1] == "at" then
				local x, z = point(words[3])
				words[3] = string.format("%.2f,%.2f", site.x + x * c + z * s, site.z - x * s + z * c)
				local turned = false
				for i = 4, #words do
					local own = string.match(tostring(words[i]), "^turn(%-?[%d%.]+)$")
					if own then
						words[i], turned = "turn" .. tonumber(own) :: number + turn, true
					end
				end
				if not turned then
					table.insert(words, "turn" .. turn)
				end
			end
			for i, word in words do
				words[i] = tostring(word)
			end
			table.insert(text, table.concat(words, " "))
		end
		for _, row in build("toon", nothing, table.concat(text, "\n")).all do
			row.site = site.id
			table.insert(list, row)
		end
	end
	given = list
	return list
end

-- The same as a plain list, in the order of the numbers.
function Things.list(id: string): { any }
	local list = {}
	for _, row in get(id).all do
		if row.key then
			table.insert(list, row)
		end
	end
	return list
end

function Things.get(key: string): any
	local id, n = string.match(key, "^t_(%l+)_(%d+)$")
	-- "t_toon_07" is not another toy than "t_toon_7": whoever says so gets nothing
	return if id
			and Lands.ById[id]
			and tostring(tonumber(n)) == n
		then get(id).keyed[tonumber(n) :: number]
		else nil
end

function Things.near(x: number, z: number, reach: number): { any }
	local list = {}
	for _, land in Lands.List do
		if max(abs(land.x - x), abs(land.z - z)) < Lands.SIDE / 2 + reach then
			for _, row in get(land.id).keyed do
				if (row.x - x) ^ 2 + (row.z - z) ^ 2 <= reach * reach then
					table.insert(list, row)
				end
			end
		end
	end
	return list
end

function Things.natural(recipe: string): number?
	local id = string.match(recipe, "^[^/]+")
	if id and Lands.ById[id] then
		get(id)
	end
	return natural[recipe]
end

function Things.place(row: any, factor: number?): CFrame
	local f = factor or 1
	if row.on then
		local s = row.on.scale * f
		return Things.place(row.on, f)
			* CFrame.new(row.dx * s, row.dy * s, row.dz * s)
			* (
				if row.toy
					then CFrame.fromEulerAnglesYXZ(row.pitch, row.r, row.roll)
					else CFrame.Angles(row.pitch or 0, row.r, row.roll or 0)
			)
	end
	local tall, wide, foot = row.tall * f, row.wide * f, row.foot * f
	local y
	if row.up then
		y = row.up
	elseif row.float then
		y = -foot - 0.25 * min(tall, 4)
	else
		-- On a slope it stands on the lowest corner of its foot, a hand deep in the grass.
		local x, z, r = row.x, row.z, clamp(wide * 0.3, 0.5, 24)
		local h = Ground.Height(x, z)
		local low = min(
			h,
			Ground.Height(x + r, z),
			Ground.Height(x - r, z),
			Ground.Height(x, z + r),
			Ground.Height(x, z - r)
		)
		y = max(low, h - tall * 0.12) - foot + (row.y or 0) * f - min(0.15 + tall * 0.006, 0.8)
	end
	local at = CFrame.new(row.x, y, row.z) * CFrame.Angles(0, row.r, 0)
	return if row.pitch or row.roll then at * CFrame.Angles(row.pitch or 0, 0, row.roll or 0) else at
end

return Things
