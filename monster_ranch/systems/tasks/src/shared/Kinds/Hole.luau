--!strict
--[[
	Mouse hole: a burrow of three rooms far below its entrance. Every way on is shut by something in the wrong size.

		Hole.make(seed) -> { rooms = { { kind, key = { recipe, high, natural, wants }, at = { right, ahead, turn } } }, glow }
		Hole.frame(place) -> { x, z, turn }       the frame of the burrow, for Fit.into and Fit.out; ahead 0 = its back wall
		Hole.gate(n) -> ahead                     where the wall between room n and the next one stands (n = 3: the last door)
	  cork   a carrot is stuck in the way: make it small, it gives a light
	  mole   he sleeps in the way and snores: make him small, he runs off squeaking; gives a light
	  lamp   roots grow over the way and shy away from light: give the mushroom one
	  ants   they carry crumbs through the way and let nobody pass before they have a big one: give the crumb a light
	With one light of one's own it always works out: what a room takes can be taken back from behind.
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Hole = {}

Hole.LONG, Hole.WIDE, Hole.TALL = 40, 26, 15 -- a room, studs inside
Hole.ROOMS = 3
Hole.DOOR = 5.2 -- wide and high: the way from room to room
Hole.IN = 9 -- ahead: where one lands
Hole.OUT = Hole.LONG * Hole.ROOMS + 6 -- behind the last door light falls from above

export type Key = { recipe: string, high: number, natural: number, wants: number }
local KEYS: { [string]: Key } = {
	cork = { recipe = "toon/task_carrot", high = 8, natural = 1, wants = 0 },
	mole = { recipe = "toon/mole", high = 9, natural = 1, wants = 0 },
	lamp = { recipe = "toon/task_glowcap", high = 8, natural = 0, wants = 1 },
	ants = { recipe = "toon/task_crumb", high = 8, natural = 0, wants = 1 },
}
Hole.KEYS = KEYS

function Hole.gate(n: number): number
	return n * Hole.LONG
end

function Hole.make(seed: number): any
	local rng = Rng.new(seed)
	local kinds = rng:Shuffle({ "cork", "mole", "lamp", "ants" })
	local rooms = {}
	for n = 1, Hole.ROOMS do
		local kind = kinds[n]
		local shut = KEYS[kind].natural > KEYS[kind].wants
		local side = if rng:Chance(0.5) then 1 else -1
		rooms[n] = {
			kind = kind,
			key = KEYS[kind],
			-- what is stuck stands in the way itself, what wants a light beside it
			at = if shut
				then { 0, Hole.gate(n) - 2.5, math.pi }
				else {
					side * (5 + 3 * rng:Next()),
					Hole.gate(n) - 9 - 5 * rng:Next(),
					math.pi - side * 0.4,
				},
			side = side,
		}
	end
	return { rooms = rooms, glow = 1 + math.floor(rng:Next() * 3) }
end

function Hole.frame(place: any): any
	return { x = place.x, z = place.z, turn = place.turn or 0 }
end

return Hole
