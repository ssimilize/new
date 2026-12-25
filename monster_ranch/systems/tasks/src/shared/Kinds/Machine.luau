--!strict
--[[
	Machine doctor: a large machine asleep under a cobweb. Three things of it want somebody at the same time: one of the two small hoops a
	kitten that runs in it, the two plates before it a horse and a house. When all three are right its heart waits for a trick, any trick,
	and how it goes on all day depends on which one woke it. Then it coughs: something is the wrong way round, and it is right once more.
	Whoever thinks about size needs a light less: a house in the middle lies on both plates.

		Machine.make(seed) -> { parts = { kind, kind }, steps = { step, step }, fault = "swap" | "jump" }
		    step = { a, b, hoop }     sizes the two plates ask for; hoop = -1 | 1, the side on which the kitten runs
		Machine.state(step, bodies) -> a, b, c, { body }      which of the three are right (plate, plate, hoop), and who did it
		    bodies = { { x, z, size } } in the frame of the place
		Machine.way(power) -> "spark" | "steam" | "wind" | "thump"
	now = { seed, n = step, a, b, c, at = since when all three are right | false, ready = its heart waits for a trick, by = way | false }
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Big = require(ReplicatedStorage.Content.Big)
local Rng = require(ReplicatedStorage.Packages.Rng)

export type Step = { a: number, b: number, hoop: number }
export type Plan = { parts: { string }, steps: { Step }, fault: string }

local Machine = {}

Machine.PADS = { { x = -13, z = 12, reach = 8 }, { x = 13, z = 12, reach = 8 } }
Machine.HOOP = { x = 27, z = -4, reach = 4.5 } -- x on the side of the step
Machine.HOLD = 1.2 -- seconds all three have to be right
Machine.STRIKE = 40 -- studs from the middle in which a trick reaches its heart
Machine.KINDS = { "belt", "press", "disc" }
local MOST = 2 -- a Hill is too large for a plate: it only creaks

local WAYS = {
	bolt = "spark",
	echo = "spark",
	copy = "spark",
	comet = "steam",
	bubble = "steam",
	cloud = "steam",
	updraft = "wind",
	float = "wind",
	bloom = "wind",
	slam = "thump",
	lasso = "thump",
	blackhole = "thump",
}

function Machine.way(power: string): string
	return WAYS[power] or "spark"
end

function Machine.make(seed: number): Plan
	local rng = Rng.new(seed)
	local first = 1 + math.floor(rng:Next() * 3)
	local second = 1 + (first + math.floor(rng:Next() * 2)) % 3
	local small = rng:Next() < 0.5
	local side = if rng:Next() < 0.5 then -1 else 1
	local fault = if rng:Next() < 0.5 then "swap" else "jump"
	local a, b = if small then 1 else 2, if small then 2 else 1
	return {
		parts = { Machine.KINDS[first], Machine.KINDS[second] },
		steps = {
			{ a = a, b = b, hoop = side },
			if fault == "swap" then { a = b, b = a, hoop = side } else { a = a, b = b, hoop = -side },
		},
		fault = fault,
	}
end

-- A large one lies on more than its middle, so a house between the plates presses both.
local function on(spot: any, x: number, body: any): boolean
	local reach = spot.reach + Big.SIZES[body.size + 1].studs * 0.3
	return (body.x - x) ^ 2 + (body.z - spot.z) ^ 2 <= reach * reach
end

function Machine.state(step: Step, bodies: { any }): (boolean, boolean, boolean, { any })
	local a, b, c, who = false, false, false, {}
	for _, body in bodies do
		local one = body.size >= step.a and body.size <= MOST and on(Machine.PADS[1], Machine.PADS[1].x, body)
		local two = body.size >= step.b and body.size <= MOST and on(Machine.PADS[2], Machine.PADS[2].x, body)
		local three = body.size == 0 and on(Machine.HOOP, Machine.HOOP.x * step.hoop, body)
		a, b, c = a or one, b or two, c or three
		if one or two or three then
			table.insert(who, body)
		end
	end
	return a, b, c, who
end

return Machine
