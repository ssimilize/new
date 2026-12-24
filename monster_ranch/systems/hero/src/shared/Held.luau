--!native
--[[
	Held: what every thing in her hand needs. A thing is modelled upright around the middle of her closed fist: +Y up, -Z away
	from her, +X to her right. She holds it like that while she stands and walks (Poses: mover.Hold); in a dance or in the air it
	goes where her hand goes.

		local held = Held.new(w, { bones = { { at = Vector3, from = n? }, ... }, move = function(i, s) -> CFrame })
			the first bone is stiff in the fist and needs no row: bones[1] here is number 2 there. Without bones: only the fist.
			move in the axes of the thing. from = the bone it hangs on, 1 = the fist (default)
			low, high = 30, 68: how many degrees it tips in her fist, towards her and away from her
			lean = 0: so many degrees away from her head, for what is wide at the top (tests/held.spec finds what needs it)
		held:Put(shape, options, bone?)      options as w:Put; bone 1 = the fist (default)
		held:Level(s, quick, calm, swing) -> CFrame      for move: this bone stays upright whatever the hand does
		held:Rod(colour, from, to, radius, { points?, stripe?, pitch?, ... }, bone?)      a round rod, with a ribbon around it
		Held.face(w, shape, { at, size, eyes?, mouth? })      a little face on whatever looks ahead
		Held.friend(w, { bones, move, lag?, bob?, swing?, size? = 1.3 }) -> held      a companion (slot friend) instead of a thing: bone 1 floats over
		                                     her left shoulder, comes a little late, turns once around for joy and hides behind her
		                                     when something frightens her. Modelled around its middle, it looks along -Z
		held:Spot(name, at, bone?)           a place for an effect
	She uses it (`hero:Feel("use")`: a finger on it in the studio, the button on the ranch; a launch and a gift count too), and it
	answers. For move, all of them 0 when nobody asks:
		Held.swell(s, seconds) -> 0 .. 1 .. 0         much and gone again
		Held.round(s, seconds, turns) -> degrees      so often around, quick at first
		held.at                              CFrame of the thing in the bind pose
]]

type Any = any

local Held = {}
Held.__index = Held

-- The chain: `first` moves bone 1 in the axes of the thing, `o.move` the others.
local function hang(w: Any, o: Any, at: CFrame, above: string, size: number, first: (any) -> CFrame): Any
	local back = at:Inverse()
	local turn, undo = at.Rotation, back.Rotation
	local points, from = { at.Position }, { 0 }
	for i, bone in o.bones or {} do
		points[i + 1] = at * (bone.at * size)
		from[i + 1] = bone.from or 1
	end
	local many = #points
	local even = {}
	for i = 1, many do
		even[i] = at.Rotation * Vector3.new(0, 0.96, -0.28)
	end
	points[many + 1] = at
		* ((o.bones and o.bones[#o.bones].at * size or Vector3.zero) + Vector3.new(0, 0.3, 0))
	local move = o.move
	local self = setmetatable({ w = w, at = at, undo = undo, size = size }, Held)
	self.chain = w:Chain({
		name = "held",
		kind = "own",
		above = above,
		points = points,
		from = from,
		even = even,
		move = function(i: number, s: any): CFrame
			if i > many then
				return CFrame.identity
			elseif i > 1 then
				local go = move(i - 1, s)
				return turn * CFrame.new(go.Position * size) * go.Rotation * undo
			end
			return turn * first(s) * undo
		end,
	})
	return self
end

function Held.new(w: Any, options: Any?): Any
	local o: Any = options or {}
	local at: CFrame = w.Hand.HOLD
	local fist = CFrame.Angles(0, w.Hand.HELD, 0) -- from the axes of the thing to those of her hand
	local undo = at.Rotation:Inverse()
	local Move, low, high = w.Move, -(o.low or 30), o.high or 68
	local lean = CFrame.Angles(0, 0, -math.rad(o.lean or 0))
	return hang(w, o, at, "rightwrist", 1, function(s)
		-- In the fist it tips towards the sky, as far as a wrist lets it: along the arm when she raises it, before her when her
		-- arm hangs.
		local up = fist * undo * s.warp.Rotation:Inverse() * Vector3.yAxis
		local much = math.sqrt(up.Y * up.Y + up.Z * up.Z)
		local own = s.own
		if much > 0.3 then
			own.goal = math.clamp(math.deg(math.atan2(-up.Z, up.Y)), low, high)
		end
		local tip = Move.turn(-Move.spring(own, "tip", own.goal or 0, 14, 0.5, s.dt), 0, 0)
		return fist:Inverse() * tip * fist * lean
	end)
end

-- Over her left shoulder, beside her head and a little before it: hair is wide.
local FRIEND = CFrame.new(-2.12, 4.7, -0.28)
local HAPPY = { use = 1.1, star = 0.8, ring = 0.8, gift = 1.6, love = 1.6, cheer = 1.3, laugh = 1.2 } -- once around for joy, in seconds
local SCARED = { bump = 1, fright = 1.3, fail = 1 } -- behind her head, shaking
function Held.friend(w: Any, options: Any?): Any
	local o: Any = options or {}
	local Move = w.Move
	local lag, bob = o.lag or 1, o.bob or 1
	local self
	self = hang(w, o, FRIEND, "waist", o.size or 1.3, function(s)
		local own, t, dt = s.own, s.time, s.dt
		-- Late: the air takes it along, and it swings back past its place.
		local x = Move.spring(own, "floatx", math.clamp(s.air.X * 0.036, -1.1, 0.3), 6, 0.42, dt)
		local y = Move.spring(own, "floaty", math.clamp(s.air.Y * 0.03, -0.7, 0.9), 6, 0.42, dt)
		local z = Move.spring(own, "floatz", math.clamp(s.air.Z * 0.034, -0.9, 1.2), 6, 0.42, dt)
		local joy, fear, since = HAPPY[s.event], SCARED[s.event], s.since
		local spin, shake = 0, 0
		if joy and since < joy then
			local share = since / joy
			local round = 2 * math.pi * share
			spin = 360 * (1 - (1 - share) ^ 2)
			x -= 0.34 * math.sin(round) ^ 2
			y += 0.42 * math.sin(round / 2)
			z += 0.3 * math.sin(round)
		elseif fear and since < fear then
			local share = math.sin(since / fear * math.pi)
			x += 0.3 * share
			z += 0.95 * share
			shake = 9 * share * math.sin(t * 55)
		end
		-- Now and then it looks at her instead of ahead.
		local look = math.clamp(math.sin(t * 0.62 + 1) * 4 - 2.6, 0, 1)
		return CFrame.new(
			x * lag + 0.1 * bob * math.sin(t * 0.9),
			y * lag + 0.1 * bob * math.sin(t * 1.9),
			z * lag + 0.08 * bob * math.sin(t * 0.7)
		) * self:Level(s, 7, 0.4, o.swing or 16) * Move.turn(
			-9 * z * lag,
			spin - 46 * look + 6 * math.sin(t * 0.8),
			shake + 5 * bob * math.sin(t * 1.3)
		)
	end)
	return self
end

local USES = { use = true, launch = true, gift = true }
function Held.swell(s: any, seconds: number): number
	return if USES[s.event] and s.since < seconds then math.sin(s.since / seconds * math.pi) else 0
end

function Held.round(s: any, seconds: number, turns: number): number
	return if USES[s.event] and s.since < seconds then (1 - (1 - s.since / seconds) ^ 3) * turns * 360 else 0
end

function Held:Put(shape: Any, options: Any, bone: number?)
	local out = table.clone(options)
	local w = self.w
	-- Her arm stands out in the bind pose, and with it everything in her hand: its light is painted as she holds it.
	local tones = if out.tones == nil then {} else out.tones
	if tones and not tones.drawn then
		local own = table.clone(tones)
		local level = own.level or 0.05
		local a, b, c = self.at.RightVector, self.at.UpVector, -self.at.LookVector
		local ax, ay, az, bx, by, bz, cx, cy, cz = a.X, a.Y, a.Z, b.X, b.Y, b.Z, c.X, c.Y, c.Z
		local light = w.Cut.light
		function own.drawn(_, _, _, x: number, y: number, z: number): number
			return level - light(x * ax + y * ay + z * az, x * bx + y * by + z * bz, x * cx + y * cy + z * cz)
		end
		own.fine = false
		out.tones = own
		if out.finish == "satin" and not w.far then
			local put = if out.at
				then out.at:VectorToObjectSpace(Vector3.new(0.36, 0.8, -0.48))
				else Vector3.new(0.36, 0.8, -0.48)
			local hx, hy, hz = put.X, put.Y, put.Z
			w.Cut.split(shape, function(_, _, _, x, y, z)
				return (x * hx + y * hy + z * hz - 0.955) * 0.6
			end, function(_, _, _, _, _, _, colour)
				return w.Cut.lit(colour, 0.5)
			end)
		end
	end
	local place = w.Figure.bind("waist"):Inverse() * self.at -- w:Put measures from the joint whose mesh it joins
	if self.size ~= 1 then
		shape:Scale(self.size)
		out.at = out.at and CFrame.new(out.at.Position * self.size) * out.at.Rotation
	end
	out.at = if out.at then place * out.at else place
	out.bind, out.on = w.Bind.bone(self.chain.bones[bone or 1]), "waist"
	return w:Put(shape, out)
end

function Held:Level(s: Any, quick: number, calm: number, swing: number): CFrame
	return self.undo * self.w.Move.level(s, s.own, quick, calm, swing)
end

function Held:Spot(name: string, at: Vector3, bone: number?)
	self.w:Spot(name, self.chain, self.at * (at * self.size), bone or 1)
end

-- A straight round rod along Y, or through points.
function Held:Rod(colour: number, from: number, to: number, radius: any, options: any?, bone: number?)
	local o: any = options or {}
	local w = self.w
	local shape = w.Shape.tube(o.points or { Vector3.new(0, from, 0), Vector3.new(0, to, 0) }, radius, {
		sides = if w.far then 6 else o.sides or 10,
		smooth = o.smooth or 1,
		cap = o.cap or "round",
		colour = colour,
	})
	if o.stripe then
		-- A ribbon that winds around it.
		local pitch, wide = o.pitch or 0.3, o.wide or 0.5
		w.Cut.split(shape, function(x: number, y: number, z: number): number
			local turn = (y / pitch + math.atan2(z, x) / (2 * math.pi)) % 1
			return (0.5 * wide - math.abs(turn - 0.5)) * pitch * 0.8
		end, o.stripe)
	end
	return self:Put(
		shape,
		{ name = o.name or "rod", finish = o.finish or "matt", far = true, line = o.line or 0.022 },
		bone
	)
end

--[[
	A little face painted on whatever looks ahead (-Z): Held.face(w, shape, { at = Vector2, size, eyes?, mouth?, cheeks?, front? })
	eyes "dot" "big" "happy" "sleep" "wide" (white) "angry" "none"    mouth "smile" "grin" (teeth) "open" "wave" false    front: painted where z < front
]]
function Held.face(w: Any, shape: Any, o: Any)
	local cx, cy, s = o.at.X, o.at.Y, o.size
	local front = o.front or 0
	local ink, split = o.ink or w.ink, w.Cut.split
	local eyes, mouth = o.eyes or "dot", if o.mouth == nil then "smile" else o.mouth
	local abs, sqrt = math.abs, math.sqrt
	local wide = o.wide or 0.44
	local function on(field: (number, number) -> number)
		return function(x: number, y: number, z: number): number
			return if z > front then -1 else field((x - cx) / s, (y - cy) / s) * s
		end
	end
	local function oval(u: number, v: number, a: number, b: number): number
		return (1 - sqrt((u / a) ^ 2 + (v / b) ^ 2)) * math.min(a, b)
	end
	local function arc(u: number, v: number, half: number, bend: number, thick: number): number
		return math.min(
			thick
				- abs(v - bend * (u * u / (half * half) - 0.5))
					/ sqrt(1 + (2 * bend * u / (half * half)) ^ 2),
			half - abs(u)
		)
	end
	if o.cheeks ~= false then
		split(
			shape,
			on(function(u, v)
				return oval(abs(u) - wide - 0.26, v + 0.14, 0.15, 0.09)
			end),
			o.cheek or 0xFF8FA3
		)
	end
	if eyes == "happy" or eyes == "sleep" then
		local bend = if eyes == "happy" then -0.16 else 0.14
		split(
			shape,
			on(function(u, v)
				return arc(abs(u) - wide, v - 0.08, 0.17, bend, 0.042)
			end),
			ink
		)
	elseif eyes ~= "none" then
		-- (Where a sheet is painted, these are asked much later: nothing they use may change afterwards.)
		local a = if eyes == "wide" then 0.23 elseif eyes == "big" then 0.17 else 0.135
		local b = if eyes == "wide" then 0.27 elseif eyes == "big" then 0.225 else 0.21
		if eyes == "wide" then
			split(
				shape,
				on(function(u, v)
					return oval(abs(u) - wide, v - 0.1, a + 0.05, b + 0.05)
				end),
				ink
			)
			split(
				shape,
				on(function(u, v)
					return oval(abs(u) - wide, v - 0.1, a, b)
				end),
				0xFFFFFF
			)
		end
		local pa, pb = if eyes == "wide" then 0.13 else a, if eyes == "wide" then 0.17 else b
		split(
			shape,
			on(function(u, v)
				return oval(abs(u) - wide, v - 0.1, pa, pb)
			end),
			ink
		)
		split(
			shape,
			on(function(u, v)
				local du = if u > 0 then u - wide else u + wide
				local one = oval(du + 0.33 * pa, v - 0.1 - 0.33 * pb, pa * 0.36, pa * 0.42)
				return if eyes == "big"
					then math.max(one, oval(du - 0.36 * pa, v - 0.1 + 0.4 * pb, pa * 0.2, pa * 0.22))
					else one
			end),
			0xFFFFFF
		)
		if eyes == "angry" then
			split(
				shape,
				on(function(u, v)
					local side = abs(u) - wide
					return math.min(0.045 - abs(v - 0.36 - 0.5 * side) * 0.9, 0.2 - abs(side))
				end),
				ink
			)
		end
	end
	if mouth == "smile" or mouth == "wave" then
		split(
			shape,
			on(function(u, v)
				return arc(u, v + 0.16, 0.17, if mouth == "smile" then 0.13 else -0.1, 0.04)
			end),
			ink
		)
	elseif mouth == "open" then
		split(
			shape,
			on(function(u, v)
				return oval(u, v + 0.2, 0.1, 0.13)
			end),
			ink
		)
	elseif mouth == "grin" then
		local half = o.grin or 0.34
		local function hole(grow: number)
			return function(u: number, v: number): number
				local low = -0.4 + 0.34 * (u / half) ^ 2
				return math.min(-0.06 + grow - v, (v - low + grow) * 0.75)
			end
		end
		split(shape, on(hole(0.045)), ink)
		split(shape, on(hole(0)), 0xD8375B)
		split(
			shape,
			on(function(u, v)
				-- Teeth: a row of rounded points from above.
				local tooth = abs((u / half * 2.5 + 0.5) % 1 - 0.5) * half / 2.5
				return math.min(hole(0)(u, v), v + 0.19 - 0.9 * tooth)
			end),
			0xFFFFFF
		)
	end
end

return Held
