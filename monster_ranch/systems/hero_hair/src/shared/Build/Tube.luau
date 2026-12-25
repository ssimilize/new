--!native
--[[
	Tube: a round thing swept along a curve: a horn, an antenna, the band of a headset, a cable. It does not twist on its way.

		Tube.make(w, { path = { Vector3 }, wide = r | { r ... }, sides = 12, rings = 14, colour = 0x | fn(t) -> 0x,
		               flat = 1 (how high it is across `up`), up = Vector3, blunt = false (its far end is closed round),
		               ridge = fn(t) -> factor, round = fn(t, angle) -> factor }) -> Shape, tube
		tube.at(t) -> CFrame, radius       a place on it: Y along the way, for rings around it
		tube.near(p) -> t, Vector3         how far along a place of its skin belongs, and the middle there. For a thick tube that bends
		                                   back beside itself (a hat with a tip that hangs down): the nearest bone is the wrong one there,
		                                   and the hat is drawn out like gum. Bind the middle, not the place itself
]]

local Tube = {}

function Tube.make(w: any, o: any): (any, any)
	local pick = w.Lock.pick
	local wide = if type(o.wide) == "table" then o.wide else { o.wide, o.wide }
	local rings = if w.far then math.max(3, math.ceil((o.rings or 14) * 0.35)) else o.rings or 14
	local sides = if w.far then 5 else o.sides or 12
	local curve = w.Lock.along(w.Lock.soft(o.path, 10), rings + 1)
	local frames = {}
	local side = nil
	for i, p in curve do
		local way = (curve[math.min(i + 1, #curve)] - curve[math.max(i - 1, 1)]).Unit
		if not side then
			local up = o.up or (if math.abs(way.Y) > 0.9 then Vector3.xAxis else Vector3.yAxis)
			side = way:Cross(up).Unit
		else
			side = (side - way * side:Dot(way)).Unit -- carried along without a twist
		end
		frames[i] = CFrame.fromMatrix(p, side, way)
	end
	local shape = w.Shape.new()
	local owner = shape:Part("ball")
	local colour, flat = o.colour, o.flat or 1
	local function tone(t: number): any
		return if type(colour) == "function" then colour(t) else colour
	end
	local function radius(t: number): number
		return pick(wide, t) * (if o.ridge then o.ridge(t) else 1)
	end
	local pp, qq, hh = {}, {}, {}
	local first = {}
	local function ring(frame: CFrame, r: number, t: number)
		table.insert(first, #shape.x + 1)
		for s = 0, sides - 1 do
			local a = math.pi * 2 * s / sides
			local own = if o.round then r * o.round(t, a) else r
			local p = frame:PointToWorldSpace(Vector3.new(math.cos(a) * own, 0, math.sin(a) * own * flat))
			local id = shape:Vertex(p.X, p.Y, p.Z)
			pp[id], qq[id], hh[id] = t, math.cos(a), math.sin(a)
		end
	end
	for i, frame in frames do
		ring(frame, math.max(radius((i - 1) / rings), 0.004), (i - 1) / rings)
	end
	if o.blunt then
		local r = radius(1)
		for k = 1, 2 do
			local a = k * math.pi / 5
			ring(frames[#frames] * CFrame.new(0, math.sin(a) * r, 0), r * math.cos(a), 1)
		end
	end
	for i = 1, #first - 1 do
		local a, b = first[i], first[i + 1]
		for s = 0, sides - 1 do
			local n = (s + 1) % sides
			shape:Quad(a + s, b + s, b + n, a + n, tone((i - 0.5) / rings), -1, owner)
		end
	end
	local last = frames[#frames]
	local over = if o.blunt then radius(1) else 0
	local tip = shape:Vertex(
		last.Position.X + last.UpVector.X * over,
		last.Position.Y + last.UpVector.Y * over,
		last.Position.Z + last.UpVector.Z * over
	)
	pp[tip], qq[tip], hh[tip] = 1, 0, 0
	-- As on a Lock: how far along, across and up, for what is painted on it.
	shape.p, shape.q, shape.h, shape.long = pp, qq, hh, 0
	for i = 2, #curve do
		shape.long += (curve[i] - curve[i - 1]).Magnitude
	end
	for s = 0, sides - 1 do
		shape:Triangle(tip, first[#first] + (s + 1) % sides, first[#first] + s, tone(1), -1, owner)
	end
	shape:Touch()
	return shape:Outward() or shape,
		{
			at = function(t: number): (CFrame, number)
				local x = math.clamp(t, 0, 1) * rings + 1
				local i = math.min(math.floor(x), rings)
				return frames[i]:Lerp(frames[i + 1], x - i), radius(t)
			end,
			near = function(p: Vector3): (number, Vector3)
				local best, share, middle = math.huge, 0, p
				for i = 1, rings do
					local a, b = frames[i].Position, frames[i + 1].Position
					local way = b - a
					local k = math.clamp((p - a):Dot(way) / math.max(way:Dot(way), 1e-9), 0, 1)
					local t, m = (i - 1 + k) / rings, a + way * k
					local far = math.abs((p - m).Magnitude - radius(t))
					if far < best then
						best, share, middle = far, t, m
					end
				end
				return share, middle
			end,
		}
end

return Tube
