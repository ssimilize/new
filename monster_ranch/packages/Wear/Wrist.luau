--!native
--!optimize 2
--[[
	Wrist: which colours her hand and her sleeve have. Where one sees only her hands (she holds a kitten, seen with her own eyes),
	they are to be hers: her skin or her gloves, and the sleeve of what she wears.

		Wrist.see(w, shape, options)          what w:Put calls for everything she puts on, before it is painted
		Wrist.of(w) -> { hand, sleeve, trim?, skin, hair }       0xRRGGBB: what most of it shows. Without a sleeve it is her skin;
		                                      trim: the other colour of a sleeve, if it has one that is seen (a hem, stripes)

	A thing counts by its area: a ring or a hoop does not make a glove. What a fabric makes of a colour nobody knows here.
]]

local Figure = require(script.Parent.Figure)
local Seat = require(script.Parent.Seat)

local Wrist = {}

local min, max = math.min, math.max
local UNDO = Figure.bind("rightshoulder"):Inverse()
local M = Figure.M
local END = -(M.upper + M.fore) -- the wrist, down her arm from the shoulder
-- { from, to } down her arm
local PLACES = { hand = { END - M.hand - 0.12, END - 0.1 }, sleeve = { END + 0.06, END + 0.4 } }
local BOTTOM, TOP = PLACES.hand[1], PLACES.sleeve[2]
local WIDE = 0.62 -- so far beside the arm: a wide sleeve, but not her hip
local MOST = 0.5 -- of the skin there: from then on what she wears counts and not the skin

local function add(book: any, colour: number, area: number)
	-- Shades of one colour are one colour: what most of them show.
	local key = colour // 0x200000 * 64 + colour // 0x2000 % 8 * 8 + colour // 0x20 % 8
	local row = book[key]
	if not row then
		row = { 0, 0, 0, 0 }
		book[key] = row
	end
	row[1] += area
	row[2] += area * (colour // 65536)
	row[3] += area * (colour // 256 % 256)
	row[4] += area * (colour % 256)
end

function Wrist.see(w: any, shape: any, options: any)
	local on = options.on
	if w.far or options.side == -1 or type(on) == "string" and string.find(on, "^left") or on == "leg" then
		return
	end
	local place = options.at or CFrame.identity
	if on == nil then
		place = UNDO
	elseif on ~= "arm" then
		if not Figure.INDEX[on] then
			return
		end
		place = UNDO * Figure.bind(on) * place
	end
	local f, sx, sy, sz = shape.f, shape.x, shape.y, shape.z
	local px, py, pz, a, b, c, d, e, g, h, i, j = place:GetComponents()
	local seen = w.wrist
	for t = 1, #f, 3 do
		local n, m, o = f[t], f[t + 1], f[t + 2]
		local x, y, z = sx[n], sy[n], sz[n]
		local beside, before = px + a * x + b * y + c * z, pz + h * x + i * y + j * z
		if beside * beside + before * before > WIDE * WIDE then
			continue
		end
		local one = py + d * x + e * y + g * z
		local two = py + d * sx[m] + e * sy[m] + g * sz[m]
		local three = py + d * sx[o] + e * sy[o] + g * sz[o]
		local low, high = min(one, two, three), max(one, two, three)
		if high < BOTTOM or low > TOP then
			continue
		end
		local area, nx, ny, nz = nil :: number?, 0, 0, 0
		for name, place in PLACES do
			-- So much of it lies there: a sleeve may be two rings and nothing between them.
			local share = if high - low < 1e-6
				then (if low >= place[1] and low <= place[2] then 1 else 0)
				else (min(high, place[2]) - max(low, place[1])) / (high - low)
			if share <= 0 then
				continue
			end
			if not area then
				local ux, uy, uz = sx[m] - x, sy[m] - y, sz[m] - z
				local vx, vy, vz = sx[o] - x, sy[o] - y, sz[o] - z
				nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
				local long = math.sqrt(nx * nx + ny * ny + nz * nz)
				if long < 1e-9 then
					break
				end
				area, nx, ny, nz = long, nx / long, ny / long, nz / long
			end
			-- Asked at the corner that lies nearest to that place.
			local mid = (place[1] + place[2]) / 2
			local p, q, u = math.abs(one - mid), math.abs(two - mid), math.abs(three - mid)
			local corner = if p <= q and p <= u then t elseif q <= u then t + 1 else t + 2
			local colour = Seat.colour(shape, options.base, corner, nx, ny, nz)
			if not seen then
				seen = { hand = { worn = {}, bare = {} }, sleeve = { worn = {}, bare = {} } }
				w.wrist = seen
			end
			add(seen[name][if w.piece then "worn" else "bare"], colour, area :: number * share)
		end
	end
end

local function plain(row: any): number
	local n = row[1]
	return math.round(row[2] / n) * 65536 + math.round(row[3] / n) * 256 + math.round(row[4] / n)
end

local function apart(a: number, b: number): number
	return math.abs(a // 65536 - b // 65536)
		+ math.abs(a // 256 % 256 - b // 256 % 256)
		+ math.abs(a % 256 - b % 256)
end

local LEAST, OTHER = 0.1, 90 -- so much of a sleeve is its other colour, and so different it is
-- What most of it shows, how much there is at all, and the other colour.
local function most(book: any): (number?, number, number?)
	local best, all = nil :: any, 0
	for _, row in book do
		all += row[1]
		if not best or row[1] > best[1] then
			best = row
		end
	end
	if not best then
		return nil, 0
	end
	local colour, second, much = plain(best), nil, all * LEAST
	for _, row in book do
		if row[1] > much and apart(plain(row), colour) > OTHER then
			second, much = plain(row), row[1]
		end
	end
	return colour, all, second
end

function Wrist.of(w: any): any
	local out = {}
	for name in PLACES do
		local both = w.wrist and w.wrist[name]
		local colour, trim = nil, nil
		if both then
			local worn, much, other = most(both.worn)
			local bare, skin = most(both.bare)
			local dressed = worn ~= nil and much > skin * MOST
			colour, trim = if dressed then worn else bare, if dressed then other else nil
		end
		out[name] = colour or w.colours.skin
		if name == "sleeve" then
			out.trim = trim
		end
	end
	out.skin, out.hair = w.colours.skin, w.colours.hair
	return out
end

return Wrist
