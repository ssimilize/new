--!strict
--[[
	Ride: where she is, how large, and where everybody is who goes with her. Pure: server and clients ask the same thing, so nothing of it is sent.

		Ride.size(see, now) -> studs, share        from her paws to her ear tips; share 0..1 of her growing (or of getting small)
		Ride.foot(see, now, ground) -> CFrame      where she sits, her nose along +z. Her front paws stay where they were when she was small
		Ride.head(see, now, ground) -> CFrame      the middle of her head: level, the ground of everybody up there (Mount:Frames)
		Ride.ROOM                                  for Mount:Frames
		Ride.back(x, z) -> height | nil            what one stands on up there: her head, and the clouds beside it
		Ride.seat(n) -> x, z                       where the n-th comes to stand, before the curl on her brow
		Ride.path(see, row, now, ground) -> CFrame, share      somebody who is carried: row = { n, kind = "rise" | "up" | "down", at, x, z, tx, tz }
		Ride.LONG[kind]                            seconds
		Ride.CLOUDS = { { x, y, z, r } }           Ride.TUFTS = { { side, x, y, z } }    a tuft throws one onto the tip of the ear beside it
		Ride.slide(side, share) -> x, y, z         down that ear, over her brow, off her cheek; Ride.TIP, Ride.OFF
		Ride.star(k, now) -> x, y, z, kind         k = 1 .. STARS, swimming round her head; kind 0 .. 2: for a paw, a horse, a house
	All places up there are studs from the middle of her head, in her own turn.
]]
local Config = require(script.Parent.Config)
local Form = require(script.Parent.Form) :: any

type Any = any
type Ground = (number, number) -> number

local S = Config.TALL / 100
local Ride = { S = S, LONG = { rise = Config.RISE, up = 5, down = Config.DOWN - 2 }, STARS = 24 }

local sin, cos, clamp, max = math.sin, math.cos, math.clamp, math.max

local function soft(t: number): number
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end
Ride.soft = soft

-- Twelve seconds in six breaths. She trembles, is as large as a horse, and stops, astonished; a house; and then nothing holds her any more.
local GROW = {
	{ 1.7, Config.SMALL },
	{ 2.7, 15 },
	{ 3.6, 16.5 },
	{ 5, 44 },
	{ 5.8, 48 },
	{ 8, 150 },
	{ 8.6, 162 },
	{ 11.4, Config.TALL * 1.02 },
	{ 12, Config.TALL },
}

function Ride.grown(t: number): number
	local at, size = 0, Config.SMALL
	for _, key in GROW do
		if t <= key[1] then
			local u = soft((t - at) / (key[1] - at))
			return size * (key[2] / size) ^ u
		end
		at, size = key[1], key[2]
	end
	return size
end

function Ride.size(see: Any, now: number): (number, number)
	local t = now - see.since
	if see.phase == "rise" then
		return Ride.grown(t), clamp(t / Config.RISE, 0, 1)
	elseif see.phase == "up" then
		return Config.TALL, 1
	elseif see.phase == "down" then
		local u = soft((t - 4) / (Config.DOWN - 4.4))
		return Config.TALL * (Config.SMALL / Config.TALL) ^ u, 1 - u
	end
	return Config.SMALL, 0
end

function Ride.foot(see: Any, now: number, ground: Ground): CFrame
	local size = Ride.size(see, now)
	local at = CFrame.new(see.x, ground(see.x, see.z), see.z) * CFrame.Angles(0, see.r + math.pi, 0)
	return at * CFrame.new(0, 0, -27 * (size - Config.SMALL) / 100)
end

function Ride.head(see: Any, now: number, ground: Ground): CFrame
	local size = Ride.size(see, now)
	local s = size / 100
	local great = clamp((size - 60) / 300, 0, 1) -- small she nods, large she is a land
	local N = Form.NECK
	return Ride.foot(see, now, ground)
		* CFrame.new(0, (N[2] + great * 0.35 * sin(now * 0.55)) * s, N[3] * s)
		* CFrame.Angles(0, 0.09 * great * sin(now * 0.07), 0)
end

-- ─── Up there ───────────────────────────────────────────────────────────────────────

Ride.ROOM = { half = 280, low = -150, high = 330 }

-- Two stairs of clouds, one from each cheek round behind her ears and back onto her crown: units of her body; r in studs.
Ride.CLOUDS = {} :: { { number } }
for side = -1, 1, 2 do
	for _, c in
		{ { 45, -13, 25, 34 }, { 54, -3, 1, 30 }, { 46, 9, -24, 30 }, { 25, 21, -42, 32 }, { 31, 6, 46, 26 } }
	do
		table.insert(Ride.CLOUDS, { side * c[1] * S, c[2] * S, c[3] * S, c[4] })
	end
end
table.insert(Ride.CLOUDS, { 0, 31 * S, -56 * S, 36 })

function Ride.back(x: number, z: number): number?
	local best: number? = nil
	for _, c in Ride.CLOUDS do
		local far = ((x - c[1]) ^ 2 + (z - c[3]) ^ 2) / (c[4] * c[4])
		if far < 1 then
			best = c[2] + 5 * math.sqrt(1 - far)
		end
	end
	local y = Form.Head(x / S, z / S)
	if y then
		best = max(best or -1e4, y * S)
	end
	return best
end

function Ride.seat(n: number): (number, number)
	local a, r = n * 2.399963, 9 * math.sqrt(n + 0.4)
	return cos(a) * r * 1.45, sin(a) * r * 0.6 + 11 * S
end

-- ─── Ears ───────────────────────────────────────────────────────────────────────────

local function tip(side: number): Vector3
	local E = Form.EAR
	local ear = CFrame.new(side * E.x, E.y, E.z) * CFrame.Angles(-0.13, side * 0.29, -side * 0.31)
	return ear * Vector3.new(0, 21.4, 1)
end

local LINES: { [number]: { Vector3 } } = {}
for side = -1, 1, 2 do
	local top = tip(side)
	local list = {
		top,
		top + Vector3.new(-side * 1, -7, 3.4),
		Vector3.new(side * 18, 24.5, 6.4),
		Vector3.new(side * 16.5, 18.5, 13.5),
		Vector3.new(side * 24.5, 10, 14.5),
		Vector3.new(side * 28.5, 0, 13),
		Vector3.new(side * 32, -7, 16),
		Vector3.new(side * 38, -7.4, 20.5),
		Vector3.new(side * 45, -4, 25), -- off, over the first cloud
	}
	LINES[side] = list
end

function Ride.slide(side: number, share: number): (number, number, number)
	local list = LINES[side]
	local u = clamp(share, 0, 1) * (#list - 1)
	local i = math.min(math.floor(u) + 1, #list - 1)
	local t = u - (i - 1)
	local a, b, c, d = list[max(i - 1, 1)], list[i], list[i + 1], list[math.min(i + 2, #list)]
	local p = (b * 2 + (c - a) * t + (a * 2 - b * 5 + c * 4 - d) * t ^ 2 + (b * 3 - a - c * 3 + d) * t ^ 3)
		/ 2
	-- never in her fur
	for _ = 1, 3 do
		local far = Form.head(p.X, p.Y, p.Z)
		if far < 0.35 then
			local e = 0.2
			local n = Vector3.new(
				Form.head(p.X + e, p.Y, p.Z) - far,
				Form.head(p.X, p.Y + e, p.Z) - far,
				Form.head(p.X, p.Y, p.Z + e) - far
			)
			p += n.Unit * (0.35 - far)
		end
	end
	return p.X * S, p.Y * S, p.Z * S
end

Ride.TUFTS = {} :: { Any }
for side = -1, 1, 2 do
	local x, z = side * 12, 3
	table.insert(Ride.TUFTS, { side = side, x = x * S, y = (Form.Head(x, z) or 26) * S, z = z * S })
end
Ride.TUFT = 9 -- studs
Ride.SLIDE = 6.5 -- seconds

-- ─── Stars ──────────────────────────────────────────────────────────────────────────

-- A shoal of three rings: the small ones swim close to her fur, the large ones far out. They rise and sink on their way.
function Ride.star(k: number, now: number): (number, number, number, number)
	local kind = (k - 1) % 3
	local way = if kind == 1 then -1 else 1
	local a = k / Ride.STARS * 2 * math.pi + way * now * (0.075 - 0.012 * kind)
	local wide = ({ 21, 27, 35 })[kind + 1]
	local x, z = cos(a) * wide, sin(a) * wide - 2
	local y = ({ 21, 17, 15 })[kind + 1] + 1.6 * sin(now * 0.5 + k * 1.7)
	if kind == 0 then
		y = max(y, (Form.Head(x, z) or 0) + 1.6)
	end
	return x * S, y * S, z * S, kind
end

-- ─── Who is carried ─────────────────────────────────────────────────────────────────

local function top(see: Any, now: number, ground: Ground, n: number): Vector3
	local x, z = Ride.seat(n)
	return Ride.head(see, now, ground) * Vector3.new(x, Ride.back(x, z) or 0, z)
end

function Ride.path(see: Any, row: Any, now: number, ground: Ground): (CFrame, number)
	local long = Ride.LONG[row.kind]
	local t = clamp(now - row.at, 0, long)
	local share = t / long
	local head = Ride.head(see, now, ground)
	local from = Vector3.new(row.x, row.y, row.z)
	local size = Ride.size(see, now)
	if row.kind == "rise" then
		-- Before her face, in a bow, as high as her eyes: they look at each other while the land falls away. At the end over her brow.
		local many = math.min(row.of or 1, 9)
		local a = if many > 1 then ((row.n - 1) % many / (many - 1) - 0.5) * 1.5 else 0.2
		local ring = 1 + (row.n - 1) // 9 * 0.16
		local s = size / 100
		-- Small she is far enough to be seen, large she is nearer than one would like: she outgrows every picture.
		local out = (30 * s + 10 + size * (0.42 - 0.27 * soft((t - 4) / 6))) * ring
		local float = 0.9 * sin(now * 2 + row.n * 1.9)
		local bow = head * Vector3.new(sin(a) * out, -10 * s + float + (row.n - 1) // 9 * 5, cos(a) * out)
		local over = head * Vector3.new(sin(a) * out * 0.6, 44 * s, cos(a) * out * 0.75)
		local seat = top(see, now, ground, row.n)
		local u = soft((t - 0.6) / 2.2)
		local at = from:Lerp(bow, u)
		local v = soft((t - 9.4) / 2.6)
		at = at:Lerp(over, v):Lerp(seat, v * v)
		local face = head.Position:Lerp(at + head.LookVector * -40, v)
		local flat = Vector3.new(face.X - at.X, 0, face.Z - at.Z)
		return if flat.Magnitude > 0.1 then CFrame.lookAt(at, at + flat) else CFrame.new(at), share
	elseif row.kind == "up" then
		-- Up her chest and over her nose, as a soap bubble rises.
		local seat = top(see, now, ground, row.n)
		local u = soft(share)
		local out = head * Vector3.new(0, 10 * S, 44 * S)
		local at = from:Lerp(out, soft(share * 1.45)):Lerp(seat, soft((share - 0.62) / 0.38))
		local flat = Vector3.new(head.X - at.X, 0, head.Z - at.Z)
		return if flat.Magnitude > 0.1 then CFrame.lookAt(at, at + flat) else CFrame.new(at), u
	end
	-- Down, each on a star of his own, in a wide bow to where he has looked.
	local to = Vector3.new(row.tx, ground(row.tx, row.tz), row.tz)
	local u = soft(share)
	local flat = from:Lerp(to, u)
	local high = from.Y
		+ (to.Y - from.Y) * (u ^ 1.25)
		+ 26 * sin(math.pi * math.min(1, share * 1.6)) * (1 - share)
	local at = Vector3.new(flat.X, max(high, to.Y), flat.Z)
		+ Vector3.new(1.4 * sin(now * 1.7), 0, 1.4 * cos(now * 1.3)) * (1 - u)
	local way = Vector3.new(to.X - from.X, 0, to.Z - from.Z)
	return if way.Magnitude > 0.1 then CFrame.lookAt(at, at + way) else CFrame.new(at), share
end

return Ride
