--!strict
--[[
	Yawn: way 29 (design/wild/WAYS.md). A yawn drifts from one sleeper to the next and reaches as far as the yawner is tall. Far off sits
	one that never sleeps, and between them the gaps are too wide: be the link yourself, or set a friend down there, big where the gap is wide.

		Yawn.reach(size) -> studs
		Yawn.steps(most) -> { studs }       the way from the first sleeper to the one that never sleeps, for somebody who can be this large at most
		Yawn.next(at, links, goal) -> i | nil      at = { x, z, size }, links = { { x, z, half?, slept? } }: whom this yawn takes: whoever is in
		                                    reach and nearest to the goal { x, z }, but never backwards
		Yawn.needs(x, z, links, goal) -> size | nil      how large somebody at x, z has to be to hand it on; nil: nobody can from there
		Yawn.seconds(far) -> s              so long it drifts        Yawn.night(hour) -> boolean

	A row of global.Chords.yawns, by the number of the run:
		{ land, goal = { key, x, z }, phase = "rest" | "yawn" | "drift" | "done", at, till, from = who, to = who | false, links = { who }, fails }
		who = { key?, user?, x, z, size, slept }       key = a body (wild, or somebody's friend), user = somebody who rides
]]

type Spot = { x: number, z: number }
type Link = { x: number, z: number, half: number?, slept: boolean?, size: number? }

local Yawn = {
	WAY = "yawn",
	LINES = { "orbiton", "aurowl", "tinselkit" },
	REACH = { 15, 40, 80, 160 },
	FORWARD = 4, -- studs it has to come nearer
	OPENS = 1.6, -- seconds from the mouth opening to the yawn
	LINGERS = 4, -- so long it hangs over the yawner and waits for somebody
	SPEED = 22, -- studs a second
	RESTS = 12, -- seconds until the last sleeper yawns again
	SLEEPS = 2.6, -- seconds the one that never sleeps needs, at the end
}

local sqrt, max, clamp = math.sqrt, math.max, math.clamp

function Yawn.reach(size: number): number
	return Yawn.REACH[clamp(size, 0, 3) + 1]
end

-- The first gap a horse bridges by itself: so one sees what a yawn does. Then a gap for somebody, then one for somebody large.
function Yawn.steps(most: number): { number }
	local function gap(size: number): number
		return 0.8 * Yawn.reach(1) + 0.8 * Yawn.reach(size)
	end
	return { 30, gap(clamp(most, 1, 2)), gap(clamp(most, 1, 3)) }
end

local function far(ax: number, az: number, bx: number, bz: number): number
	return sqrt((ax - bx) ^ 2 + (az - bz) ^ 2)
end

function Yawn.next(at: Link, links: { Link }, goal: Spot): number?
	local reach, best, index = Yawn.reach(at.size or 0), far(at.x, at.z, goal.x, goal.z) - Yawn.FORWARD, nil
	for i, link in links do
		local left = far(link.x, link.z, goal.x, goal.z)
		if
			not link.slept
			and left <= best
			and far(at.x, at.z, link.x, link.z) <= reach + (link.half or 0)
		then
			best, index = left, i
		end
	end
	return index
end

function Yawn.needs(x: number, z: number, links: { Link }, goal: Spot): number?
	for size = 0, 3 do
		if Yawn.next({ x = x, z = z, size = size }, links, goal) then
			return size
		end
	end
	return nil
end

function Yawn.seconds(way: number): number
	return max(0.8, way / Yawn.SPEED)
end

function Yawn.night(hour: number): boolean
	return hour >= 20 or hour < 5
end

return Yawn
