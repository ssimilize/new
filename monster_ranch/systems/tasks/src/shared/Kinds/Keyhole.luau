--!strict
--[[
	Through the keyhole: a cottage with a door for kittens, things that are too big for it, and the places where they belong.

		Keyhole.make(seed) -> { things = { { recipe, high, natural, out = { right, ahead, turn }, spot = { right, ahead, turn } } }, wind }
		Keyhole.inside(right, ahead) -> boolean        in the frame of the place, see Fit.into; the door is at ahead = DEEP / 2
	Recipes are things of the kit; the client makes each as high as its natural size.
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Keyhole = {}

Keyhole.WIDE, Keyhole.DEEP, Keyhole.TALL = 44, 38, 21 -- studs inside
Keyhole.DOOR = 5 -- high and wide: a kitten with something on its back
Keyhole.TAKE = 7 -- studs at which a small thing hops onto a back
Keyhole.DROP = 5.5 -- and off again, at its place

-- recipe, and how high it was made
Keyhole.THINGS = {
	{ "plush/decor_chair", 9.7 },
	{ "plush/decor_bed", 10.3 },
	{ "plush/decor_clock", 9.4 },
	{ "clay/decor_harp", 8.8 },
	{ "film/decor_gramophone", 5.4 },
	{ "painted/decor_swing", 12.8 },
}
local SPOTS = { { -13, -11, 0.3 }, { 13, -11, -0.3 }, { 0, -12, 0 }, { -15, 3, 1.4 }, { 15, 3, -1.4 } }
local OUT = { { -15, 34, 0.5 }, { 15, 33, -0.4 }, { -4, 40, 0.1 }, { 24, 26, -1 } }

function Keyhole.make(seed: number): any
	local rng = Rng.new(seed)
	local recipes = rng:Shuffle(table.clone(Keyhole.THINGS))
	local spots, outs = rng:Shuffle(table.clone(SPOTS)), rng:Shuffle(table.clone(OUT))
	local things = {}
	for n = 1, if rng:Chance(0.55) then 2 else 1 do
		things[n] =
			{ recipe = recipes[n][1], high = recipes[n][2], natural = 1, out = outs[n], spot = spots[n] }
	end
	return { things = things }
end

function Keyhole.inside(right: number, ahead: number): boolean
	return math.abs(right) < Keyhole.WIDE / 2 and math.abs(ahead) < Keyhole.DEEP / 2
end

return Keyhole
