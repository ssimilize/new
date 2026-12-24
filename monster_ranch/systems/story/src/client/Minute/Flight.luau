--[[
	Flight: where the eye is round Big Mama. First her face, asleep, over the whole picture, and somebody tiny on her brow who waves;
	then close to the one eye that opens under him, half the picture high; when both are open over one ear, and down behind her head
	into the ring of drums: from there one steers.

		Flight.first(t) -> from, goal, fov          seconds of the film; from and goal in shares of her height, as she stands: her feet are
		                                            zero, -z is where she looks
		Flight.aboard(t, from, goal, fov) -> ...    she has just become a hill: from where the picture stood to the seat
		Flight.wade(t) -> ...                       from the seat round to her side, low over the water, up to him, and back
		Flight.LONG, Flight.ABOARD, Flight.WADE     how long they take; afterwards they stay at the seat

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
	{ at = 0, from = V(-0.04, 0.875, -1.01), goal = V(0, 0.906, -0.448), fov = 41 },
	{ at = 0.45, from = V(-0.02, 0.88, -0.99), goal = V(0, 0.906, -0.448), fov = 41 },
	{ at = 0.95, from = V(0.155, 0.925, -0.785), goal = V(0.06, 0.902, -0.448), fov = 40 },
	{ at = 1.75, from = V(0.165, 0.935, -0.765), goal = V(0.058, 0.904, -0.448), fov = 39 },
	row(2.65, EAR),
	row(3.3, RING),
	row(3.75, SEAT),
}

-- She wades: her feet are 0.28 of her height below the water.
local LOW = { from = V(1.17, 0.45, -1.1), goal = V(0, 0.76, -0.24), fov = 51 }
local WADES: { Row } = {
	row(0, SEAT),
	row(0.35, RING),
	row(0.7, EAR),
	row(1.25, LOW),
	{ at = 2.1, from = V(1.05, 0.5, -1.14), goal = V(0, 0.8, -0.28), fov = 49 },
	{ at = 3.1, from = V(0.62, 1.01, -1.14), goal = V(0, 0.985, -0.42), fov = 38 },
	{ at = 3.6, from = V(0.6, 1.03, -1.1), goal = V(0, 0.99, -0.42), fov = 37 },
	row(4.4, EAR),
	row(4.95, RING),
	row(5.4, SEAT),
}

local Flight = { LONG = 3.75, ABOARD = 2.1, WADE = 5.4 }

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

function Flight.wade(t: number): (Vector3, Vector3, number)
	return along(WADES, t)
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
