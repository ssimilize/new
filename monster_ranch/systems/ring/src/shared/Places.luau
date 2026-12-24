--!strict
--[[
	Places: where everybody stands in the picture of a fight and where the lens is. Pure numbers, so a spec can measure the
	picture. Found and measured in labs/ring.

	THE GROUP PHOTO. Small ones stand in the front row, big ones at the back. Every size has its own row, so far from the
	lens that this size always takes the same share of the picture (SHARE), whoever stands beside it: a kitten a third, a
	horse half, a house two thirds, a hill nearly all of it: every face is in the picture, that is where the joke is. So the size on the screen says the size, although the
	bodies are 48 to 1. The lens never turns to a side and never zooms: between two pairs it only rises, sinks and nods.
	Mine is always left, the other one always right. Of two equal ones mine stands nearer.

	Space: the lens stands over 0, 0, 0 and looks along -z; Stand.luau lays this space into the land. Sizes are 0 to 3.

		Places.home(who, mine, its, seat?) -> Vector3, turn   who = "me" | "it"; turn in degrees, 0 = looks at the lens, positive =
		                                                      towards the right; seat 1 to 3 = a friend who fights beside me
		Places.lens(mine, its) -> { y, z, pitch }             Places.hero() -> Vector3, turn     she who plays, on foot
		Places.see(lens, point, aspect) -> x, y, away         -1 to 1 over the picture, y up
		Places.after(lens, share, near) -> lens               the lens gives way: it looks up and steps back. share 0 to 1; near = how far the
		                                                      nearer of the two is
		Places.much(lens, heads, near) -> share               so much of it is needed to keep these points in the picture
		Places.box(who, mine, its, aspect) -> { left, right, top, bottom, share }    share = height, 1 = the picture
		Places.deep(size) -> how far this row is away
]]

local Big = require(game:GetService("ReplicatedStorage").Content.Big)

export type Lens = { y: number, z: number, pitch: number }

local Places = {}

Places.WIDE = 0.72 -- how wide a body is, of its height, seen half from the side
Places.FOV = 55
Places.PHONE = 568 / 320 -- the narrowest screen: across is measured on this one

local SHARE = { 0.34, 0.5, 0.68, 0.92 }
local T = math.tan(math.rad(Places.FOV / 2))
Places.WEDGE = T -- half the height of the picture, one stud from the lens
local ACROSS = { me = -0.56, it = 0.2 } -- share of half the small picture (the ladder has the lower right corner)
local FACE = { 46, 44, 40, 34 } -- how far each turns from the lens to the other one: 90 = from the side, 0 = full face
local EYES = 0.6 -- the lens stands so high, of the smaller one's height, but never above HIGH
local HIGH = 9
-- How far the lens looks up, for mine (row) against its (column).
local NOD = {
	{ -1, 3, 10.5, 15 },
	{ 3, 2.5, 10, 13.5 },
	{ 10.5, 10, 9.5, 15 },
	{ 15, 13.5, 15, 16 },
}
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
		away *= if me then 0.94 else 1.14
	end
	local across = if me then ACROSS.me else ACROSS.it
	if seat then
		across += SEATS[seat][1]
		away *= SEATS[seat][2]
	end
	local face = FACE[size + 1]
	return Vector3.new(across * T * Places.PHONE * away, 0, -away), if me then face else -face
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
