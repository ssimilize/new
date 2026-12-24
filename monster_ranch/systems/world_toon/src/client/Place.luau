--[[
	Toon Meadows, the first world and the one the others are copied from. What a pack is: core/client/World/README.md,
	how to make the next one: the README of this system.

	The tower is a beanstalk with a face in every knot; those who sleep wake up when somebody flies by.
	Around it islands: near ones between tower and way, far ones behind it, on all of them somebody at home, some of them
	on the underside. Above, a ceiling of clouds; whoever flies through leaves a hole in the shape of a flyer.
]]

local Ceiling = require(script.Parent.Ceiling)
local Meadow = require(script.Parent.Meadow)
local Moments = require(script.Parent.Moments)

type Any = any

local TAU = 2 * math.pi
local STALK = 100 -- studs of one piece

local function stalk(place: Any)
	local count = math.floor(place.Height / STALK + 0.5)
	for index = 0, count - 1 do
		-- A third of a turn for each, so that every vine goes on in its own colour.
		place:Put(
			"toon/stalk",
			place:At(index / count, 0, 0) * CFrame.Angles(0, -index * TAU / 3, 0),
			{ scale = 1, shadow = false }
		)
		for k = 0, 1 do
			local angle = index * 0.29 + k / 2
			place:Put(
				"toon/leaf",
				place:At((index + 0.25 + k * 0.45) / count, angle, 16)
					* CFrame.Angles(math.rad(-12 - 8 * k), 0, 0),
				{
					scale = 0.85 + 0.15 * ((index + k) % 3),
					shadow = false,
					live = { sway = 5, period = 6, far = 600 },
				}
			)
		end
	end
	-- A face in every second knot, as large as a house: few and large, so that each one is somebody.
	for index = 1, count - 1, 2 do
		local cframe = place:At((index + 0.35) / count, index * 0.37, 0)
		local nap = index % 3 ~= 2
		local thing, life = place:Put(if nap then "toon/knot_nap" else "toon/knot", cframe, {
			scale = 1.45 + 0.12 * (index % 3),
			shadow = false,
			live = { breathe = if nap then 0.03 else 0.015, period = 6, far = 700 },
		})
		place:Watch(thing, {
			life = life,
			near = 400,
			turn = 3.5,
			tilt = 0.5,
			hop = 5,
			seen = function(on)
				if nap then
					place:Swap(thing, if on then "toon/knot" else "toon/knot_nap")
				end
			end,
		})
	end
	-- She has been on her way to the Moon since spring.
	place:Put("toon/snail", place:At(0.36, 0.2, 25) * CFrame.Angles(math.rad(8), 0, 0.2), {
		scale = 1.5,
		live = { breathe = 0.05, bob = 1.5, period = 5 },
	})
	place:Put("toon/snail", place:At(0.69, 0.72, 26) * CFrame.Angles(math.rad(8), 0, -0.3), {
		live = { breathe = 0.05, bob = 1.5, period = 4 },
	})
end

-- Somebody on an island. Upside down or not: he looks at the flyer.
local function guest(place: Any, name: string, cframe: CFrame, scale: number, near: number?)
	local thing, life = place:Put(name, cframe, { scale = scale, live = { breathe = 0.04, period = 2 } })
	place:Watch(thing, { life = life, near = near or 130, hop = 3 * scale, tilt = 0.3 })
end

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 150))
	place.Data.isles = {}
	for index = 1, count do
		local size = rng:Float(1.15, 1.55)
		local radius = rng:Float(112, 180 - 19 * size)
		local share = 0.13 + (index - 0.5) / count * 0.8
		local cframe = place:At(share, index * 0.382 + 0.1, radius) * CFrame.Angles(0, rng:Float(0, 6), 0)
		local from = #place._layer.things
		place:Put(
			if index % 2 == 0 then "toon/isle_lamp" else "toon/isle_root",
			cframe,
			{ scale = size, shadow = false }
		)
		if index % 3 ~= 0 then
			place:Put("toon/lolly", cframe * CFrame.new(-4 * size, 1.4 * size, -3 * size), {
				scale = size * rng:Float(0.7, 1.1),
				live = { sway = 4, period = 5 },
			})
		end
		if index % 4 == 1 then
			guest(
				place,
				"toon/sheep",
				cframe * CFrame.new(8.5 * size, -7.4 * size, 5 * size) * CFrame.Angles(math.pi, 0, 0),
				1.15
			)
			guest(
				place,
				"toon/sheep",
				cframe * CFrame.new(-9 * size, -7.4 * size, 5 * size) * CFrame.Angles(math.pi, 0, 0),
				0.8
			)
		elseif index % 4 == 2 then
			local out = place:At(share, index * 0.382 + 0.1, radius + 14 * size, 1.4 * size)
			place:Put("toon/frog", out, { scale = 1.3, live = { sway = 3, period = 4 } })
		elseif index % 4 == 3 then
			guest(place, "toon/sheep", cframe * CFrame.new(5 * size, 1.2 * size, 6 * size), 1.3)
		end
		place.Data.isles[index] = { at = cframe.Position, from = from + 1, till = #place._layer.things }
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 160))
	for index = 1, count do
		local size = rng:Float(1.5, 2)
		local share = 0.08 + (index - 0.5) / count * 0.86
		local angle = index * 0.382 + 0.3
		local kind = if index % 3 == 1
			then "toon/isle_fall"
			elseif index % 3 == 2 then "toon/isle_root"
			else "toon/isle_lamp"
		if index % 3 ~= 1 then
			size *= 1.5
		end
		local cframe = place:At(share, angle, 316 + 30 * size + rng:Float(0, 60))
		place:Put(kind, cframe, { scale = size, shadow = false, live = { bob = 2, period = 13, far = 900 } })
		if index % 3 ~= 1 then
			place:Put("toon/lolly", cframe * CFrame.new(3 * size, 1.2 * size, 0), { scale = size * 1.1 })
		end
	end
	for index = 1, 3 do
		local cframe = place:At(0.02 + index * 0.27, index * 0.29 + 0.05, if index % 2 == 0 then 160 else 312)
		local thing, life = place:Put("toon/balloon", cframe, {
			scale = 1.3 + 0.3 * (index % 3),
			live = { bob = 9, drift = 5, period = 16, far = 900 },
		})
		place:Watch(thing, { life = life, near = 260, turn = 2 })
	end
end

local function clouds(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 80))
	for index = 1, count do
		local outer = index % 3 ~= 0
		local size = if outer then rng:Float(1.8, 3) else rng:Float(0.7, 1.1)
		local radius = if outer then 312 + 20 * size + rng:Float(0, 90) else rng:Float(80, 165)
		place:Put("toon/puffy", place:At(0.05 + (index - 0.5) / count * 0.86, index * 0.618, radius), {
			scale = size,
			shadow = false,
			live = { drift = 6, bob = 2, period = 24, far = 900 },
		})
	end
end

return {
	Id = "toon",

	Floor = function(place: Any)
		if place.Place == 1 then
			Meadow.Build(place)
		else
			Ceiling.Build(place)
		end
	end,
	Ceiling = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,
	Lid = true,
	FloorStep = function(place: Any, beat: number, dt: number)
		if place.Place == 1 then
			Meadow.Step(place, beat, dt)
		elseif place.Data.tiles then
			Ceiling.Step(place, beat)
		end
	end,

	Build = function(place: Any)
		if place.Place == 1 then
			Meadow.Grandpa(place)
		end
		stalk(place)
		near(place)
		far(place)
		clouds(place)
	end,

	-- From far away: a stalk, a few islands, the clouds of the floor. At most 12 parts, both together.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			if place.Place == 1 then
				Meadow.Ground(place)
				place:Put("toon/dog_far", CFrame.new(), { shadow = false })
			end
			for index = 0, 3 do
				if place.Place > 1 then
					place:Put("toon/ceil", place:At(0, index / 4, 215), { scale = 1.7, shadow = false })
				else
					Meadow.Land(place, index)
				end
			end
		else
			for index = 0, 2 do
				place:Put(
					"toon/stalk",
					place:At(index / 3, 0, 0),
					{ scale = place.Height / 300, shadow = false }
				)
				-- Above the meadow there is no room for them: its land takes eight and the dog one.
				if place.Place > 1 then
					place:Put("toon/isle_root", place:At(0.25 + index * 0.27, index * 0.382, 250), {
						scale = 2.6,
						shadow = false,
					})
				end
			end
		end
	end,

	-- For the Tower screen: the lowest 300 studs, seen from +x.
	Picture = function(place: Any)
		local at = place:At(0, 0, 0)
		for _, row in
			{
				{ "toon/stalk", 0, 0, 0, 1, 0 },
				{ "toon/roots", 0, 0, 0, 1, 0 },
				{ "toon/stalk", 0, STALK, 0, 1, -TAU / 3 },
				{ "toon/stalk", 0, STALK * 2, 0, 1, -TAU * 2 / 3 },
				{ "toon/leaf", 14, 60, 6, 1.2, 1.2 },
				{ "toon/leaf", -14, 128, 6, 1.1, -1.2 },
				{ "toon/leaf", 14, 232, 6, 1.1, 1.2 },
				{ "toon/knot", 0, 96, 0, 1.25, 0.15 },
				{ "toon/knot_nap", 0, STALK * 2 + 40, 0, 1.15, -0.1 },
				{ "toon/snail", 20, 176, 18, 2, 0.6 },
				{ "toon/isle_root", 108, 110, 0, 1.4, 0 },
				{ "toon/sheep", 108, 112, 0, 4, 0.4 },
				{ "toon/balloon", -100, 150, 20, 1.5, 0.3 },
			}
		do
			place:Put(
				row[1],
				at * CFrame.new(row[2], row[3], row[4]) * CFrame.Angles(0, row[6], 0),
				{ scale = row[5], shadow = false }
			)
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "toon/star",
		ring = "toon/ring",
		glow = "toon/glow",
		hazard = "toon/cloud",
		nest = "toon/nest",
		cell = "toon/cell",
	},
}
