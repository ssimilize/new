--!strict
--[[
	Herd crossing: a herd follows whoever is one size bigger than itself, and runs from whoever is two sizes bigger. One herd is one point
	with a direction; the client makes a crowd of it.

		Herd.make(seed, place) -> { size, n, recipe, high, pen = { x, z }, habit }
		Herd.step(plan, at, bodies, now, dt) -> mood       at = { x, z, r, mood, till } is moved; bodies = { { x, z, size } }
	mood      graze | follow | flee | dream (something smells good: it stands and forgets everybody, until a big one comes near)
	habit     what this family does by itself: "flowers" (dreams every now and then), "hop" (in leaps), "slide" (cannot stop at once)
]]
local Rng = require(game:GetService("ReplicatedStorage").Packages.Rng)

local Herd = {}

Herd.PEN = 20 -- studs around the middle of the pen
Herd.SEE = { 38, 90 } -- so far it follows somebody, by the size of the herd
Herd.FEAR = { 46, 120 }
local KEEP = { 8, 26 } -- so near it stops behind her
local SMELLS = 14 -- studs before the pen, beside what it keeps from her: from there it walks in by itself, wherever she stands
local TROT = { 17, 27 } -- studs a second
local FAST = 1.7 -- times as fast it runs away
-- who lives there: every land has a small herd and a large one, by the names of its own shapes
local TOON = {
	{ size = 0, n = 9, recipe = "toon/duck", high = 6.3 },
	{ size = 0, n = 7, recipe = "toon/task_ant", high = 6 },
	{ size = 1, n = 6, recipe = "toon/task_goose", high = 8.6 },
	{ size = 1, n = 5, recipe = "toon/sheep", high = 8.3 },
}
local HERDS: { [string]: { any } } = {
	toon = TOON,
	plush = {
		{ size = 0, n = 7, recipe = "plush/mouse", high = 13 },
		{ size = 0, n = 9, recipe = "plush/duck", high = 12 },
		{ size = 1, n = 5, recipe = "plush/elephant", high = 15 },
		{ size = 1, n = 5, recipe = "plush/owl", high = 12 },
	},
	jelly = {
		{ size = 0, n = 9, recipe = "jelly/decor_bear1", high = 5 },
		{ size = 0, n = 9, recipe = "jelly/decor_bear3", high = 5 },
		{ size = 1, n = 5, recipe = "jelly/decor_slime", high = 12 },
	},
}
local HABITS = { "flowers", "hop", "slide" }

export type Plan = {
	size: number,
	n: number,
	recipe: string,
	high: number,
	pen: { x: number, z: number },
	habit: string,
}

function Herd.make(seed: number, place: any): Plan
	local rng = Rng.new(seed)
	local herds = HERDS[place.land] or TOON
	local kind = herds[1 + math.floor(rng:Next() * #herds)]
	local pen = place.way[1 + math.floor(rng:Next() * #place.way)]
	return {
		size = kind.size,
		n = kind.n,
		recipe = kind.recipe,
		high = kind.high,
		pen = { x = pen[1], z = pen[2] },
		habit = HABITS[1 + math.floor(rng:Next() * #HABITS)],
	}
end

local function nearest(at: any, bodies: { any }, reach: number, fits: (number) -> boolean): any
	local best, most = nil, reach * reach
	for _, body in bodies do
		local far = (body.x - at.x) ^ 2 + (body.z - at.z) ^ 2
		if fits(body.size) and far < most then
			best, most = body, far
		end
	end
	return best, math.sqrt(most)
end

local function go(at: any, dx: number, dz: number, speed: number, dt: number)
	local far = math.sqrt(dx * dx + dz * dz)
	if far > 0.01 then
		-- a herd turns in a bow
		local want = math.atan2(dx, dz)
		local turn = (want - at.r + math.pi) % (2 * math.pi) - math.pi
		at.r += math.clamp(turn, -4 * dt, 4 * dt)
		at.x += math.sin(at.r) * speed * dt
		at.z += math.cos(at.r) * speed * dt
	end
end

function Herd.step(plan: Plan, at: any, bodies: { any }, now: number, dt: number): string
	local row = plan.size + 1
	local big, close = nearest(at, bodies, Herd.FEAR[row], function(size)
		return size >= plan.size + 2
	end)
	local lead, far = nearest(at, bodies, Herd.SEE[row], function(size)
		return size == plan.size + 1
	end)
	local mood, speed = "graze", TROT[row]
	if big then
		mood = "flee"
		at.till = 0
		go(at, at.x - big.x, at.z - big.z, speed * FAST * (1.2 - 0.5 * close / Herd.FEAR[row]), dt)
	elseif plan.habit == "flowers" and now < at.till then
		mood = "dream"
	elseif lead then
		mood = "follow"
		local px, pz = plan.pen.x - at.x, plan.pen.z - at.z
		if px * px + pz * pz < (KEEP[row] + SMELLS) ^ 2 then
			go(at, px, pz, speed, dt)
		elseif far > KEEP[row] then
			go(at, lead.x - at.x, lead.z - at.z, speed * (0.7 + 0.7 * math.min(1, far / Herd.SEE[row])), dt)
			at.walked = (at.walked or 0) + dt
			if plan.habit == "flowers" and at.walked > 6 then
				at.walked, at.till = 0, now + 3.5
			end
		elseif plan.habit == "slide" and far > KEEP[row] * 0.5 then
			at.x += math.sin(at.r) * speed * 0.4 * dt
			at.z += math.cos(at.r) * speed * 0.4 * dt
		end
	end
	at.mood = mood
	return mood
end

function Herd.home(plan: Plan, at: any): boolean
	return (at.x - plan.pen.x) ^ 2 + (at.z - plan.pen.z) ^ 2 < Herd.PEN ^ 2
end

return Herd
