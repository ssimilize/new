--!native
--!optimize 2
--[[
	Head: round, soft, with full cheeks, a small chin and ears; in front the painted face (Face.luau).

		Head.field                in the space of the bind pose: hats, hair and masks are grown from it
		Head.near(x, y, z)        the same, from the middle of the head
		Head.make(w, look)        puts it on: skin with the face's picture, without what `w:Cover` hides; ears unless
		                          look.ears = false
]]

local Face = require(script.Parent.Face)
local Field = require(script.Parent.Field)
local Figure = require(script.Parent.Figure)
local Shape = require(script.Parent.Parent.Shape)

type Any = any

local Head = {}
local M = Figure.M
local HX, HY, HZ = M.head.X, M.head.Y, M.head.Z
local smax = Field.smax

local skull = Field.egg(0, 0.12, 0.03, 1.03, 0.88, 0.97)
local cheeks = Field.egg(0, -0.31, -0.12, 0.88, 0.56, 0.78)
local chin = Field.egg(0, -0.7, -0.4, 0.3, 0.25, 0.36)
local soft = Field.join(0.22, Field.join(0.42, skull, cheeks), chin)
-- The face is flatter than a ball: eyes on it stay whole from every side.
local function near(x: number, y: number, z: number): number
	return smax(soft(x, y, z), -z - 0.93 + 0.05 * y * y + 0.1 * x * x, 0.22)
end
Head.near = near
Head.field = function(x: number, y: number, z: number): number
	return near(x - HX, y - HY, z - HZ)
end

local CELL = 0.155

local function ear(w: Any, skin: number)
	-- A flat shell with a hollow; it stands out a little and leans back.
	local shell = Field.egg(0, 0, 0, 0.085, 0.2, 0.135)
	local hollow = Field.egg(0.08, 0.015, -0.03, 0.055, 0.12, 0.075)
	local root = Field.egg(-0.07, -0.01, 0.02, 0.1, 0.13, 0.1)
	local form = Field.cut(0.03, Field.join(0.06, shell, root), hollow)
	local place = CFrame.new(HX + 1.04, HY - 0.14, HZ + 0.06) * CFrame.Angles(0, math.rad(-24), math.rad(-9))
	for side = -1, 1, 2 do
		local field = Field.put(form, place)
		if side < 0 then
			field = Field.flip(field)
		end
		local from, to = 0.82, 1.24
		local shape = w.Skin.over(field, {
			if side > 0 then from else -to,
			HY - 0.4,
			HZ - 0.2,
			if side > 0 then to else -from,
			HY + 0.14,
			HZ + 0.3,
		}, 0.08, { colour = skin })
		w:Put(shape, { finish = "skin", bind = "neck", line = 0.018, name = "ear" })
	end
end

function Head.make(w: Any, look: Any?)
	look = look or {}
	local skin = w.colours.skin
	local covers = w.covers
	local head = w.Skin.over(Head.field, { -1.12, HY - 1.02, -1.05, 1.12, HY + 1.05, 1.05 }, CELL, {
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
		tones = {
			-- The front stays clear; it is dark under the chin and where the hair throws its shade.
			lit = function(x: number, y: number, z: number, _, ny: number, nz: number, light: number): number
				local clear = math.min((-nz - 0.2) * 1.5, (ny + 0.8) * 1.5)
				local value = math.max(light, clear)
				return if shadow then math.min(value, shadow(x - HX, y - HY, z - HZ)) else value
			end,
		},
		uv = function(x: number, y: number, z: number, whole: boolean?): any
			local u, v = Face.uv(x - HX, y - HY)
			if whole then
				return z < HZ - 0.25 and u > 0.03 and u < 0.97 and v > 0.03 and v < 0.97
			end
			return math.clamp(u, 0, 1), math.clamp(v, 0, 1)
		end,
	})
	if look.ears ~= false then
		ear(w, skin)
	end
	w:Core(function(x: number, y: number, z: number): number
		return near(x - HX, y - HY, z - HZ) + 0.09
	end, "neck", { -1.05, HY - 1, -1, 1.05, HY + 1, 1 })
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
