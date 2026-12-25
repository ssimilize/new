--!strict
--[[
	Places: where everybody stands in the picture of a fight and where the lens is. Pure numbers, so a spec can measure the
	picture. Found and measured in labs/ring.

	THE GROUP PHOTO. Small ones stand in the front row, big ones at the back. Every size has its own row, so far from the
		lens that this size always takes the same share of the picture (SHARE), whoever stands beside it: a kitten a quarter, a
	horse a third, a house half, a hill three quarters. So the size on the screen says the size, although the
	bodies are 48 to 1. The lens never turns to a side and never zooms: between two pairs it only rises, sinks and nods.
	Measured to the top of the HEAD (head): a crown, a flame or a wing may leave the picture, the eyes never do; that is where the joke
	is. And it is the face that stands in the row, not the feet: a long one stands a little farther back.

	Mine is always left, the other one always right. Of two equal ones mine stands nearer.

	Space: the lens stands over 0, 0, 0 and looks along -z; Stand.luau lays this space into the land. Sizes are 0 to 3.

		Places.home(who, mine, its, seat?) -> Vector3, turn   who = "me" | "it"; turn in degrees, 0 = looks at the lens, positive =
		                                                      towards the right; seat 1 to 3 = a friend who fights beside me
		Places.lens(mine, its) -> { y, z, pitch }             Places.hero() -> Vector3, turn     she who plays, on foot
		Places.see(lens, point, aspect) -> x, y, away         -1 to 1 over the picture, y up
		Places.roof(lens, away, top) -> y                     so high ends something at this distance whose top is seen at `top`
		Places.after(lens, share, near) -> lens               the lens gives way: it looks up and steps back. share 0 to 1; near = how far the
		                                                      nearer of the two is
		Places.much(lens, heads, near) -> share               so much of it is needed to keep these points in the picture
						Places.glass(who, size, other, seat) -> at, turn      where its body of glass stands
		Places.gaze(at, to, turn) -> Vector3                  who has its eyes at `at` and turns its body by `turn` looks there, to see the
		                                                      other one at `to`: as actors do, never so far that its face leaves the picture
		Places.box(who, mine, its, aspect) -> { left, right, top, bottom, share }    share = height, 1 = the picture
				Places.deep(size) -> how far this row is away
		Places.head(data?, leg?) -> { fit, back, eyes, ahead }    of a body (its row in content/pets): so much larger it is built that its head ends
		                                                      where its size ends, so far it stands back, there are its eyes; shares of its height

]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)

export type Lens = { y: number, z: number, pitch: number }

local Places = {}

Places.WIDE = 0.72 -- how wide a body is, of its height, seen half from the side
Places.FOV = 55
Places.PHONE = 568 / 320 -- the narrowest screen: across is measured on this one

local SHARE = { 0.28, 0.38, 0.52, 0.76 } -- design/DECISIONS.md, R3
local T = math.tan(math.rad(Places.FOV / 2))
Places.WEDGE = T -- half the height of the picture, one stud from the lens
-- Share of half the small picture (the ladder has the lower right corner). A big one of mine stands farther in, or its eyes would leave
-- it on the left.
local ACROSS = { me = { -0.54, -0.54, -0.5, -0.42 }, it = 0.12 }
local FACE = { 46, 44, 40, 34 } -- how far each turns from the lens to the other one: 90 = from the side, 0 = full face
local EYES = 0.6 -- the lens stands so high, of the smaller one's height, but never above HIGH
local HIGH = 9
-- How far the lens looks up, for mine (row) against its (column): from the lower one's feet to the higher one's eyes, in the middle.
local NOD = {
	{ 0.5, 6.5, 11, 16 },
	{ 6.5, 0, 7.5, 14.5 },
	{ 11, 7.5, 7, 15 },
	{ 16, 14.5, 15, 19.5 },
}
local AHEAD = 0.18 -- so far in front of its place is a face at most, of its height
-- She herself, on foot at the left edge, in front of the house and behind the kitten.
Places.HERO = { across = -0.9, away = 13, turn = 118 }

-- Friends beside me: farther out and a little behind, so that their faces look out between.
local SEATS = { { -0.3, 1.16 }, { -0.06, 1.3 }, { -0.5, 1.42 } }

local function studs(size: number): number
	return Big.SIZES[size + 1].studs
end
Places.studs = studs

function Places.deep(size: number): number
	return studs(size) / (SHARE[size + 1] * 2 * T)
end

function Places.lens(mine: number, its: number): Lens
	return {
		y = math.min(HIGH, studs(math.min(mine, its)) * EYES),
		z = 0,
		pitch = NOD[mine + 1][its + 1],
	}
end

function Places.home(who: string, mine: number, its: number, seat: number?): (Vector3, number)
	local me = who == "me"
	local size = if me then mine else its
	local away = Places.deep(size)
	if mine == its then
		away *= if me then 0.98 else 1.04
	end
	local across = if me then ACROSS.me[size + 1] else ACROSS.it

	if seat then
		across += SEATS[seat][1]
		away *= SEATS[seat][2]
	end
	local face = FACE[size + 1]
	return Vector3.new(across * T * Places.PHONE * away, 0, -away), if me then face else -face
end

-- Where the body of glass of this one stands (a sky of prism): to the right of whoever has left it, a step behind. There is room between
-- the two for mine, and before the ladder for the other one's.
function Places.glass(who: string, size: number, other: number, seat: number?): (Vector3, number)
	local at, turn =
		Places.home(who, if who == "me" then size else other, if who == "me" then other else size, seat)
	local back = 1.22
	return Vector3.new(at.X * back + 0.33 * T * Places.PHONE * -at.Z * back, 0, at.Z * back), turn
end

-- Both stand in rows, often far behind each other: whoever really looked at the other one would show us the back of its head. So the
-- eyes go towards it, but the face stays half turned to the lens; farther only where the body itself is turned farther (nose to nose).
local ASIDE, UPWARDS = 50, 28 -- degrees from the way to the lens
function Places.gaze(at: Vector3, to: Vector3, turn: number): Vector3
	local way = to - at
	local flat = math.sqrt(way.X ^ 2 + way.Z ^ 2)
	local front = math.atan2(-at.X, -at.Z)
	local off = (math.atan2(way.X, way.Z) - front + math.pi) % (2 * math.pi) - math.pi
	local most = math.rad(math.max(ASIDE, math.abs(turn)))
	local yaw = front + math.clamp(off, -most, most)
	local up = math.clamp(math.atan2(way.Y, flat), -math.rad(UPWARDS), math.rad(UPWARDS))
	local far = math.max(1, way.Magnitude)
	return at + Vector3.new(math.sin(yaw) * math.cos(up), math.sin(up), math.cos(yaw) * math.cos(up)) * far
end

-- A body that is 1 tall by its rig is not 1 tall for the eye: a manta floats, a fire has flames, the yeti is 1.6. In the ring everybody of
-- a size stands equally tall: by the top of its head, and by half of what sticks out above that. (labs/ring, Places.fit)
function Places.head(data: any?, leg: number?): { fit: number, back: number, eyes: number, ahead: number }
	local marks = data and data.marks
	if not marks then
		return { fit = 1, back = 0, eyes = 0.72, ahead = 0.18 } -- an old body says 1 and means it
	end
	local floats = (data.hover or 0) * (leg or data.leg or 0.28)
	local crown, top = marks.crown[2], (data.high or data.bodyHigh)[2]
	local fit = math.clamp(1 / (floats + crown + 0.45 * math.max(0, top - crown)), 0.5, 1.3)
	local eye = marks.eyes and marks.eyes[1] or marks.mouth
	local ahead = math.max(0, -eye[3] * fit)
	return {
		fit = fit,
		back = math.max(0, ahead - AHEAD),
		eyes = (eye[2] + floats) * fit,
		ahead = math.min(ahead, AHEAD),
	}
end

function Places.hero(): (Vector3, number)
	local hero = Places.HERO
	return Vector3.new(hero.across * T * Places.PHONE * hero.away, 0, -hero.away), hero.turn
end

function Places.see(lens: Lens, point: Vector3, aspect: number): (number, number, number)
	local p = math.rad(lens.pitch)
	local y, z = point.Y - lens.y, lens.z - point.Z
	local away = z * math.cos(p) + y * math.sin(p)
	local up = y * math.cos(p) - z * math.sin(p)
	return point.X / (away * T * aspect), up / (away * T), away
end

function Places.roof(lens: Lens, away: number, top: number): number
	return lens.y + (lens.z + away) * math.tan(math.rad(lens.pitch) + math.atan(top * T))
end

-- Who jumps high in the back row jumps out of the picture. Up with the lens; and a step back, so that small feet in front stay in it.
local NODS, STEPS, TOP = 5, 0.7, 0.94 -- degrees; share of the way to the nearer one; where a head has to stay below
Places.BACK = 8 -- studs, never farther back: Stand keeps so much free behind the lens
function Places.after(lens: Lens, share: number, near: number): Lens
	return {
		y = lens.y,
		z = lens.z + math.min(STEPS * near, Places.BACK) * share,
		pitch = lens.pitch + NODS * share,
	}
end

function Places.much(lens: Lens, heads: { Vector3 }, near: number): number
	local share = 0
	for _, head in heads do
		while share < 1 do
			local _, y = Places.see(Places.after(lens, share, near), head, 1)
			if y <= TOP then
				break
			end
			share = math.min(1, share + 0.05)
		end
	end
	return share
end

function Places.box(who: string, mine: number, its: number, aspect: number): any
	local at = Places.home(who, mine, its)
	local size = studs(if who == "me" then mine else its)
	local lens = Places.lens(mine, its)
	local half = size * Places.WIDE / 2
	local left = Places.see(lens, at - Vector3.new(half, 0, 0), aspect)
	local right = Places.see(lens, at + Vector3.new(half, 0, 0), aspect)
	local _, bottom = Places.see(lens, at, aspect)
	local _, top = Places.see(lens, at + Vector3.new(0, size, 0), aspect)
	return { left = left, right = right, top = top, bottom = bottom, share = (top - bottom) / 2 }
end

return Places
