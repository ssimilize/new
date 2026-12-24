--!native
--!optimize 2
--[[
	Hand: a plump palm, three round fingers and a thumb that stands apart, each a form of its own with its own ink, so one can
	read them from the front. They have bones: Sway closes them from open (0) to a fist (1), as the pose says (Poses: hand);
	the two front fingers, the last one and the thumb move by themselves, so she can also hold two fingers up.
	A hand that rests (2) is drawn as in all sheets: a small closed mitten with one line for the thumb. It is a form of its
	own; whichever of the two is not shown waits inside the head, which is closed all around. A hand that holds something
	(a piece of the slot hand) never becomes a mitten.

		Hand.make(w, { glove = colour?, tip = colour? })      both hands, in the picture of the clothes. A glove without fingers
		                                                      is paint; tip: the colour of the fingers of a whole glove
		Hand.GRIP                    CFrame in the space of the arm: the middle of the closed right hand, what it holds stands
		                             along its Y, the back of the hand is its +X
		Hand.HOLD                    the same place for a thing of the slot hand, in the bind pose: +Y is up and -Z before her as
		                             soon as she holds it out (Poses: mover.Hold). Hand.HELD: so many radians it is turned in
		                             her fist. Pieces take it from Systems/Hero/Held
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

-- Her lower arm points a little outwards when she holds a thing out; the thing looks ahead all the same.
local HELD = math.rad(12)
Hand.HELD = HELD
Hand.HOLD = Figure.bind("rightshoulder")
	* TURN
	* CFrame.fromMatrix(V3(-0.15, w - 0.3, -0.01), V3(1, 0, 0), V3(0, 0, -1), V3(0, 1, 0))
	* CFrame.Angles(0, HELD, 0)

-- The mitten: the thumb more to the front than on the open hand.
local REST = CFrame.Angles(0, math.rad(24), 0)
local WRIST = Figure.bind("rightshoulder") * V3(0, w, 0)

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

-- palm: its chains, whose bone takes the root of a finger along. Without `closed` it is one stiff bone.
local function chains(worker: Any, part: string, points: { Vector3 }, closed: { Vector3 }, palm: Any?): Any
	local out: Any = { pair = true, rigid = palm == nil }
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
			root = palm and palm[side].bones[1],
			hide = Figure.M.head - V3(WRIST.X * side, WRIST.Y, WRIST.Z),
			held = side > 0 and worker.holds == true,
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
	local function put(shape: Any, name: string, bind: Any, at: CFrame?)
		local one = table.clone(common) :: Any
		one.name, one.bind, one.at = name, bind, at or TURN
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
	}, { sides = if fine then 16 else 8, colour = glove or skin, top = false, crisp = 80 })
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
	local whole = chains(worker, "palm", { V3(0, w, 0), V3(0, w - 0.25, 0) }, {})
	put(palm, "palm", whole)

	local knuckle, half, tip_ = V3(0, w - 0.235, 0), V3(-0.012, w - 0.375, 0), V3(-0.03, w - 0.53, 0)
	-- Not folded flat: the back of a fist still shows three fingers.
	local CLOSED = { V3(-0.74, -0.67, 0), V3(-0.14, 0.99, 0) }
	local front = chains(worker, "front", { knuckle, half, tip_ }, CLOSED, whole)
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
		local last = chains(worker, "last", { knuckle, half, tip_ }, CLOSED, whole)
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
		}, whole)
	)
	Hand.mitten(worker, o, common.line)
end

-- The hand at rest.
function Hand.mitten(worker: Any, o: Any, line: number)
	local record, fine = worker.Cut, not worker.far
	local skin, glove = worker.colours.skin, o.glove
	local bright = o.tip or skin
	local bone = chains(worker, "mitt", { V3(0, w, 0), V3(0, w - 0.25, 0) }, {})
	local function put(shape: Any)
		worker:Put(shape, {
			on = "arm",
			at = REST,
			finish = "skin",
			home = "waist",
			tones = false,
			line = line,
			thin = 0.3,
			name = "mitten",
			bind = bone,
		})
	end
	local function paint(shape: Any)
		if glove then
			-- Without fingers the glove ends at the knuckles, with a hem.
			local function hem(_: number, y: number, z: number): number
				return w - 0.255 - y - 0.12 * z
			end
			record.split(shape, hem, bright)
			record.line(shape, hem, 0.02, worker.ink)
		end
		-- The side that lies at the thigh, and a little from below.
		record.split(shape, function(x, y, z)
			return math.max(-x - 0.075, (w - 0.325 - y) - 0.35 * x - 0.1 * z)
		end, function(_, _, _, _, _, _, colour)
			return if colour == skin then Cut.skin(colour) else Cut.shade(colour, 0.9)
		end)
		-- The thumb: one stroke along its outer side and around its tip, as the sheets draw it. No form of its own.
		record.line(shape, function(x, y, z)
			local down = w - 0.23
			local far = math.sqrt((x + 0.038) ^ 2 + math.min(y - down, 0) ^ 2) - 0.084
			return if z < -0.03 and y < w - 0.125 and x > -0.075 then far else 1
		end, 0.022, worker.ink)
	end
	local ball = Loft.make({
		{ w - 0.385, 0.05, 0.07, 0.07, -0.02, 0.01 },
		{ w - 0.366, 0.108, 0.134, 0.134, -0.018, 0.008 },
		{ w - 0.318, 0.147, 0.182, 0.182, -0.014, 0.004 },
		{ w - 0.24, 0.164, 0.202, 0.2, -0.008, 0, 2.15 },
		{ w - 0.15, 0.166, 0.2, 0.196, 0, 0, 2.1 },
		{ w + 0.06, 0.165, 0.168, 0.168 },
	}, { sides = if fine then 14 else 8, colour = glove or skin, top = false, crisp = 80 })
	paint(ball)
	put(ball)
end

return Hand
