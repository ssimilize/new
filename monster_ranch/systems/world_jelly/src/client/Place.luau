--[[
	Jelly Lagoon, the second world. What a pack is: core/client/World/README.md, how to make one: systems/world_toon/README.md.

	Everything here is jelly, all of it is alive, and in every belly sits something that should not be there. The tower is four
	heads one on another, each on a mould one can look into: a frog that has swallowed a grand piano (it plays when somebody comes
	near), an axolotl with a goldfish, a hippo with somebody's sock, a pufferfish with a duck. The ground is a jellyfish
	(Medusa.luau). At each height one slice of cake with a bear on it, and far out one bubble with somebody in it; young whales go
	round. Never more than twelve large things in the picture. Everything wobbles on the beat.
]]

local Medusa = require(script.Parent.Medusa)
local Moments = require(script.Parent.Moments)

type Any = any

local TAU = 2 * math.pi
local C = Color3.fromRGB
local HAT = 40 -- the tower stands on her head: so high over the floor
local BEARS = { C(255, 86, 120), C(96, 226, 92), C(255, 190, 60), C(110, 200, 255), C(196, 130, 255) }
-- Head, colour of its belly, what is in it, how large that is, how high.
local HERD = {
	{ "jelly/frog", C(168, 255, 110), "jelly/piano", 1.1, 30 },
	{ "jelly/axolotl", C(255, 158, 205), "jelly/fish", 1.35, 34 },
	{ "jelly/hippo", C(130, 180, 255), "jelly/sock", 1.05, 34 },
	{ "jelly/puffer", C(255, 200, 96), "jelly/duck", 1.35, 26 },
}
-- What the piano plays, an eighth each; false = a rest.
local SONG = { 4, false, 7, 4, 9, 7, false, 4, 2, false, 4, 2, 7, 4, false, false }

local function tower(place: Any)
	local tall = (place.Height - HAT) / #HERD
	local size = tall / 122
	local base = place:At(0, 0, 0)
	for index, row in HERD do
		local foot = base * CFrame.new(0, HAT + (index - 1) * tall, 0) * CFrame.Angles(0, index * 2.4, 0)
		place:Put("jelly/plate", foot, { scale = 0.94 * size, shadow = false })
		-- Belly and head wobble as one.
		local phase = index * 0.17
		place:Put("jelly/mould", foot, {
			scale = size * 0.98,
			colour = row[2],
			shadow = false,
			live = { breathe = 0.02, period = 2, phase = phase, far = 700 },
		})
		local cframe = foot * CFrame.new(0, row[5] * size, 0)
		local thing, life = place:Put(row[3], cframe, {
			scale = row[4] * size,
			shadow = false,
			live = { bob = 3, sway = 5, period = 8, far = 700 },
		})
		if row[3] == "jelly/piano" then
			place.Data.keys = {}
			for k = 0, 1 do
				place.Data.keys[k + 1] = {
					at = cframe * CFrame.new((3.5 * k - 0.4) * row[4] * size, 0, 17 * row[4] * size),
					thing = place:Put("jelly/keys", cframe, { scale = row[4] * size, shadow = false }),
				}
			end
			life:Stop() -- its keys must stay where its keyboard is
			thing:PivotTo(cframe)
			place.Data.piano = cframe.Position
		end
		local head, hers = place:Put(row[1], foot * CFrame.new(0, 90 * size, 0), {
			scale = size * 1.02,
			shadow = false,
			live = { breathe = 0.026, sway = 2, period = 2, phase = phase, far = 900 },
		})
		place:Watch(head, { life = hers, near = 480, turn = 3, hop = 7 })
	end
end

-- One island for each two hundred studs, on the side the one below it is not.
local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 200))
	for index = 1, count do
		local size = rng:Float(1.25, 1.55)
		local share = 0.1 + (index - 0.5) / count * 0.8
		local cframe = place:At(share, index * 0.382 + 0.2, rng:Float(120, 178 - 20 * size))
		local live = { breathe = 0.02, period = 2, phase = index * 0.3, far = 420 }
		place:Put("jelly/isle_cake", cframe, { scale = size, shadow = false, live = live })
		local side = index % 2 * 2 - 1
		place:Put(
			if index % 2 == 0 then "jelly/lolly" else "jelly/cane",
			cframe * CFrame.new(-8 * side * size, 2.4 * size, -4 * size),
			{ scale = size * 1.5, live = { sway = 6, period = 2, phase = index * 0.3, far = 500 } }
		)
		local thing, life =
			place:Put("jelly/gummy", cframe * CFrame.new(5 * side * size, 14.4 * size, 5 * size), {
				scale = 0.42 * size,
				colour = BEARS[index % #BEARS + 1],
				live = { hop = 1.4, period = 1, far = 420 },
			})
		place:Watch(thing, {
			life = life,
			near = 200,
			turn = 4,
			hop = 5,
			seen = function(on)
				place:Swap(thing, if on then "jelly/gummy_glad" else "jelly/gummy")
			end,
		})
	end
	for index = 1, place:Few(4) do
		local cframe = place:At(0.06 + index * 0.2, index * 0.618 + 0.45, if index % 2 == 0 then 152 else 104)
		local live = { bob = 9, period = 4, phase = index * 0.3, far = 600 }
		local size = 1.5 + 0.5 * (index % 3)
		place:Put("jelly/medusa", cframe, { scale = size, shadow = false, live = live })
		place:Put("jelly/arms", cframe, {
			scale = size,
			shadow = false,
			live = { bob = 9, sway = 10, period = 4, phase = index * 0.3 - 0.08, far = 600 },
		})
	end
end

-- Large and far: a bubble with somebody in it. One bathes, one is a whale that has not found out yet.
local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 200))
	for index = 1, count do
		local size = rng:Float(2.7, 3.3)
		local cframe = place:At(
			0.05 + (index - 0.5) / count * 0.88,
			index * 0.382 + 0.05,
			330 + 22 * size + rng:Float(0, 30)
		)
		local live = { bob = 5, drift = 3, period = 12, phase = index * 0.37, far = 1000 }
		place:Put("jelly/bubble", cframe, { scale = size, shadow = false, live = live })
		if index % 2 == 1 then
			-- Bather and bath turn as one: only the bubble stays.
			place:Put(
				"jelly/tub",
				cframe * CFrame.new(0, -12 * size, 0),
				{ scale = size, shadow = false, live = live }
			)
			local thing, life =
				place:Put("jelly/gummy_glad", cframe * CFrame.new(0, 0.6 * size, -0.4 * size), {
					scale = 0.36 * size,
					colour = BEARS[index % #BEARS + 1],
					shadow = false,
					live = live,
				})
			place:Watch(thing, { life = life, near = 460, turn = 2, hop = 2 })
		else
			local thing, life =
				place:Put("jelly/calf", cframe, { scale = 0.44 * size, shadow = false, live = live })
			place:Watch(thing, { life = life, near = 460, turn = 2, tilt = 0.4 })
		end
	end
	-- A young whale on its round.
	place.Data.calf = place:Put("jelly/calf", place:At(0.38, 0, 330), { scale = 1.35, shadow = false })
end

return {
	Id = "jelly",

	Floor = Medusa.Build,
	Gate = Medusa.Gate,
	Burst = Medusa.Burst,
	FloorStep = Medusa.Step,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
	end,

	Step = function(place: Any, beat: number)
		local data = place.Data
		if data.calf then
			local a = 1.7 - beat * 0.024
			local at = place:At(0.27, a / TAU, 378, 12 * math.sin(beat * math.pi / 4 + 1)).Position
			-- It looks where it swims.
			data.calf:PivotTo(
				CFrame.new(at)
					* CFrame.Angles(0, -a + math.pi, 0)
					* CFrame.Angles(
						-0.2 * math.cos(beat * math.pi / 4 + 1),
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

	-- From far away: the jellyfish and her light; two heads and a bubble. At most 12 parts, both together.
	Outline = function(place: Any, kind: string)
		local over = CFrame.Angles(-math.pi / 2, 0, 0)
		if kind == "floor" then
			for _, name in { "jelly/bell", "jelly/bell_light" } do
				place:Put(name, place:At(0, 0, 0, -40) * over, { scale = 2.6, shadow = false })
			end
			return
		end
		local tall = (place.Height - HAT) / #HERD
		for index = 1, #HERD, 2 do
			local at = place:At(0, index * 0.3, 0, HAT + (index - 0.3) * tall)
			place:Put(HERD[index][1], at, { scale = 1.5, shadow = false })
		end
		place:Put("jelly/plate", place:At(0.52, 0, 0), { scale = 1, shadow = false })
		place:Put("jelly/isle_cake", place:At(0.3, 0.38, 200), { scale = 2.2, shadow = false })
	end,

	-- For the Tower screen: the lowest 300 studs, seen from +x.
	Picture = function(place: Any)
		local at = place:At(0, 0, 0)
		for index, row in
			{
				{ "jelly/plate", 0, 0, 0, 0.94 },
				{ "jelly/mould", 0, 0, 0, 0.98, HERD[1][2] },
				{ "jelly/piano", 0, 30, 0, 1.1 },
				{ "jelly/frog", 0, 90, 0, 1.02 },
				{ "jelly/plate", 0, 122, 0, 0.94 },
				{ "jelly/mould", 0, 122, 0, 0.98, HERD[2][2] },
				{ "jelly/fish", 0, 156, 0, 1.35 },
				{ "jelly/axolotl", 0, 212, 0, 1.02 },
				{ "jelly/medusa", -92, 190, 40, 2.6 },
				{ "jelly/arms", -92, 190, 40, 2.6 },
				{ "jelly/isle_cake", 104, 82, 0, 1.4 },
				{ "jelly/gummy_glad", 104, 104, 10, 0.6, BEARS[2] },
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
