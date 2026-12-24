--!native
--[[
	Star: a plump golden star with five round points; it may have a small happy face.

		Star.make(w, { r = radius, deep = how thick, gold = colour, face = true, thin = 0.56, turn = degrees }) -> shape      looks to
			-Z and +Z, the face to -Z; Puff.at(shape, CFrame) puts it in its place with its paint
		Star.line(r, thin?, turn?, steps?) -> { { x, y } }       its outline: counter-clockwise, for Puff and Cut.poly
]]
local Build = script.Parent
local Puff = require(Build.Puff)
local Lay = require(game:GetService("ReplicatedStorage").Systems.HeroWear.Build.Lay)
local Shape = require(game:GetService("ReplicatedStorage").Packages.Shape)

local Star = {}

function Star.line(r: number, thin: number?, turn: number?, steps: number?): { { number } }
	local out, inner = {}, thin or 0.56
	for i = 0, 4 do
		for k, one in { { -9, 0.95 }, { 9, 0.95 }, { 36, inner } } do
			if steps == 0 and k == 2 then
				continue
			end
			-- From afar one corner stands for the round point.
			local degrees = if steps == 0 and k == 1 then 0 else one[1]
			local a = math.rad(90 + i * 72 + degrees + (turn or 0))
			local far = r * (if steps == 0 and k == 1 then 1 else one[2])
			table.insert(out, { math.cos(a) * far, math.sin(a) * far })
		end
	end
	return if (steps or 1) > 1 then Shape.Outline.smooth(out, steps) else out
end

function Star.make(w: any, o: any): any
	local r = o.r
	local shape = Puff.make({
		line = Star.line(r, o.thin, o.turn, if w.far then 0 else o.steps or 1),
		deep = o.deep or r * 0.6,
		rim = 0.35,
		steps = if w.far or r < 0.12 then {} else { 0.55 },
		colour = o.gold,
	})
	-- A light on its upper right, its lower left side in the shade.
	local dark = if o.gold == w.colours.metal then w.Cut.shade(o.gold, 0.8) else Lay.tone(o.gold)
	w.Cut.split(shape, function(x, y, z)
		local side = if z < 0 then 1 else -1
		return -0.42 * r - y * 0.8 + side * x * 0.35
	end, dark)
	if o.face and not w.far then
		local list = { Lay.arc(0, -0.13 * r, 0.44 * r, 0.2 * r, 0.05 * r) }
		for side = -1, 1, 2 do
			table.insert(list, {
				{ Vector3.new(0.27 * side * r, 0.13 * r, 0), Vector3.new(0.27 * side * r, 0.05 * r, 0) },
				{ 0.075 * r, 0.075 * r },
				true,
			})
		end
		local strokes = w.Cut.strokes(list)
		w.Cut.split(shape, function(x, y, z)
			return if z < 0 then strokes(x, y, 0) else -0.3
		end, w.ink)
	end
	return shape
end

return Star
