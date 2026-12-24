--!strict
--[[
	Places: where everybody stands in the ring and where the lens is. Pure numbers, so a spec can measure the picture.

	THE GROUP PHOTO. Small ones stand in the front row, big ones at the back. Every size has its own row, so far from the
	lens that this size always takes the same share of the picture (SHARE), whoever stands beside it: a kitten 30 %,
	a horse 40 %, a house half, a hill 70 to 80 %. The step from house to hill is the widest: they are the easiest to mix up. So the size on the screen says the size, although the
	bodies are 48 to 1. The lens never turns to a side and never zooms: between two pairs it only rises, sinks and nods
	(lens). The horizon stays level and nothing swings; what changes is the monsters.
	Mine is always left, the wild one always right. Of two equal ones mine stands nearer.

	Space: the lens stands over 0, 0, 0 and looks along -z.

		Places.use(hill)                                  another height of the hill (96), for trying
		Places.home(who, mine, wild) -> Vector3, turn     who = "me" | "it"; turn in degrees, 0 = looks at the lens,
		                                                  positive = towards the right of the picture
		Places.lens(mine, wild) -> { y, z, pitch }
		Places.see(lens, point, aspect) -> x, y, away     -1 to 1 over the picture, y up
		Places.box(who, mine, wild, aspect) -> { left, right, top, bottom, share }    share = height, 1 = the picture
]]

export type Lens = { y: number, z: number, pitch: number }

local Places = {}

Places.SIZES = { 2, 8, 26, 96 } -- content/Big: studs
Places.WIDE = 0.72 -- how wide a body is, of its height, seen half from the side
Places.FOV = 55
Places.PHONE = 568 / 320 -- the narrowest screen: across is measured on this one
Places.DEPTH = 0.3 -- so far in front of its place is its face, of its height: that much nearer to the lens
Places.SHARE = { 0.28, 0.36, 0.46, 0.64 } -- measured at its place; the face is nearer, so it looks a fifth larger

local T = math.tan(math.rad(Places.FOV / 2))
local rows: { number } = {}
local ACROSS = { -0.54, 0.28 } -- share of half the small picture: mine, the wild one (the thumb has the right edge)
local FACE = { 46, 44, 40, 34 } -- how far each turns from the lens to the other one: 90 = from the side, 0 = full face
local EYES = 0.45 -- the lens stands so high, of the smaller one's height, but never above HIGH
local HIGH = 8
-- How far the lens looks up, for mine (row) against its (column).
local NOD = {
	{ -1, 3, 8, 16 },
	{ 3, 2, 7, 15 },
	{ 8, 7, 6, 14 },
	{ 16, 15, 14, 15 },
}
Places.NOD = NOD

function Places.use(hill: number)
	Places.SIZES[4] = hill
	for size, studs in Places.SIZES do
		rows[size] = studs / (Places.SHARE[size] * 2 * T)
	end
end
Places.use(Places.SIZES[4])

function Places.row(size: number): number
	return rows[size]
end

function Places.lens(mine: number, wild: number): Lens
	return {
		y = math.min(HIGH, Places.SIZES[math.min(mine, wild)] * EYES),
		z = 0,
		pitch = NOD[mine][wild],
	}
end

function Places.home(who: string, mine: number, wild: number): (Vector3, number)
	local me = who == "me"
	local size = if me then mine else wild
	local away = rows[size]
	if mine == wild then
		away *= if me then 0.94 else 1.14
	end
	local x = ACROSS[if me then 1 else 2] * T * Places.PHONE * away
	return Vector3.new(x, 0, -away), if me then FACE[size] else -FACE[size]
end

-- A body that is 1 tall by its rig is not 1 tall for the eye: a manta floats, a fire has flames, the yeti is 1.6. In the ring
-- everybody of a size stands equally tall: by the top of its head, and by half of what sticks out above that.
function Places.fit(crown: number, top: number, floats: number): number
	return math.clamp(1 / (floats + crown + 0.45 * math.max(0, top - crown)), 0.5, 1.3)
end

function Places.see(lens: Lens, point: Vector3, aspect: number): (number, number, number)
	local p = math.rad(lens.pitch)
	local y, z = point.Y - lens.y, lens.z - point.Z
	local away = z * math.cos(p) + y * math.sin(p)
	local up = y * math.cos(p) - z * math.sin(p)
	return point.X / (away * T * aspect), up / (away * T), away
end

function Places.box(who: string, mine: number, wild: number, aspect: number): any
	local at = Places.home(who, mine, wild)
	local size = Places.SIZES[if who == "me" then mine else wild]
	local lens = Places.lens(mine, wild)
	local half = size * Places.WIDE / 2
	local left = Places.see(lens, at - Vector3.new(half, 0, 0), aspect)
	local right = Places.see(lens, at + Vector3.new(half, 0, 0), aspect)
	local _, bottom = Places.see(lens, at, aspect)
	local _, top = Places.see(lens, at + Vector3.new(0, size, size * Places.DEPTH), aspect)
	return { left = left, right = right, top = top, bottom = bottom, share = (top - bottom) / 2 }
end

return Places
