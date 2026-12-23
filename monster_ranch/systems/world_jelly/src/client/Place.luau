--[[
	Jelly Lagoon, the second world. What a pack is: core/client/World/README.md, how to make one: systems/world_toon/README.md.

	The tower is six moulds turned over one on another, each with something in it that should not be there: a grand piano
	that plays when somebody comes near, a sleeping goldfish, a cow in a swimming ring. Around it islands of goo and cake,
	bubbles with rooms in them, jellyfish; far out young whales go round. Everything wobbles on the beat.
]]

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)

type Any = any

local TAU = 2 * math.pi
local C = Color3.fromRGB
local TIERS = 6
local TINTS = {
	C(255, 130, 196),
	C(110, 240, 226),
	C(255, 214, 110),
	C(190, 255, 140),
	C(190, 160, 255),
	C(255, 160, 130),
}
local INSIDE = {
	{ "jelly/piano", 1.15, 42 },
	{ "jelly/fish", 1.35, 50 },
	{ "jelly/cow", 1.5, 46 },
	{ "jelly/sock", 1.25, 46 },
	{ "jelly/bear", 9, 46 },
	{ "jelly/duck", 1.6, 34 },
}
-- What the piano plays, an eighth each; false = a rest.
local SONG = { 4, false, 7, 4, 9, 7, false, 4, 2, false, 4, 2, 7, 4, false, false }

local function tower(place: Any)
	local tall = place.Height / TIERS
	local size = tall / 107
	for index = 0, TIERS - 1 do
		local base = place:At(index / TIERS, 0.02 + index * 0.13, 0)
		place:Put("jelly/plate", base, { scale = 0.94, shadow = false })
		-- The shells breathe with the bass, one after another.
		place:Put(if index % 2 == 0 then "jelly/mould" else "jelly/mould_step", base, {
			scale = size,
			colour = TINTS[index + 1],
			shadow = false,
			live = { breathe = 0.018, period = 2, phase = index * 0.17, far = 700 },
		})
		local what = INSIDE[index + 1]
		local cframe = base * CFrame.new(0, what[3] * size, 0)
		local thing, life = place:Put(what[1], cframe, {
			scale = what[2],
			colour = if what[1] == "jelly/bear" then C(255, 90, 120) else nil,
			shadow = false,
			live = { bob = 3, sway = 5, period = 8, far = 700 },
		})
		if what[1] == "jelly/piano" then
			place.Data.keys = {}
			for k = 0, 1 do
				place.Data.keys[k + 1] = {
					at = cframe * CFrame.new((3.5 * k - 0.4) * what[2], 0, 17 * what[2]),
					thing = place:Put("jelly/keys", cframe, { scale = what[2], shadow = false }),
				}
			end
			life:Stop() -- its keys must stay where its keyboard is
			thing:PivotTo(cframe)
			place.Data.piano = cframe.Position
		else
			place:Watch(thing, {
				life = life,
				near = 330,
				turn = 1.6,
				tilt = 0.3,
				hop = 6,
				seen = function(on)
					if what[1] == "jelly/bear" then
						place:Swap(thing, if on then "jelly/bear_glad" else "jelly/bear")
					end
				end,
			})
		end
		-- Somebody sticks to the glass and watches.
		for k = 0, 1 do
			local angle = index * 0.31 + k * 0.45
			local stuck = place:At((index + 0.34 + 0.3 * k) / TIERS, angle, 52.5 - 7 * k)
				* CFrame.Angles(-0.12, 0, k * 0.5)
			place:Put("jelly/starfish", stuck, {
				scale = 1.3,
				shadow = false,
				live = { sway = 9, period = 4, far = 420 },
			})
		end
	end
end

local ROOMS = { "jelly/room_bed", "jelly/room_bath", "jelly/room_tea" }

local function bubble(place: Any, cframe: CFrame, size: number, index: number, near: number)
	local live = { bob = 4, drift = 3, period = 12, phase = index * 0.37, far = 700 }
	place:Put("jelly/bubble", cframe, { scale = size, shadow = false, live = live })
	local thing, life = place:Put(
		ROOMS[index % 3 + 1],
		cframe * CFrame.new(0, -8 * size, 0),
		{ scale = size, shadow = false, live = live }
	)
	place:Watch(thing, { life = life, near = near, turn = 2 })
end

local PLANTS = { "jelly/tree", "jelly/lolly", "jelly/cane" }

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 43))
	for index = 1, count do
		local share = 0.12 + (index - 0.5) / count * 0.82
		local angle = index * 0.382 + 0.1
		if index % 3 == 0 then
			bubble(place, place:At(share, angle, rng:Float(110, 158)), rng:Float(0.8, 1.15), index // 3, 240)
			continue
		end
		local size = rng:Float(0.8, 1.35)
		local radius = rng:Float(98, 182 - 19 * size)
		local cframe = place:At(share, angle, radius) * CFrame.Angles(0, rng:Float(0, 6), 0)
		place:Put(if index % 2 == 0 then "jelly/isle_cake" else "jelly/isle_drip", cframe, {
			scale = size,
			shadow = false,
			live = { breathe = 0.02, period = 2, far = 420 },
		})
		place:Put(PLANTS[index % 3 + 1], cframe * CFrame.new(-6 * size, 1.6 * size, -4 * size), {
			scale = size * rng:Float(0.8, 1.1),
			live = { sway = 6, period = 2, far = 420 },
		})
		if index % 2 == 0 then
			local thing, life = place:Put("jelly/crab", cframe * CFrame.new(3 * size, 5.6 * size, 7 * size), {
				scale = 1.1,
				live = { hop = 1.4, period = 1, far = 360 },
			})
			place:Watch(thing, { life = life, near = 160, turn = 8 })
		else
			for k = -1, 1, 2 do
				local thing, life = place:Put(
					"jelly/worm",
					cframe * CFrame.new(k * 9 * size, -5 * size, 6 * size),
					{ scale = 1.2 + 0.2 * k, live = { swing = 16, period = 4, far = 360 } }
				)
				place:Watch(thing, { life = life, near = 160 })
			end
		end
	end
	for index = 1, place:Few(8) do
		local cframe = place:At(0.1 + index * 0.1, index * 0.618, if index % 2 == 0 then 150 else 100)
		local live = { bob = 9, period = 4, phase = index * 0.3, far = 600 }
		local size = 1.1 + 0.5 * (index % 3)
		place:Put("jelly/medusa", cframe, { scale = size, shadow = false, live = live })
		place:Put("jelly/arms", cframe, {
			scale = size,
			shadow = false,
			live = { bob = 9, sway = 10, period = 4, phase = index * 0.3 - 0.08, far = 600 },
		})
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 32))
	for index = 1, count do
		local share = 0.07 + (index - 0.5) / count * 0.9
		local angle = index * 0.382 + 0.3
		local kind = index % 4
		if kind == 0 then
			bubble(place, place:At(share, angle, 366), rng:Float(1.8, 2.3), index // 4, 330)
			continue
		end
		local size = if kind == 1 then rng:Float(1.1, 1.5) else rng:Float(1.8, 2.5)
		local cframe = place:At(share, angle, (if kind == 1 then 366 else 320 + 18 * size) + rng:Float(0, 50))
		place:Put(
			if kind == 1 then "jelly/isle_syrup" elseif kind == 2 then "jelly/isle_drip" else "jelly/isle_cake",
			cframe,
			{ scale = size, shadow = false, live = { bob = 2, breathe = 0.02, period = 2, far = 900 } }
		)
		if kind ~= 1 then
			place:Put(PLANTS[index % 3 + 1], cframe * CFrame.new(3 * size, 1.4 * size, 0), {
				scale = size * 1.1,
				shadow = false,
				live = { sway = 5, period = 2, far = 600 },
			})
		end
		if kind == 3 then
			local thing, life = place:Put("jelly/octo", cframe * CFrame.new(-6 * size, 5 * size, 4 * size), {
				scale = size * 0.7,
				shadow = false,
				live = { breathe = 0.04, period = 2, far = 600 },
			})
			place:Watch(thing, { life = life, near = 300, hop = 6 })
		end
	end
	-- Young whales on their round, one behind another.
	place.Data.calves = {}
	for index = 1, place:Few(5) do
		place.Data.calves[index] = place:Put("jelly/calf", place:At(0.2 * index, 0, 330), {
			scale = 1 + 0.35 * (index % 3),
			shadow = false,
		})
	end
end

return {
	Id = "jelly",

	Floor = Ceiling.Build,
	Ceiling = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,
	Lid = true,
	FloorStep = Ceiling.Step,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
	end,

	Step = function(place: Any, beat: number)
		local data = place.Data
		for index, calf in data.calves or {} do
			local a = -beat * 0.024 + index * 1.7
			local radius = 352 + 26 * (index % 2)
			local at = place:At(
				0.1 + 0.18 * index,
				a / TAU,
				radius,
				12 * math.sin(beat * math.pi / 4 + index)
			).Position
			-- They look where they swim.
			calf:PivotTo(
				CFrame.new(at)
					* CFrame.Angles(0, -a + math.pi, 0)
					* CFrame.Angles(
						-0.2 * math.cos(beat * math.pi / 4 + index),
						0,
						0.12 * math.sin(beat * math.pi / 2)
					)
			)
		end
		if data.keys then
			local eighth = math.floor(beat * 2)
			local close = (place:Eye() - data.piano).Magnitude < 330
			local step = SONG[eighth % #SONG + 1]
			for index, row in data.keys do
				local press = if step
						and close
						and eighth % 2 == index - 1
					then (1 - beat * 2 % 1) * 1.3
					else 0
				row.thing:PivotTo(row.at * CFrame.new(0, 1.8 - press, 0))
			end
			if data.eighth ~= eighth then
				data.eighth = eighth
				if close and step then
					place.Stage.Sound:Note(step, { volume = 0.3 })
				end
			end
		end
	end,

	-- From far away: the tower, two islands, the pools of the floor. At most 12 parts, both together.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 3 do
				place:Put("jelly/ceil", place:At(0, index / 4, 215), { scale = 1.7, shadow = false })
			end
		else
			for index = 0, 2 do
				place:Put("jelly/plate", place:At((index + 0.4) / 3, 0, 0), { scale = 1, shadow = false })
			end
			for index = 0, 3 do
				place:Put(
					if index % 2 == 0 then "jelly/isle_drip" else "jelly/isle_cake",
					place:At(0.2 + index * 0.2, index * 0.382, 250),
					{ scale = 2.6, shadow = false }
				)
			end
		end
	end,

	-- For the Tower screen: the lowest 300 studs, seen from +x.
	Picture = function(place: Any)
		local at = place:At(0, 0, 0)
		for index, row in
			{
				{ "jelly/plate", 0, 0, 0, 0.94 },
				{ "jelly/mould", 0, 0, 0, 1, TINTS[1] },
				{ "jelly/piano", 0, 40, 6, 1.05 },
				{ "jelly/plate", 0, 107, 0, 0.94 },
				{ "jelly/mould_step", 0, 107, 0, 1, TINTS[2] },
				{ "jelly/fish", 0, 158, 0, 1.3 },
				{ "jelly/plate", 0, 214, 0, 0.94 },
				{ "jelly/mould", 0, 214, 0, 1, TINTS[3] },
				{ "jelly/bear", 0, 262, 0, 9, C(255, 90, 120) },
				{ "jelly/medusa", -92, 190, 40, 2.6 },
				{ "jelly/arms", -92, 190, 40, 2.6 },
				{ "jelly/isle_cake", 104, 82, 0, 1.4 },
				{ "jelly/bear_glad", 104, 110, 10, 6, C(120, 230, 90) },
			}
		do
			local turn = if index % 2 == 0 then 0.3 else -0.2
			place:Put(row[1], at * CFrame.new(row[2], row[3], row[4]) * CFrame.Angles(0, turn, 0), {
				scale = row[5],
				colour = row[6],
				shadow = false,
			})
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "jelly/star",
		ring = "jelly/ring",
		glow = "jelly/glow",
		hazard = "jelly/wall",
		nest = "jelly/nest",
		cell = "jelly/cell",
	},
}
