--!native
--!optimize 2
--[[
	Wrist: which colours her hand and her sleeve have. Where one sees only her hands (she holds a kitten, seen with her own eyes),
	they are to be hers: her skin or her gloves, and the sleeve of what she wears.

		Wrist.see(w, shape, options)          what w:Put calls for everything she puts on, before it is painted
		Wrist.of(w) -> { hand, sleeve }       0xRRGGBB: what most of it shows. Without a sleeve it is her skin

	A thing counts by its area: a ring or a hoop does not make a glove. What a fabric makes of a colour nobody knows here.
]]

local Figure = require(script.Parent.Figure)
local Seat = require(script.Parent.Seat)

local Wrist = {}

local UNDO = Figure.bind("rightshoulder"):Inverse()
local M = Figure.M
local END = -(M.upper + M.fore) -- the wrist, down her arm from the shoulder
-- { from, to } down her arm
local PLACES = { hand = { END - M.hand - 0.12, END - 0.1 }, sleeve = { END + 0.06, END + 0.4 } }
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
	local low, high = PLACES.hand[1], PLACES.sleeve[2]
	local seen = w.wrist
	for t = 1, #f, 3 do
		local n = f[t]
		local x, y, z = sx[n], sy[n], sz[n]
		local down = py + d * x + e * y + g * z
		if down < low or down > high then
			continue
		end
		local beside, before = px + a * x + b * y + c * z, pz + h * x + i * y + j * z
		if beside * beside + before * before > WIDE * WIDE then
			continue
		end
		local name = if down < PLACES.hand[2] then "hand" elseif down > PLACES.sleeve[1] then "sleeve" else nil
		if not name then
			continue
		end
		local m, o = f[t + 1], f[t + 2]
		local ux, uy, uz = sx[m] - x, sy[m] - y, sz[m] - z
		local vx, vy, vz = sx[o] - x, sy[o] - y, sz[o] - z
		local nx, ny, nz = uy * vz - uz * vy, uz * vx - ux * vz, ux * vy - uy * vx
		local area = math.sqrt(nx * nx + ny * ny + nz * nz)
		if area < 1e-9 then
			continue
		end
		local colour = Seat.colour(shape, options.base, t, nx / area, ny / area, nz / area)
		if not seen then
			seen = { hand = { worn = {}, bare = {} }, sleeve = { worn = {}, bare = {} } }
			w.wrist = seen
		end
		add(seen[name][if w.piece then "worn" else "bare"], colour, area)
	end
end

local function most(book: any): (number?, number)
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
	local n = best[1]
	return math.round(best[2] / n) * 65536 + math.round(best[3] / n) * 256 + math.round(best[4] / n), all
end

function Wrist.of(w: any): any
	local out = {}
	for name in PLACES do
		local both = w.wrist and w.wrist[name]
		local colour = nil
		if both then
			local worn, much = most(both.worn)
			local bare, skin = most(both.bare)
			colour = if worn and much > skin * MOST then worn else bare
		end
		out[name] = colour or w.colours.skin
	end
	return out
end

return Wrist
