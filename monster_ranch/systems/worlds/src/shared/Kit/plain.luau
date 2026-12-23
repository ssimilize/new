--[[
	The things of a world that has no pack of its own yet (core/client/World/Stack/Plain.luau stands them up): a piece of
	tower, a floor tile, an island and something that grows on it, the same four forms in the craft of each world.

	As soon as systems/world_<id>/src/shared/Kit/tower.luau is there, that world gets no tower and no floor here any more. Island
	and thing stay: the small worlds behind the tower (src/client/Vista.luau) are made of them.
]]

type Any = any

local WORLDS = { "jelly", "clay", "plush", "foil", "painted", "film", "fluff", "moon" }

-- How each craft wants to be told what these big calm forms are.
local HOW: { [string]: Any } = {
	jelly = { bubbles = 8, gloss = 3, core = 0.12 },
	clay = { dents = 4, print = 0.12, streaks = 0.2, fine = 0.3 },
	plush = { stitch = 0.06, fine = 0.5 },
	foil = { bulbs = 0.045, wrinkles = 20, fine = 0.34 },
	painted = { strokes = 52, size = 0.3, drips = 5 },
	film = { rim = 0.2, shine = false },
	fluff = { puffs = 74, length = 0.17 },
	moon = { craters = 4, crater = 0.13, crystals = 3, fine = 0.32 },
}
-- Second colour below, so that what is seen from underneath for a whole climb is not one plain slab.
local PAIR: { [string]: { string } } = {
	jelly = { "base", "second", "accent" },
	clay = { "second", "base", "accent" },
	plush = { "second", "base", "third" },
	foil = { "second", "base", "accent" },
	painted = { "second", "third", "accent" },
	film = { "third", "base", "accent" },
	fluff = { "base", "second", "third" },
	moon = { "base", "second", "third" },
}

local function dress(make: Any, shape: Any, unit: number, seam: number, seed: number): Any
	local world = make.world.id
	local options = table.clone(HOW[world])
	options.unit, options.seed = unit, seed
	local c, pair = make.colours, PAIR[world]
	if world == "foil" then
		if unit > 30 then
			options.wrinkles = 0 -- on the big ones they come out as slivers without area
		end

		options.seam = function(_, y)
			return y - seam
		end
	elseif world == "plush" then
		options.seams = {
			function(_, y)
				return y - seam
			end,
			function(x, _, z)
				return x * 0.8 + z * 0.6
			end,
		}
		options.patch, options.button = c.accent, c.third
	elseif world == "jelly" then
		options.glow = c.second
	elseif world == "painted" then
		options.accents = { c.third, c.accent, 0xF2C14E }
	elseif world == "clay" then
		options.second = c[pair[3]]
	end
	return make.Craft[world](shape, options)
end

local function tones(make: Any): (any, any, any)
	local c, pair = make.colours, PAIR[make.world.id]
	return c[pair[1]], c[pair[2]], c[pair[3]]
end

local FORMS = {
	-- 100 studs of tower: a fat ring over a waist, the next piece stands in it.
	plain_tower = function(make: Any): Any
		local Shape = make.Shape
		local high, low, third = tones(make)
		local tower = Shape.lathe({
			{ 0, 1 },
			{ 24, 0 },
			{ 22, 14 },
			{ 25, 30 },
			{ 34, 41 },
			{ 34, 53 },
			{ 25, 64 },
			{ 21, 80 },
			{ 24, 100 },
			{ 0, 101 },
		}, {
			sides = 18,
			smooth = 2,
			colour = low,
			wave = function(a, t)
				return 1 + 0.05 * math.sin(a * 3 + t * 5)
			end,
		})
		tower:Paint(high, function(_, y)
			return y > 31 and y < 62
		end)
		for i = 0, 2 do
			local a = i / 3 * 2 * math.pi
			tower:Add(
				Shape.ball(Vector3.new(13, 13, 13), 3):Paint(third),
				math.sin(a) * 33,
				47.5,
				math.cos(a) * 33
			)
		end
		return dress(make, tower, 42, 47.3, 3)
	end,

	-- One of the pillows a floor is made of, 150 across: flat above, bellies and a drop below.
	plain_floor = function(make: Any): Any
		local Shape = make.Shape
		local high, low, third = tones(make)
		local tile = Shape.lathe({
			{ 0, 3 },
			{ 46, 2.4 },
			{ 68, 0 },
			{ 76, -9 },
			{ 66, -19 },
			{ 40, -25 },
			{ 0, -27 },
		}, {
			sides = 22,
			smooth = 2,
			colour = high,
			wave = function(a, t)
				return 1 + 0.07 * math.sin(a * 3 + 1) + 0.04 * math.sin(a * 7) * t
			end,
		})
		tile:Paint(low, function(_, y)
			return y < -13
		end)
		for i, at in { { 22, 16, 15 }, { -28, 6, 11 }, { 4, -30, 13 } } do
			local r = at[3]
			tile:Add(
				Shape.lathe({ { 0, 0 }, { r, -4 }, { r * 1.08, -14 }, { r * 0.6, -26 }, { 0, -32 } }, {
					sides = 12,
					smooth = 2,
					colour = if i == 1 then third else low,
				}),
				at[1],
				-19,
				at[2]
			)
		end
		return dress(make, tile, 74, -8.3, 5)
	end,

	-- An island, 34 across: a cushion of ground on a hanging foot.
	plain_isle = function(make: Any): Any
		local Shape = make.Shape
		local high, low = tones(make)
		local isle = Shape.lathe(
			{ { 0, 1.4 }, { 10, 1 }, { 15, -0.4 }, { 17, -3 }, { 14.6, -5.6 }, { 0, -5.6 } },
			{
				sides = 20,
				smooth = 2,
				colour = high,
				wave = function(a)
					return 1 + 0.06 * math.sin(a * 2 + 1) + 0.05 * math.sin(a * 5)
				end,
			}
		)
		isle:Add(
			Shape.lathe({ { 0, -4 }, { 11.4, -4.6 }, { 12.6, -8 }, { 8.4, -12.6 }, { 5, -18 }, { 0, -21 } }, {
				sides = 16,
				smooth = 2,
				colour = low,
				wave = function(a, t)
					return 1 + 0.07 * math.sin(a * 3 + t * 4)
				end,
			})
		)
		return dress(make, isle, 24, -3, 2)
	end,

	-- What grows there, 15 tall: a stem with a crown and a smaller one beside it.
	plain_thing = function(make: Any): Any
		local Shape = make.Shape
		local high, low, third = tones(make)
		local thing = Shape.tube({ { 0, 0, 0 }, { -0.7, 3.4, 0 }, { 0.3, 7.6, 0 } }, function(t)
			return 1.3 - 0.45 * t
		end, { sides = 7, smooth = 2, colour = low })
		thing:Add(Shape.ball(Vector3.new(9, 8.4, 8.6), 4, 2.3):Paint(third), 0.4, 10.6, 0)
		thing:Add(Shape.ball(Vector3.new(4.6, 4.2, 4.4), 3, 2.3):Paint(high), 4.2, 5.4, 1.6)
		return dress(make, thing, 7, 10.6, 4)
	end,
}

-- "clay" -> is there a systems/world_clay with a tower of its own?
local function grown(id: string): boolean
	local systems = script.Parent.Parent.Parent
	local pack = systems:FindFirstChild("World" .. string.upper(string.sub(id, 1, 1)) .. string.sub(id, 2))
	local kit = pack and pack:FindFirstChild("Kit")
	return kit ~= nil and kit:FindFirstChild("tower") ~= nil
end

local recipes = {}
for _, id in WORLDS do
	local own = grown(id)
	for name, form in FORMS do
		if own and (name == "plain_tower" or name == "plain_floor") then
			continue
		end
		recipes[id .. "/" .. name] = { landmark = true, make = form }
	end
end
return recipes
