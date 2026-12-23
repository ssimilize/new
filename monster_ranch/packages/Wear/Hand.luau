--!native
--!optimize 2
--[[
	Hand: a plump palm, three round fingers and a thumb that stands apart, each a form of its own with its own ink, so one can
	read them from the front. They have bones: Sway closes them from open (0) to a fist (1), as the pose says (Poses: hand);
	the two front fingers, the last one and the thumb move by themselves, so she can also hold two fingers up.

		Hand.make(w, { glove = colour?, tip = colour? })      both hands, in the picture of the clothes. A glove without fingers
		                                                      is paint; tip: the colour of the fingers of a whole glove
		Hand.GRIP                    CFrame in the space of the arm: the middle of the closed right hand, what it holds stands
		                             along its Y, the back of the hand is its +X
	Space of the hand: the fingers down (-Y), the back of the hand +X, the thumb in front (-Z). On the arm it is turned a
	little inwards (TURN), as a loose arm hangs: from the front one sees its back and all fingers.
]]

local Cut = require(script.Parent.Cut)
local Figure = require(script.Parent.Figure)
local Lock = require(script.Parent.Lock)
local Loft = require(script.Parent.Loft)

type Any = any

local Hand = {}
local V3 = Vector3.new
local M = Figure.M
local w = -M.upper - M.fore

local TURN = CFrame.Angles(0, math.rad(46), 0)
Hand.TURN = TURN
Hand.GRIP = TURN * CFrame.new(-0.15, w - 0.3, -0.01) * CFrame.Angles(math.rad(90), 0, 0)

local FINGERS = {
	-- z at the knuckle, z at the tip, how long, half width
	{ -0.135, -0.18, 0.325, 0.081 },
	{ 0.012, 0.008, 0.37, 0.085 },
	{ 0.15, 0.2, 0.29, 0.074 },
}
local THUMB = {
	V3(-0.02, w - 0.05, -0.07),
	V3(-0.03, w - 0.085, -0.23),
	V3(-0.035, w - 0.115, -0.36),
	V3(-0.03, w - 0.165, -0.475),
}

-- The turns that bring each piece of a row of points from how it was modelled to where it lies in a fist.
local function turns(points: { Vector3 }, closed: { Vector3 }): { { any } }
	local out, sum = {}, CFrame.identity
	for i, goal in closed do
		local from = (points[i + 1] - points[i]).Unit
		local to = sum:VectorToObjectSpace(goal.Unit)
		local axis = from:Cross(to)
		local angle = math.acos(math.clamp(from:Dot(to), -1, 1))
		axis = if axis.Magnitude > 1e-4 then axis.Unit else V3(0, 0, 1)
		out[i] = { axis, angle }
		sum *= CFrame.fromAxisAngle(axis, angle)
	end
	return out
end

local function chains(worker: Any, part: string, points: { Vector3 }, closed: { Vector3 }): Any
	local out: Any = { pair = true }
	local at = Figure.bind("rightshoulder") * TURN
	local own = turns(points, closed)
	for side = -1, 1, 2 do
		local places, rows = {}, {}
		for i, p in points do
			local q = at * p
			places[i] = V3(q.X * side, q.Y, q.Z)
		end
		for i, one in own do
			local axis = at:VectorToWorldSpace(one[1])
			-- The mirror image of a turn: its axis keeps x and loses the sign of the rest.
			rows[i] = { if side > 0 then axis else V3(axis.X, -axis.Y, -axis.Z), one[2] }
		end
		out[side] = worker:Chain({
			name = part,
			kind = "hand",
			part = part,
			above = if side > 0 then "rightwrist" else "leftwrist",
			side = side,
			points = places,
			turns = rows,
			up = 0.045,
		})
	end
	return out
end

function Hand.make(worker: Any, options: Any?)
	local o: Any = options or {}
	local skin = worker.colours.skin
	local glove, tip = o.glove, o.tip
	local record = worker.Cut
	local fine = not worker.far
	local bright = tip or skin
	local function shade(shape: Any)
		-- The side of the palm lies in the shade.
		record.split(shape, function(x, _, _, nx, _, _)
			return -x - 0.05 - 0.05 * nx
		end, function(_, _, _, _, _, _, colour)
			return if colour == skin then Cut.skin(colour) else Cut.shade(colour, 0.9)
		end)
	end
	local common =
		{ on = "arm", at = TURN, finish = "skin", home = "waist", tones = false, line = 0.019, thin = 0.3 }
	local function put(shape: Any, name: string, bind: Any)
		local one = table.clone(common) :: Any
		one.name, one.bind = name, bind
		worker:Put(shape, one)
	end
	-- A glove without fingers ends a little beyond the knuckles, with a hem.
	local function open(shape: Any, share: number)
		if not glove or tip then
			return
		end
		local function cuff(_, _, _, _, _, _, p): number
			return (share - p) * shape.long
		end
		record.split(shape, cuff, glove)
		record.line(shape, function(_, _, _, _, _, _, p)
			return cuff(0, 0, 0, 0, 0, 0, p) - 0.028
		end, 0.016, Cut.shade(glove, 1.2))
		record.line(shape, cuff, 0.02, worker.ink)
	end

	-- The palm: thickest at the ball of the thumb, round towards the knuckles.
	local palm = Loft.make({
		{ w - 0.3, 0.06, 0.14, 0.16, 0, 0, 2.5 },
		{ w - 0.268, 0.105, 0.2, 0.22, 0, 0, 2.5 },
		{ w - 0.18, 0.138, 0.226, 0.236, 0, 0, 2.4 },
		{ w - 0.09, 0.154, 0.206, 0.206, 0, 0, 2.3 },
		{ w - 0.01, 0.17, 0.176, 0.176, 0, 0, 2.1 },
		{ w + 0.08, 0.172, 0.172, 0.172, 0, 0, 2 },
	}, { sides = if fine then 20 else 8, colour = glove or skin, top = false, crisp = 80 })
	if glove then
		shade(palm)
	else
		-- On a bare hand only the hollow of the palm: the arm has no shade it could run into.
		record.split(palm, function(x, y, z)
			return math.min(-x - 0.06, 0.15 - math.sqrt((y - w + 0.15) ^ 2 + (z * 0.85) ^ 2))
		end, Cut.skin(skin))
	end
	if glove and fine then
		-- A soft pad inside: all in the shade the palm would look like a hole.
		local function pad(x: number, y: number, z: number): number
			return math.min(0.135 - math.sqrt(((y - w + 0.15) * 1.1) ^ 2 + (z * 0.9) ^ 2), -x - 0.05)
		end
		record.split(palm, pad, glove)
		record.line(palm, pad, 0.014, Cut.shade(glove, 1.3))
	end
	if glove then
		-- Two stitched seams on its back, towards the gaps between the fingers.
		for _, at in { -0.068, 0.084 } do
			record.line(palm, function(x, y, z)
				return if x > 0 and y < w - 0.09 then z - at else 1
			end, 0.012, Cut.shade(glove, 1.3))
		end
	end
	put(palm, "palm", "limb")

	local knuckle, half, tip_ = V3(0, w - 0.235, 0), V3(-0.012, w - 0.375, 0), V3(-0.03, w - 0.53, 0)
	-- Not folded flat: the back of a fist still shows three fingers.
	local CLOSED = { V3(-0.74, -0.67, 0), V3(-0.14, 0.99, 0) }
	local front = chains(worker, "front", { knuckle, half, tip_ }, CLOSED)
	if not fine then
		-- From afar they are one.
		local block = Lock.make({
			path = { V3(0, w - 0.18, 0), V3(0, w - 0.35, 0.002), V3(-0.03, w - 0.53, 0.004) },
			wide = { 0.42, 0.46, 0.46, 0.42 },
			thick = 0.38,
			out = V3(1, 0, 0),
			rings = 4,
			round = 0.4,
			flat = true,
			across = { -1, 0, 1 },
			colour = bright,
		})
		shade(block)
		open(block, 0.55)
		put(block, "finger", front)
	else
		local last = chains(worker, "last", { knuckle, half, tip_ }, CLOSED)
		for i, f in FINGERS do
			local long, r = f[3], f[4]
			local shape = Lock.make({
				path = {
					V3(0.004, w - 0.17, f[1]),
					V3(0.008, w - 0.24 - long * 0.36, (f[1] + f[2]) / 2 + 0.01 * (i - 2)),
					V3(-0.028, w - 0.23 - long, f[2]),
				},
				wide = { r * 1.94, r * 2, r * 2.06, r * 2.08, r * 2 },
				thick = 1,
				out = V3(1, 0, 0),
				rings = 8,
				soft = 5,
				round = 0.34,
				flat = true,
				across = { -1, -0.7, 0, 0.7, 1 },
				colour = bright,
			})
			shade(shape)
			open(shape, 0.62)
			put(shape, "finger", if i == 3 then last else front)
		end
	end
	local thumb = Lock.make({
		path = THUMB,
		wide = { 0.185, 0.172, 0.167, 0.17, 0.16 },
		thick = 0.96,
		out = V3(1, 0, -0.4),
		rings = if fine then 8 else 4,
		soft = 5,
		round = 0.34,
		flat = true,
		across = if fine then { -1, -0.7, 0, 0.7, 1 } else { -1, 1 },
		colour = bright,
	})
	shade(thumb)
	open(thumb, 0.56)
	put(
		thumb,
		"thumb",
		chains(worker, "thumb", { THUMB[1], THUMB[2]:Lerp(THUMB[3], 0.45), THUMB[4] - V3(0, 0.03, 0) }, {
			V3(-0.86, -0.5, -0.16),
			V3(-0.16, -0.3, 0.94),
		})
	)
end

return Hand
