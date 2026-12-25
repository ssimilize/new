--!strict
--[[
	Look-out: which of the things that really are there now one can find from up here.

		LookOut.pick(seed, place, all) -> { sight }     at most SIGHTS of them, no two in one direction, the best mix
			sight = { id, kind, icon, x, z, up }         all = the same; kind = "task" "wild" "hill" "champion" "hole"
		LookOut.angle(place, sight) -> radians           0 = towards +z, as `turn` of a place
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local LookOut = {}

LookOut.SIGHTS = 6
LookOut.FINDS = 3
LookOut.NEAR, LookOut.FAR = 130, 760 -- studs: nearer one sees it anyway, further it is a dot
LookOut.APART = math.rad(20)
LookOut.PAUSE = 1 -- seconds between two finds the server believes: one has to turn round for the next; the phone tells them 1.2 apart
LookOut.STAY = 600 -- seconds for which a find stays marked
-- What is most wanted: the look-out is the guide to all the other things one can do.
local WORTH = { task = 5, hill = 3, wild = 3, champion = 2, hole = 2 }

export type Sight = { id: string, kind: string, icon: string, x: number, z: number, up: number }

function LookOut.angle(place: any, sight: any): number
	return math.atan2(sight.x - place.x, sight.z - place.z)
end

local function apart(a: number, b: number): number
	return math.abs((a - b + math.pi) % (2 * math.pi) - math.pi)
end

function LookOut.pick(seed: number, place: any, all: { Sight }): { Sight }
	local rng = Rng.new(seed)
	local rows: { any } = {}
	for _, sight in all do
		local far = math.sqrt((sight.x - place.x) ^ 2 + (sight.z - place.z) ^ 2)
		if far >= LookOut.NEAR and far <= LookOut.FAR then
			table.insert(rows, {
				sight = sight,
				angle = LookOut.angle(place, sight),
				worth = (WORTH[sight.kind] or 1) * (0.5 + rng:Next()),
			})
		end
	end
	local out: { Sight }, angles = {}, {}
	local had: { [string]: number } = {}
	while #out < LookOut.SIGHTS do
		local best, most = nil :: any, 0
		for _, row in rows do
			local free = not row.used
			for _, angle in angles do
				free = free and apart(angle, row.angle) >= LookOut.APART
			end
			-- each more of the same kind is worth less
			local worth = row.worth / (1 + (had[row.sight.kind] or 0) * 1.5)
			if free and worth > most then
				best, most = row, worth
			end
		end
		if not best then
			break
		end
		best.used = true
		had[best.sight.kind] = (had[best.sight.kind] or 0) + 1
		table.insert(out, best.sight)
		table.insert(angles, best.angle)
	end
	return out
end

return LookOut
