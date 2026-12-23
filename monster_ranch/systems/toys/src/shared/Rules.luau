--!strict
--[[
	Rules of the toys, for server and client: who has what, what is open, and where a thrown thing goes.
	  Rules.kind(id) -> "toy" | "hat" | "trail" | nil     Rules.row(id)     Rules.price(id)     Rules.open(id, highest)
	  Rules.has(save, id)
	  Rules.path(from, to, toy) -> path       the whole way of a ball: arcs, each lower than the one before, then it rolls
	  Rules.at(path, t) -> position, turn     Path: hops = { { t, seconds, from, to, high } }, seconds, stop
]]

local replicated = game:GetService("ReplicatedStorage")
local Config = require(script.Parent.Config)
local Toys = require(replicated.Content.Toys)
local Trails = require(replicated.Content.Trails)
local Worlds = require(replicated.Content.Worlds)

local Rules = {}

local PLACE: { [string]: number } = {}
for index, world in Worlds.List do
	PLACE[world.id] = index
end

export type Save = {
	toys: { [string]: boolean },
	hats: { [string]: boolean },
	trails: { [string]: boolean },
	worn: { [string]: string },
	trail: string | false,
	pages: { number },
}

function Rules.kind(id: string): string?
	return if Toys.ById[id]
		then "toy"
		elseif Toys.HatById[id] then "hat"
		elseif Trails.ById[id] then "trail"
		else nil
end

function Rules.row(id: string): any
	return Toys.ById[id] or Toys.HatById[id] or Trails.ById[id]
end

function Rules.price(id: string): number
	return Rules.row(id).hearts
end

function Rules.open(id: string, highest: number): boolean
	return (PLACE[Rules.row(id).world] or math.huge) <= highest -- things of a season have no place in the sky
end

local SHELF = { toy = "toys", hat = "hats", trail = "trails" }

-- The part of the save that holds things of this kind.
function Rules.shelf(id: string): string
	return SHELF[Rules.kind(id) :: string]
end

function Rules.has(save: any, id: string): boolean
	return id == Config.START or save ~= nil and (save[Rules.shelf(id)] or {})[id] == true
end

-- ─── A throw ─────────────────────────────────────────────────────────────────────────

export type Hop = { t: number, seconds: number, from: Vector3, to: Vector3, high: number }
export type Path = {
	hops: { Hop },
	seconds: number,
	stop: Vector3,
	roll: number,
	from: Vector3,
	lands: number,
	flat: number,
}

local GRAVITY = 90 -- slower than the world, so that a child sees where it goes
local FLAT = Vector3.new(1, 0, 1)

-- Keeps a point on the grass of the plot (all in the frame of the plot).
function Rules.inside(point: Vector3): Vector3
	local f = Config.FIELD
	return Vector3.new(math.clamp(point.X, -f, f), point.Y, math.clamp(point.Z, -f, f))
end

function Rules.path(from: Vector3, to: Vector3, toy: any): Path
	local way = (to - from) * FLAT
	if way.Magnitude > Config.REACH then
		way = way.Unit * Config.REACH
	end
	local down = Rules.inside(Vector3.new(from.X + way.X, 1, from.Z + way.Z))
	way = (down - from) * FLAT
	local g = GRAVITY * toy.fall
	local far = way.Magnitude
	if toy.kind == "disc" then
		-- It sails: one long flat arc, a little slide.
		local seconds = 0.7 + far / 34
		return {
			hops = { { t = 0, seconds = seconds, from = from, to = down, high = 2 + far * 0.07 } },
			seconds = seconds + 0.4,
			stop = Rules.inside(down + (if far > 0.1 then way.Unit else Vector3.zAxis) * 2),
			roll = 0.4,
			from = down,
			lands = seconds,
			flat = seconds,
		}
	end
	local high = 4 + far * 0.2 + (1 - toy.fall) * 6
	local hops: { Hop } = {}
	local t = 0
	local first = math.sqrt(8 * high / g)
	table.insert(hops, { t = 0, seconds = first, from = from, to = down, high = high })
	t = first
	local dir = if far > 0.1 then way.Unit else Vector3.zAxis
	local speed = far / first
	local at = down
	local up = high * toy.bounce * toy.bounce
	while up > 0.35 and #hops < 12 and t < 8 do
		speed *= 0.62
		local seconds = math.sqrt(8 * up / g)
		local goal = Rules.inside(at + dir * speed * seconds)
		table.insert(hops, { t = t, seconds = seconds, from = at, to = goal, high = up })
		t += seconds
		at = goal
		up *= toy.bounce * toy.bounce
	end
	local roll = math.max(0.05, toy.roll)
	local stop = Rules.inside(at + dir * speed * 0.5 * roll * 0.7)
	return { hops = hops, seconds = t + roll, stop = stop, roll = roll, from = at, lands = first, flat = t }
end

-- Where it is after t seconds, and how far it has turned (radians, forward).
function Rules.at(path: Path, t: number): (Vector3, number)
	for _, hop in path.hops do
		if t < hop.t + hop.seconds then
			local share = math.clamp((t - hop.t) / hop.seconds, 0, 1)
			local at = hop.from:Lerp(hop.to, share) + Vector3.new(0, 4 * hop.high * share * (1 - share), 0)
			return at, t * 7
		end
	end
	local share = math.clamp((t - path.flat) / path.roll, 0, 1)
	local soft = 1 - (1 - share) ^ 2
	return path.from:Lerp(path.stop, soft), path.flat * 7 + soft * (path.stop - path.from).Magnitude
end

return Rules
