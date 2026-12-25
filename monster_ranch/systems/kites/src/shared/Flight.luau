--!strict
--[[
	Flight: one monster on one rope. The same numbers on the server, which decides, and on every screen, which shows them in the same frame as the
	thumb. Lengths from her place on the hill: x to the right of the way the wind blows, y up from her hand's ground, out = ahead.

	  Flight.new(t, phase?) -> kite    { x, y, out, vx, vy, vout, mode = "fly" | "snap", since, strain, tail = n, sheep = false }
	  Flight.step(kite, dt, t, size, at, gusts, lag?, up?) -> strain 0..1     at = where she stands, to the side; lag: more patience
	                                  (server); up = Wind.feast, 0..1
	  Flight.snap(kite, t, hay)        the rope is off: it goes to the heap `hay` and comes back by itself
	  Flight.touches(kite, size, x, y, more?) -> boolean                       does what is there hang on now? more = studs of patience
	  Flight.laid(kite, size) -> nil | "gently" | "bump"                        its feet are on the ground: how did it come down?
	  Flight.flies(kite) -> boolean    on its rope; else it is in the hay or on its way back
	  Flight.phase(place) -> phase
	  Flight.LOST                      seconds from the snap until it is on its rope again
]]
local Config = require(script.Parent.Config)
local Wind = require(script.Parent.Wind)

export type Kite = {
	phase: number, -- so that two beside each other do not dance in step
	x: number,
	y: number,
	out: number,
	vx: number,
	vy: number,
	vout: number,
	mode: string,
	since: number,
	strain: number,
	tail: number,
	sheep: boolean,
	fell: number, -- the fastest it has come down since it was last high
	hay: { number }?,
	from: { number }?,
}

local Flight = {}
local S = Config.SNAPS
Flight.LOST = S.sails + S.hay + S.back
local SLICE = 1 / 60
local sin, max, min, abs, clamp = math.sin, math.max, math.min, math.abs, math.clamp

function Flight.new(t: number, phase: number?): Kite
	return {
		phase = phase or 0,
		x = 0,
		y = 3,
		out = 8,
		vx = 0,
		vy = 14,
		vout = 8,
		mode = "fly",
		since = t,
		strain = 0,
		tail = 0,
		sheep = false,
		fell = 0,
	}
end

-- Two beside each other do not dance in step.
function Flight.phase(place: number): number
	return place * 1.7
end

function Flight.flies(kite: Kite): boolean
	return kite.mode == "fly"
end

function Flight.snap(kite: Kite, t: number, hay: { number })
	kite.mode, kite.since, kite.strain = "snap", t, 0
	kite.hay, kite.from = hay, { kite.x, kite.y, kite.out }
end

-- Away in a high bow, into the heap, and back in three hops.
local function lost(kite: Kite, t: number)
	local from, hay = kite.from :: { number }, kite.hay :: { number }
	local gone = t - kite.since
	if gone < S.sails then
		local u = gone / S.sails
		kite.x = from[1] + (hay[1] - from[1]) * u
		kite.out = from[3] + (hay[2] - from[3]) * u
		kite.y = from[2] * (1 - u) + 2 * u + 13 * 4 * u * (1 - u)
	elseif gone < S.sails + S.hay then
		kite.x, kite.out, kite.y = hay[1], hay[2], 2
	else
		local u = min(1, (gone - S.sails - S.hay) / S.back)
		kite.x, kite.out = hay[1] * (1 - u), hay[2] + (8 - hay[2]) * u
		kite.y = 1 + 5 * abs(sin(u * math.pi * 3))
	end
	kite.vx, kite.vy, kite.vout = 0, 0, 0
end

local function slice(
	kite: Kite,
	dt: number,
	t: number,
	size: number,
	at: number,
	force: number,
	need: number,
	lag: number,
	up: number
)
	local row = Config.SIZES[size + 1]
	local calm = 1 / (1 + Config.CALMS * kite.tail)
	-- Where it wants to be: a gust pushes what is small up and away, what is large it only leans on.
	local lift = (force - 1) * (if size == 0 then 5 elseif size == 1 then 3 else 0.8)
	local y = row.high
		+ lift
		+ up * Config.FEAST.high
		- (if kite.sheep and size < 3 then Config.WEIGHS else 0)
	local x = at
		+ row.swings * (0.4 + 0.6 * calm) * sin(t * row.beat + kite.phase)
		+ row.shakes * calm * (sin(t * 9.1) + 0.7 * sin(t * 14.3 + 1))
	y += row.shakes * calm * 0.8 * sin(t * 11.7 + 2) + 0.35 * sin(t * 1.1 + kite.phase)
	local ay = row.pace * row.pace * (y - kite.y) - 2 * row.calm * row.pace * kite.vy
	local ax = row.side * row.side * (x - kite.x) - 1.5 * row.side * kite.vx
	local ao = 6 * (row.out + up * Config.FEAST.out - kite.out) - 4.4 * kite.vout
	kite.vy += ay * dt
	kite.vx += ax * dt
	kite.vout += ao * dt
	kite.y += kite.vy * dt
	kite.x += kite.vx * dt
	kite.out += kite.vout * dt
	if kite.y > (Config.LANES[1] + Config.LANES[2]) / 2 + 1 then
		kite.fell = 0
	end
	kite.fell = max(kite.fell, -kite.vy)
	if need > row.holds then
		kite.strain += dt / (Config.GRACE + lag + Config.TAILED * min(kite.tail, Config.SHOWN))
	else
		kite.strain = max(0, kite.strain - dt * 3)
	end
end

function Flight.step(
	kite: Kite,
	dt: number,
	t: number,
	size: number,
	at: number,
	gusts: { Wind.Gust },
	lag: number?,
	up: number?
): number
	if kite.mode == "snap" then
		if t - kite.since < Flight.LOST then
			lost(kite, t)
			return 0
		end
		kite.mode, kite.y, kite.vy, kite.since, kite.fell = "fly", 3, 12, t, 0
	end
	local force = Wind.force(gusts, t)
	local gust = Wind.now(gusts, t)
	local n = clamp(math.ceil(dt / SLICE), 1, 30)
	for i = 1, n do
		slice(
			kite,
			dt / n,
			t - dt + dt * i / n,
			size,
			at,
			force,
			if gust then gust.need else 0,
			lag or 0,
			up or 0
		)
	end
	return min(1, kite.strain)
end

function Flight.touches(kite: Kite, size: number, x: number, y: number, more: number?): boolean
	local row = Config.SIZES[size + 1]
	return kite.mode == "fly"
		and row.wide > 0
		and abs(kite.x - x) < row.wide + (more or 0)
		and abs(kite.y - y) < row.tall + (more or 0)
end

function Flight.laid(kite: Kite, size: number): string?
	if kite.mode ~= "fly" or size < 2 or kite.y > Config.LAID then
		return nil
	end
	return if kite.fell > Config.GENTLE then "bump" else "gently"
end

return Flight
