--!native
--!optimize 2
--[[
	Head: the line of the drawings (art/hero/sets). A round crown; sides nearly flat from the temple to the cheek; a jaw
	with soft corners and a chin that is nearly flat; ears that stand out and show their inside. In front the painted face
	(Face.luau).

		Head.field                in the space of the bind pose: hats, hair and masks are grown from it
		Head.near(x, y, z)        the same, from the middle of the head
		Head.front(x, y) -> z?    where its front is
		Head.make(w, look)        puts it on: skin with the face's picture, without what `w:Cover` hides; ears unless
		                          look.ears = false
]]

local Cut = require(script.Parent.Cut)
local Face = require(script.Parent.Face)
local Field = require(script.Parent.Field)
local Figure = require(script.Parent.Figure)
local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Head = {}
local M = Figure.M
local HX, HY, HZ = M.head.X, M.head.Y, M.head.Z
local smax, smin = Field.smax, Field.smin
local abs, clamp, max, min, sqrt = math.abs, math.clamp, math.max, math.min, math.sqrt

local SIDE = 0.93 -- from the middle of the head to its flat side

local skull = Field.egg(0, 0.12, 0.03, 1.03, 0.88, 0.97)
local back = Field.egg(0, -0.31, 0.04, 0.8, 0.56, 0.72) -- behind the jaw, above the neck
local ball = Field.join(0.42, skull, back)
-- The jaw. 2.47 is how square it is from the front (2 an egg, 3.4 a brick), 4.14 from above.
local bone = Field.block(0, -0.21, -0.283, 0.91, 0.77, 0.606, 2.47, 4.14)
local function near(x: number, y: number, z: number): number
	local far = ball(x, y, z)
	if y < 0.7 then
		-- Below the mouth the jaw runs in towards the chin; its under side rises towards the neck.
		local thin = 1 - 0.1 * clamp((-0.3 - y) / 0.65, 0, 1.2)
		far = smin(far, bone(x / thin, y - 0.12 * max(z + 0.75, 0), z), 0.12)
	end
	-- The sides swell a little: quite flat they would look like a box. Their edge is soft at the temple, firm at the cheek.
	local side = abs(x) - SIDE + 0.05 * (y + 0.15) ^ 2 + 0.05 * z * z - 0.03 * y
	far = smax(far, side, clamp(0.11 + 0.16 * y, 0.08, 0.2))
	-- The face is flatter than a ball too: eyes on it stay whole from every side.
	return smax(far, -z - 0.93 + 0.05 * y * y + 0.1 * x * x, 0.22)
end
Head.near = near
Head.field = function(x: number, y: number, z: number): number
	return near(x - HX, y - HY, z - HZ)
end

local CELL = 0.155
local SEAM = -0.25 -- in front of this the face is a picture

-- Where the head turns away from the light: the under side of chin and jaw. Above them all looks into the light.
local LIGHT = Vector3.new(0.3, 0.85, -0.42).Unit
local LX, LY, LZ = LIGHT.X, LIGHT.Y, LIGHT.Z
local function jaw(x: number, y: number, z: number): number
	x, y, z = x - HX, y - HY, z - HZ
	if y > -0.2 then
		return -0.2 - y
	end
	local a = near(x + 0.03, y, z) - near(x - 0.03, y, z)
	local b = near(x, y + 0.03, z) - near(x, y - 0.03, z)
	local c = near(x, y, z + 0.03) - near(x, y, z - 0.03)
	local lit = (a * LX + b * LY + c * LZ) / max(sqrt(a * a + b * b + c * c), 1e-6)
	return min(-lit - 0.5, -0.2 - y)
end

-- Where the front of the head is, seen from before: z for a place in the picture, or nil beside the head.
function Head.front(x: number, y: number): number?
	local z = -1.2
	for _ = 1, 14 do
		local far = near(x, y, z)
		if far < 0.004 then
			return z
		end
		z += far * 0.9
		if z > 0 then
			return nil
		end
	end
	return if near(x, y, z) < 0.03 then z else nil
end

local function ear(w: Any, skin: number)
	-- A flat shell with a hollow, on the head with its front edge; its back edge stands out, so one sees into it from
	-- before.
	local shell = Field.egg(0, 0, 0, 0.085, 0.265, 0.19)
	local hollow = Field.egg(0.09, 0.01, -0.03, 0.03, 0.2, 0.14) -- flat: ink inside a deep one shows as splinters
	local root = Field.egg(-0.06, 0, -0.118, 0.12, 0.172, 0.155)
	local form = Field.cut(0.03, Field.join(0.06, shell, root), hollow)
	local place = CFrame.new(HX + SIDE + 0.08, HY - 0.3, HZ + 0.02)
		* CFrame.Angles(0, math.rad(42), math.rad(-9))
	local from, to = SIDE - 0.2, SIDE + 0.4
	for side = -1, 1, 2 do
		local field = Field.put(form, place)
		if side < 0 then
			field = Field.flip(field)
		end
		local shape = w.Skin.over(field, {
			if side > 0 then from else -to,
			HY - 0.72,
			HZ - 0.34,
			if side > 0 then to else -from,
			HY + 0.12,
			HZ + 0.36,
		}, 0.095, { colour = skin, net = if w.far then nil else 0.74, rim = 1 })
		if not w.far then
			-- Its inside in the shade, with a fold: a bare ring looks unfinished under short hair.
			local inner =
				Field.put(shell, place * CFrame.new(0.03, 0.012, -0.012) * CFrame.Angles(math.rad(6), 0, 0))
			if side < 0 then
				inner = Field.flip(inner)
			end
			local function bowl(x: number, y: number, z: number): number
				return if abs(x) > HX + SIDE - 0.05 then -inner(x, y, z) - 0.036 else -1
			end
			w.Cut.split(shape, bowl, w.Cut.skin(skin))
			w.Cut.line(shape, bowl, 0.012, w.Cut.skin(w.Cut.skin(skin)))
		end
		w:Put(shape, { finish = "skin", bind = "neck", line = 0.026, name = "ear", tones = false })
	end
end

function Head.make(w: Any, look: Any?)
	look = look or {}
	local skin = w.colours.skin
	local covers = w.covers
	local head = w.Skin.over(Head.field, { -1.12, HY - 1.02, -1.05, 1.12, HY + 1.05, 1.05 }, CELL, {
		net = if w.far then nil else 1, -- frozen
		colour = skin,
		keep = function(x, y, z)
			for _, cover in covers do
				if cover(x, y, z) < -0.03 then
					return false
				end
			end
			return true
		end,
	})
	local shadow = w.hairShadow
	w:Put(head, {
		name = "head",
		mesh = "face",
		finish = "skin",
		bind = "neck",
		over = skin,
		tones = false,
		after = function(shape: Any)
			-- Two shapes of shade and no more: a crescent under chin and jaw, and what the hair throws. In front the
			-- second one is in the picture; from the seam on it is cut here.
			local function tint(_, _, _, _, _, _, colour: number): number
				return Cut.skin(colour)
			end
			Cut.fine(shape, jaw, 0.08)
			Cut.split(shape, jaw, tint)
			if shadow then
				local function line(x: number, y: number, z: number): number
					return -shadow(x - HX, y - HY, z - HZ)
				end
				Cut.split(shape, function(_, _, z)
					return z - HZ - SEAM
				end)
				Cut.split(shape, line, tint, nil, function(_, y, z)
					return z > HZ + SEAM and y > HY - 0.6
				end)
			end
		end,
		uv = function(x: number, y: number, z: number, whole: boolean?): any
			local u, v = Face.uv(x - HX, y - HY)
			if whole then
				return z < HZ + SEAM and u > 0.03 and u < 0.97 and v > 0.03 and v < 0.97
			end
			return math.clamp(u, 0, 1), math.clamp(v, 0, 1)
		end,
	})
	if look.ears ~= false then
		ear(w, skin)
	end
end

-- What a colour must be multiplied with to become the other: paint over a picture that already holds the skin.
function Head.over(colour: number, base: number): number
	local r, g, b = Shape.Colour.split(colour)
	local x, y, z = Shape.Colour.split(base)
	return Shape.Colour.rgb(
		math.min(255, r / math.max(x, 1) * 255),
		math.min(255, g / math.max(y, 1) * 255),
		math.min(255, b / math.max(z, 1) * 255)
	)
end

return Head
