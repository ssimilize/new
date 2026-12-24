--[[
	Flight: where the eye is round Big Mama. First her face, asleep, over the whole picture, and somebody tiny on her brow who waves;
	when both her eyes are open over one ear, and down behind her head into the ring of drums: from there one steers.

		Flight.first(t) -> from, goal, fov          seconds of the film; from and goal in shares of her height, as she stands: her feet are
		                                            zero, -z is where she looks
		Flight.aboard(t, from, goal, fov) -> ...    she has just become a hill: from where the picture stood to the seat
		Flight.LONG, Flight.ABOARD                  how long the two take; afterwards they stay at the seat

	The seat is the only free place behind her head: in the ring of drums, 38 studs wide and 15 behind her ears. Behind the ring come
	her quills and the castle on her tail; lower than this her neck hides the one on the tip of her crown. He is in the middle, a
	seventh of the picture high, the tips of her ears below on both sides, no drum. With another body the numbers (each point
	against her outline) and the scene story/wake have to be looked at again.
]]

local V = Vector3.new

export type Row = { at: number, from: Vector3, goal: Vector3, fov: number }

local HIM = V(0, 1.11, -0.37)
local EAR = { from = V(0.33, 1.26, -0.43), goal = HIM, fov = 54 }
local OUT = { from = V(1, 1.38, -0.2), goal = V(0, 1, -0.36), fov = 56 } -- round her quills and drums, not through them
local RING = { from = V(0.05, 1.215, -0.2), goal = V(0, 1.05, -0.8), fov = 62 }
local SEAT = { from = V(0, 1.215, -0.06), goal = V(0, 0.75, -2), fov = 60 }

local function row(at: number, one: any): Row
	return { at = at, from = one.from, goal = one.goal, fov = one.fov }
end

local FIRST: { Row } = {
	{ at = 0, from = V(0.1, 0.8, -1.32), goal = V(0, 0.915, -0.42), fov = 41 },
	{ at = 1.35, from = V(0.15, 0.85, -1.18), goal = V(0, 0.94, -0.42), fov = 43 },
	row(2.4, EAR),
	row(3.05, RING),
	row(3.5, SEAT),
}

local Flight = { LONG = 3.5, ABOARD = 2.1 }

-- Through all points without a corner; it stands still at both ends.
local function along(rows: { Row }, t: number): (Vector3, Vector3, number)
	local n = #rows
	if t <= rows[1].at then
		return rows[1].from, rows[1].goal, rows[1].fov
	elseif t >= rows[n].at then
		return rows[n].from, rows[n].goal, rows[n].fov
	end
	local i = 1
	while rows[i + 1].at < t do
		i += 1
	end
	local a, b = rows[i], rows[i + 1]
	local long = b.at - a.at
	local u = (t - a.at) / long
	local function speed(at: number, name: string): Vector3
		local before, after = rows[at - 1], rows[at + 1]
		if not before or not after then
			return Vector3.zero
		end
		return ((after :: any)[name] - (before :: any)[name]) / (after.at - before.at)
	end
	local u2, u3 = u * u, u * u * u
	local function point(name: string): Vector3
		return (a :: any)[name] * (2 * u3 - 3 * u2 + 1)
			+ speed(i, name) * (long * (u3 - 2 * u2 + u))
			+ (b :: any)[name] * (3 * u2 - 2 * u3)
			+ speed(i + 1, name) * (long * (u3 - u2))
	end
	local even = u2 * (3 - 2 * u)
	return point("from"), a.goal:Lerp(b.goal, even), a.fov + (b.fov - a.fov) * even
end

function Flight.first(t: number): (Vector3, Vector3, number)
	return along(FIRST, t)
end

function Flight.aboard(t: number, from: Vector3, goal: Vector3, fov: number): (Vector3, Vector3, number)
	return along({
		{ at = 0, from = from, goal = goal, fov = fov },
		row(0.6, OUT),
		row(1.2, EAR),
		row(1.65, RING),
		row(2.1, SEAT),
	}, t)
end

return Flight
