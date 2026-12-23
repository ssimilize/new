--[[
	Ribbon: the fox as long as a train, laid along a line. Every place of her body comes from one line and the clock, so she
	flows as one ribbon however many pieces she has.

	  Ribbon.line(fn, from, to, steps) -> line    fn(t) -> position, up. The line begins at her nose
	  line:At(s) -> CFrame                        s studs behind its beginning, looking along +z to the head, y = up
	  Ribbon.PIECES                               { name, s, scale, x, y, z, kind, ... } from the head to the tails, in order
	  Ribbon.ring(frame, { radius, long, time, aside }) -> line    around a way, her face in the middle
	  Ribbon.lay(line, time, { scale, head, flat }) -> { CFrame }    where each piece of PIECES is at that moment
]]

local Ribbon = {}
Ribbon.__index = Ribbon

local sin, cos, pi = math.sin, math.cos, math.pi

function Ribbon.line(fn: (number) -> (Vector3, Vector3), from: number, to: number, steps: number): any
	local places, ups, far = {}, {}, {}
	local sum = 0
	for i = 0, steps do
		local place, up = fn(from + (to - from) * i / steps)
		if i > 0 then
			sum += (place - places[i]).Magnitude
		end
		places[i + 1], ups[i + 1], far[i + 1] = place, up, sum
	end
	return setmetatable({ places = places, ups = ups, far = far, Long = sum }, Ribbon)
end

function Ribbon._point(self: any, s: number): (Vector3, Vector3)
	local far, places, ups = self.far, self.places, self.ups
	local count = #far
	if s <= 0 then -- beyond its ends the line goes straight on
		return places[1] + (places[1] - places[2]).Unit * -s, ups[1]
	elseif s >= far[count] then
		return places[count] + (places[count] - places[count - 1]).Unit * (s - far[count]), ups[count]
	end
	local low, high = 1, count
	while high - low > 1 do
		local middle = (low + high) // 2
		if far[middle] <= s then
			low = middle
		else
			high = middle
		end
	end
	local u = (s - far[low]) / math.max(far[high] - far[low], 1e-6)
	return places[low]:Lerp(places[high], u), ups[low]:Lerp(ups[high], u)
end

function Ribbon.At(self: any, s: number): CFrame
	local ahead = self:_point(s - 4)
	local behind = self:_point(s + 4)
	local place, up = self:_point(s)
	local z = (ahead - behind).Unit
	local x = up:Cross(z).Unit
	return CFrame.fromMatrix(place, x, z:Cross(x), z)
end

-- ─── Her body ───────────────────────────────────────────────────────────────────

local STEP = 11.4 -- from one barrel to the next, at scale 1
-- As thick as a barrel is: a chest, a waist, hips, then thinner to the root of the tails.
local THICK = {
	1,
	0.97,
	0.92,
	0.88,
	0.86,
	0.85,
	0.85,
	0.85,
	0.85,
	0.85,
	0.85,
	0.85,
	0.85,
	0.85,
	0.86,
	0.87,
	0.9,
	0.94,
	0.98,
	0.95,
	0.82,
	0.62,
}

local PIECES = {}
Ribbon.PIECES = PIECES

local function add(kind: string, name: string, s: number, scale: number, more: { [string]: any }?)
	local piece: any = more or {}
	piece.kind, piece.name, piece.s, piece.scale = kind, name, s, scale
	table.insert(PIECES, piece)
end

add("head", "shrine/fox_head", 0, 1.15)
do
	local s = 5
	for i, thick in THICK do
		add("body", if i == 1 then "shrine/fox_neck" else "shrine/fox_body", s, thick)
		if i == 2 or i == #THICK - 3 then
			for side = -1, 1, 2 do
				add("leg", "shrine/fox_leg", s, if i == 2 then 0.95 else 1.1, { side = side, front = i == 2 })
			end
		elseif i == 7 or i == 14 then
			for side = -1, 1, 2 do
				add("lantern", "shrine/lantern", s, 0.95, { side = side })
			end
		end
		s += STEP * (thick + (THICK[i + 1] or thick)) / 2
	end
	for i = -4, 4 do
		add("tail", "shrine/fox_tail", s - 8, 1 - 0.035 * math.abs(i), { fan = i })
	end
	Ribbon.LONG = s
end

-- Where everything is, `time` in seconds: legs run through the air, tails wave one after the other, lanterns lag behind.
function Ribbon.lay(line: any, time: number, options: any?): { CFrame }
	local o = options or {}
	local out = table.create(#PIECES)
	local size = o.scale or 1
	for index, piece in PIECES do
		local at = line:At(piece.s * size)
		if piece.kind == "head" then
			at = o.head and o.head(at) or at
		elseif piece.kind == "leg" then
			if line.View then
				-- In a ring they would hang into the way: they run on behind her, away from who looks. Her front paws only
				-- when somebody comes through; until then they reach out to them.
				local z = at.ZVector
				local want = at.YVector:Lerp(line.View, if piece.front then line.Aside else 1)
				local y = (want - z * want:Dot(z)).Unit
				at = CFrame.fromMatrix(at.Position, y:Cross(z), y, z)
			end
			local run = time * 5 + (if piece.front then 0 else 2.6) + piece.side * 0.45
			local swing = (if piece.front then 0.62 else -0.72) + 0.42 * sin(run)
			at = at
				* CFrame.new(piece.side * 6.4 * size, -4.4 * size, 0)
				* CFrame.Angles(-swing, 0, piece.side * 0.24)
		elseif piece.kind == "lantern" then
			-- It hangs down whatever she does.
			local root = (at * CFrame.new(piece.side * 9.2 * size, 2.6 * size, 0)).Position
			local look = at.LookVector
			at = CFrame.new(root)
				* CFrame.Angles(0, math.atan2(-look.X, -look.Z), 0)
				* CFrame.Angles(
					0.3 + 0.24 * sin(time * 3.1 + piece.s),
					0,
					0.2 * sin(time * 2.3 + piece.s + piece.side)
				)
		elseif piece.kind == "tail" then
			local fan = piece.fan
			local lag = time * 2.1 - math.abs(fan) * 0.5
			-- An open cone, as a peacock's: from every side one sees a fan. Or flat behind her, for who looks at her face.
			at = if o.flat
				then at
					* CFrame.Angles(0, fan * 0.35 + 0.05 * sin(lag * 0.8 + fan), 0)
					* CFrame.new(0, (if fan % 2 == 0 then 4 else -5) * size, 0)
					* CFrame.Angles(
						0.06 * sin(lag),
						0,
						-- Each bends away from the middle one, so that their tips part.
						(if fan < 0 then 1 elseif fan > 0 then -1 else 0.3) * 1.25
					)
				else at * CFrame.Angles(0, 0, -fan * 0.62) * CFrame.Angles(
					0.46 + 0.05 * math.abs(fan) + 0.13 * sin(lag),
					0.12 * sin(lag * 0.8 + fan),
					0
				) * CFrame.Angles(0, 0, 0.12 * cos(lag + fan))
		end
		out[index] = at
	end
	return out
end

--[[
	She makes a ring of herself: her face in its middle, her body around it, and behind her head her tails stand like a fan
	(lay with flat = true). `frame` = the middle of the ring, +z towards who looks at her, y = up in the picture.
	o = { radius, long, time, aside = 0..1: her head moves out of the middle to the ring, and the way through it is free }
]]
function Ribbon.ring(frame: CFrame, o: any): any
	local radius, long, aside = o.radius, o.long, o.aside or 0
	-- Where her shoulders lie on the ring, in radians from +x; she goes round clockwise.
	local from = o.from or 0.1
	local neck, out = 0.17, 0.12 -- shares of her length
	local face = Vector3.new(0, 21, 34):Lerp(Vector3.new(radius * 1.26, radius * 0.54, 22), aside)
	local round = (from + 1.5 * pi) / (1 - neck - out) -- what is left of the circle ends at the top
	local function ring(a: number, r: number, z: number): (Vector3, Vector3)
		local dir = Vector3.new(cos(a), sin(a), 0)
		return dir * r + Vector3.new(0, 0, z), dir
	end
	local line = Ribbon.line(function(t: number)
		local place, up
		local wave = sin(t * 15 - o.time * 3.4)
		if t < neck then
			-- From her head back behind it, then out to the ring.
			local u = t / neck
			local a, b, c, d =
				face,
				face + Vector3.new(0, -4, -22),
				(ring(from + 0.55, radius * 0.9, -2)),
				(ring(from, radius, 0))
			local v = 1 - u
			place = a * (v * v * v) + b * (3 * v * v * u) + c * (3 * v * u * u) + d * (u * u * u)
			up = Vector3.new(0, 1, 0):Lerp(Vector3.new(cos(from), sin(from), 0.8), u * u)
		elseif t < 1 - out then
			local a = from - (t - neck) * round
			local dir
			place, dir = ring(a, radius + 2.5 * wave, -6 * (t - neck))
			up = dir + Vector3.new(0, 0, 0.8)
		else
			-- Her hips turn outwards, so that the tails stand up behind her.
			local u = (t - 1 + out) / out
			local a = from - (1 - out - neck) * round
			local start = ring(a, radius, -5)
			place = start + Vector3.new(-9 * sin(u * pi / 2) - 2 * u, 20 * u * u, -8 * u)
			up = Vector3.new(0, 1 - u, 0.8 + u)
		end
		return (frame * CFrame.new(place)).Position, frame:VectorToWorldSpace(up.Unit)
	end, 0, 1, 72)
	-- Her tails must stand at the top, so the ring opens or closes until it is as long as she is.
	local more = line.Long - long
	if math.abs(more) > 1.5 and (o.tries or 0) < 4 then
		return Ribbon.ring(frame, {
			radius = radius,
			long = long,
			time = o.time,
			aside = aside,
			from = from - more / radius,
			tries = (o.tries or 0) + 1,
		})
	end
	line.View, line.Aside = frame.ZVector, aside
	return line
end

-- A line for a still: one long S from her nose to her tails.
function Ribbon.wave(centre: Vector3, long: number, high: number, time: number): any
	return Ribbon.line(function(t: number)
		local lift = high * sin(t * 1.9 * pi + 0.5 - time * 0.7) * (0.35 + 0.65 * math.min(1, t * 2.4))
		return centre + Vector3.new(0, lift, long * (0.5 - t)), Vector3.yAxis
	end, 0, 1, 72)
end

return Ribbon
