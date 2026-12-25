--!strict
--[[
	Seek: the game of this land. She wakes, counts with her eyes shut, and then she seeks: her look lies on the quilt as a pool of light and wanders.
	Whoever stands still beside something as large as herself passes for it. Pull her whisker for a small round; once a week she cannot stop laughing
	and everybody in the land plays.

	  Seek.phase(round, now) -> phase, into it, left        round = { kind = "small" | "week", began = unix }
	                                                        "laugh" | "slope" (shared/Slope) | "count" | "seek" | "over" | "done"
	  Seek.look(into) -> n, "moves" | "lies" | "lifts"      in "seek": which look it is, and whether the light lies there already
	  Seek.weekly(unix) -> began | nil                      the wonder of this land (content/Wonders), once it has begun
	  Seek.hides(rows, height) -> { { x, z, wide, tall } }  what of the land somebody can stand beside
	  Seek.passes(size, x, z, hides) -> hide | nil          she is taken for this, or for something behind it
	  Seek.sit(state, dt, x, z) -> "soon" | "giggle" | nil  too long in one place and one has to laugh; the second time (state.laughs) no
	                                                        hiding place helps any more
	  Seek.left(state) -> seconds                           until she has to laugh if she stays where she is
	  Seek.stars(round, survived, looks, found) -> n
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Wonders = require(ReplicatedStorage.Content.Wonders)
local Config = require(script.Parent.Config)
local SEEK = Config.SEEK

local Seek = {}

type Round = { kind: string, began: number }
type Hide = { x: number, z: number, wide: number, tall: number }

local PHASES = { "laugh", "slope", "count", "seek", "over" }

function Seek.phase(round: Round, now: number): (string, number, number)
	local t = now - round.began
	for i, phase in PHASES do
		local long = SEEK.rounds[round.kind][i]
		if t < long then
			return phase, t, long - t
		end
		t -= long
	end
	return "done", t, 0
end

function Seek.look(into: number): (number, string)
	local n = into // SEEK.look
	local t = into - n * SEEK.look
	return n + 1, if t < SEEK.moves then "moves" elseif t < SEEK.moves + SEEK.lies then "lies" else "lifts"
end

-- The game of the week is the wonder of this land: when it comes is said in content/Wonders, for all lands at once.
function Seek.weekly(unix: number): number?
	local at = Wonders.at("plush", unix)
	return if at and unix >= at then at else nil
end

function Seek.hides(rows: { any }, height: (any) -> number): { Hide }
	local hides = {}
	for _, row in rows do
		local x, z = row.x - Config.LAND.x, row.z - Config.LAND.z
		local far = math.sqrt((x - SEEK.face.x) ^ 2 + (z - SEEK.face.z) ^ 2)
		-- Not on her own pillow, not under what flies or hangs.
		if
			row.wide
			and row.tall
			and row.tall >= 1.2
			and far > SEEK.face.r
			and math.abs(height(row)) < SEEK.hangs
		then
			table.insert(hides, { x = x, z = z, wide = row.wide, tall = row.tall })
		end
	end
	return hides
end

function Seek.passes(size: number, x: number, z: number, hides: { Hide }): Hide?
	local studs = SEEK.studs[size + 1]
	for _, hide in hides do
		if hide.tall >= studs * SEEK.as then
			local reach = hide.wide / 2 + studs * 0.5 + 4
			local dx, dz = x - hide.x, z - hide.z
			if dx * dx + dz * dz <= reach * reach then
				return hide
			end
		end
	end
	return nil
end

function Seek.sit(state: any, dt: number, x: number, z: number): string?
	if not state.x or (x - state.x) ^ 2 + (z - state.z) ^ 2 > SEEK.away ^ 2 then
		state.x, state.z, state.t, state.laughs = x, z, 0, 0
		return nil
	end
	local before = state.t
	state.t += dt
	local at = SEEK.sits + state.laughs * SEEK.again
	if state.t >= at then
		state.laughs += 1
		return "giggle"
	end
	return if before < at - SEEK.soon and state.t >= at - SEEK.soon then "soon" else nil
end

function Seek.left(state: any): number
	return if state.t then SEEK.sits + state.laughs * SEEK.again - state.t else math.huge
end

function Seek.stars(round: Round, survived: number, looks: number, found: boolean): number
	if looks <= 0 then
		return 0
	end
	-- Who came late, or lay under the quilt, has not won by it. The last look has nobody to count it.
	local share = if found
		then math.max(survived / looks, 1 / 3)
		elseif survived == 0 and looks > 1 then 0
		else math.min(1, (survived + 1) / looks)
	return math.floor(SEEK.stars[round.kind] * share)
end

return Seek
