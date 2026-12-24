--!strict
--[[
	Lift: the goldfish in the jar of the axolotl sighs a bubble every eight beats. It grows on the floor beside his mouth, waits a little,
	and a kitten who stands in it is carried up: through the jelly, round the head of the axolotl, and down between her feathers, from where
	one sees the whole ring with the face in it. A press lets the bubble burst, wherever it is.
	Places are studs in the frame of the jar: its middle, its front +z, y over its plate.

	  Lift.bubble(beat) -> size 0..1, waits     how large the one on the floor is; waits = one can get in just now
	  Lift.inside(x, y, z) -> boolean           does a kitten there stand in it?
	  Lift.path(u, top) -> x, y, z              u 0..1 of the ride; top = where the head ends
	  Lift.share(began, beat) -> u              1 = there
]]

local Lift = {
	EVERY = 8,
	GROWS = 2,
	STAYS = 7, -- beats of eight; then it goes up without her
	SPOT = { x = -28, z = 0 }, -- before his mouth
	R = 4.6,
	RIDE = 20, -- beats
	OVER = 4, -- she is let go so high over the head
	STARS = 10, -- the first look of the day
	HIGH = 90, -- studs over the plate: who is there has come by the bubble, or by something better
}

function Lift.bubble(beat: number): (number, boolean)
	local p = beat % Lift.EVERY
	if p < Lift.GROWS then
		local u = p / Lift.GROWS
		return u * (2 - u), false
	end
	return if p < Lift.STAYS then 1 else 0, p < Lift.STAYS
end

function Lift.inside(x: number, y: number, z: number): boolean
	local spot = Lift.SPOT
	return y < Lift.R * 2 and (x - spot.x) ^ 2 + (z - spot.z) ^ 2 < Lift.R * Lift.R
end

function Lift.share(began: number, beat: number): number
	return math.clamp((beat - began) / Lift.RIDE, 0, 1)
end

-- Through these, evenly in studs and round at the corners.
local function points(top: number): { { number } }
	local spot = Lift.SPOT
	return {
		{ spot.x, 1, spot.z },
		{ spot.x - 3, 26, 6 },
		{ spot.x - 8, 48, 16 },
		{ -58, 60, 34 },
		{ -70, 78, 56 },
		{ -44, 100, 84 },
		{ 0, top + 2, 88 },
		{ 0, top + 18, 50 },
		{ 0, top + Lift.OVER, 0 },
	}
end

local function curve(list: { { number } }, n: number, v: number): (number, number, number)
	local a, b = list[math.max(1, n - 1)], list[n]
	local c, d = list[n + 1], list[math.min(#list, n + 2)]
	local out = { 0, 0, 0 }
	for i = 1, 3 do
		out[i] = 0.5
			* (
				2 * b[i]
				+ (c[i] - a[i]) * v
				+ (2 * a[i] - 5 * b[i] + 4 * c[i] - d[i]) * v * v
				+ (3 * b[i] - a[i] - 3 * c[i] + d[i]) * v * v * v
			)
	end
	return out[1], out[2], out[3]
end

function Lift.path(u: number, top: number): (number, number, number)
	local list = points(top)
	-- It sets out slowly and arrives slowly.
	local s = u * u * (3 - 2 * u) * 0.5 + u * 0.5
	local whole, legs = 0, {}
	for n = 1, #list - 1 do
		local p, q = list[n], list[n + 1]
		legs[n] = math.sqrt((p[1] - q[1]) ^ 2 + (p[2] - q[2]) ^ 2 + (p[3] - q[3]) ^ 2)
		whole += legs[n]
	end
	local far = s * whole
	for n, leg in legs do
		if far <= leg or n == #legs then
			return curve(list, n, math.min(1, far / leg))
		end
		far -= leg
	end
	error("no path")
end

return Lift
