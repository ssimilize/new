--[[
	Ribbon: the fox as long as a train, laid along a line. Every place of her body comes from one line and the clock, so she
	flows as one ribbon however many pieces she has.

	  Ribbon.line(fn, from, to, steps) -> line    fn(t) -> position, up. The line begins at her nose
	  line:At(s) -> CFrame                        s studs behind its beginning, looking along +z to the head, y = up
	  Ribbon.PIECES                               { name, s, scale, x, y, z, kind, ... } from the head to the tails, in order
	  Ribbon.lay(line, time) -> { CFrame }        where each piece of PIECES is at that moment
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
local THICK = { 1, 0.97, 0.92, 0.88, 0.86, 0.86, 0.87, 0.9, 0.94, 0.98, 0.95, 0.82, 0.62 }

local PIECES = {}
Ribbon.PIECES = PIECES

local function add(kind: string, name: string, s: number, scale: number, more: { [string]: any }?)
	local piece: any = more or {}
	piece.kind, piece.name, piece.s, piece.scale = kind, name, s, scale
	table.insert(PIECES, piece)
end

add("head", "shrine/fox_head", 0, 1)
do
	local s = 5
	for i, thick in THICK do
		add("body", if i == 1 then "shrine/fox_neck" else "shrine/fox_body", s, thick)
		if i == 2 or i == 10 then
			for side = -1, 1, 2 do
				add("leg", "shrine/fox_leg", s, if i == 2 then 0.95 else 1.1, { side = side, front = i == 2 })
			end
		elseif i == 5 or i == 8 then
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
	for index, piece in PIECES do
		local at = line:At(piece.s)
		if piece.kind == "head" then
			at = o.head and o.head(at) or at
		elseif piece.kind == "leg" then
			local run = time * 5 + (if piece.front then 0 else 2.6) + piece.side * 0.45
			local swing = (if piece.front then 0.62 else -0.72) + 0.42 * sin(run)
			at = at * CFrame.new(piece.side * 6.4, -4.4, 0) * CFrame.Angles(-swing, 0, piece.side * 0.24)
		elseif piece.kind == "lantern" then
			-- It hangs down whatever she does.
			local root = (at * CFrame.new(piece.side * 9.2, 2.6, 0)).Position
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
			-- An open cone, as a peacock's: from every side one sees a fan.
			at = at
				* CFrame.Angles(0, 0, -fan * 0.62)
				* CFrame.Angles(0.46 + 0.05 * math.abs(fan) + 0.13 * sin(lag), 0.12 * sin(lag * 0.8 + fan), 0)
				* CFrame.Angles(0, 0, 0.12 * cos(lag + fan))
		end
		out[index] = at
	end
	return out
end

-- A line for a still: one long S from her nose to her tails.
function Ribbon.wave(centre: Vector3, long: number, high: number, time: number): any
	return Ribbon.line(function(t: number)
		local lift = high * sin(t * 1.9 * pi + 0.5 - time * 0.7) * (0.35 + 0.65 * math.min(1, t * 2.4))
		return centre + Vector3.new(0, lift, long * (0.5 - t)), Vector3.yAxis
	end, 0, 1, 72)
end

return Ribbon
