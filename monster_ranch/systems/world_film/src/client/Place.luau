--[[
	Film City: an old cartoon that somebody has wound up again. Everything is ink and paper; only the player, the pets and
	the stars have a colour (Cel.AIR takes the grey filter off as long as somebody is in here).

	The tower: houses on each other's heads that dance, a wave runs up through them on the beat. Around it tins of film and
	torn-off streets with somebody at home, behind the way the skyline, which dances too. Everything moves in the twelve
	drawings a second of the old film. The rule of the world: the film skips. Now and then by itself, and always when the
	flyer hits a torn frame: the picture stands, jumps, and scratches run through it.
]]

local Cel = require(game:GetService("ReplicatedStorage").Systems.WorldFilm.Cel)

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)

type Any = any

local HOUSES = { "film/house_baker", "film/house_night", "film/house_cinema", "film/house_clock" }
local HOUSE = 4.6 -- times as big as drawn
local STOREY = 10.6 * HOUSE

local function tower(place: Any)
	local count = math.ceil(place.Height / STOREY)
	local size = place.Height / count
	for index = 0, count - 1 do
		local cframe = place:At(index / count, index * 0.13, 0)
		local thing, life = place:Put(HOUSES[index % 4 + 1], cframe, {
			scale = HOUSE * size / STOREY * (0.96 + 0.05 * (index % 3)),
			shadow = false,
			-- One beat of delay from storey to storey: the dance climbs.
			live = { sway = 6, breathe = 0.025, period = 2, phase = -index * 0.19, poses = 12, far = 1000 },
		})
		place:Watch(thing, { life = life, near = 420, turn = 3, hop = 5 })
	end
end

local FOLK = { "cat", "bulldog", "frog", "teapot", "postbox", "flower", "alarm", "phone" }
local STUFF = { "lamp", "hydrant", "gramophone", "searchlight", "megaphone" }

-- Somebody at home. Upside down or not: they look at the flyer.
local function guest(place: Any, name: string, cframe: CFrame, scale: number)
	local thing, life = place:Put("film/" .. name, cframe, {
		scale = scale,
		live = { sway = 7, breathe = 0.05, period = 2, phase = scale, poses = 12 },
	})
	place:Watch(thing, { life = life, near = 150, hop = 4 * scale, tilt = 0.3 })
end

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 46))
	for index = 1, count do
		local size = rng:Float(1, 1.5)
		local street = index % 2 == 0
		local share = 0.1 + (index - 0.5) / count * 0.82
		local angle = index * 0.382 + 0.1
		local cframe = place:At(share, angle, rng:Float(100, 178 - 18 * size))
		place:Put(if street then "film/street" else "film/tin", cframe, {
			scale = size,
			shadow = false,
			live = { bob = 1.5, sway = 2, period = 8, poses = 12, far = 700 },
		})
		local folk = FOLK[(index - 1) % #FOLK + 1]
		local stuff = STUFF[(index - 1) % #STUFF + 1]
		if street then
			place:Put("film/hut", cframe * CFrame.new(-7 * size, 0, -3 * size), {
				scale = size * 1.2,
				live = { sway = 5, breathe = 0.04, period = 2, poses = 12 },
			})
		end
		guest(place, folk, cframe * CFrame.new(5 * size, 0.2, 5 * size), size * 1.35)
		place:Put("film/" .. stuff, cframe * CFrame.new(-4 * size, 0.2, 7 * size), {
			scale = size,
			live = { sway = 3, period = 4, poses = 12 },
		})
		-- Those who climb see the undersides: somebody always hangs there.
		if index % 2 == 1 then
			guest(
				place,
				FOLK[(index + 3) % #FOLK + 1],
				cframe * CFrame.new(-8 * size, -7.2 * size, 3 * size) * CFrame.Angles(math.pi, 0, 0),
				size * 1.1
			)
		end
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 26))
	for index = 1, count do
		local share = 0.03 + (index - 0.5) / count * 0.88
		local angle = index * 0.382 + 0.3
		local size = rng:Float(2.1, 3.3)
		local cframe = place:At(share, angle, 322 + 9 * size + rng:Float(0, 60))
		if index % 3 == 0 then
			place:Put("film/tin", cframe, {
				scale = size * 0.85,
				shadow = false,
				live = { bob = 3, sway = 3, period = 8, poses = 12, far = 900 },
			})
			place:Put("film/hut", cframe * CFrame.new(0, 0, 3 * size), { scale = size * 1.1, shadow = false })
		else
			-- The skyline on its own legs: it stands on nothing at all until somebody tells it.
			local thing, life =
				place:Put(if index % 3 == 1 then "film/block_chimney" else "film/block_bowler", cframe, {
					scale = size,
					shadow = false,
					live = {
						sway = 8,
						bob = 3,
						breathe = 0.02,
						period = 2,
						phase = index * 0.37,
						poses = 12,
						far = 900,
					},
				})
			place:Watch(thing, { life = life, near = 330, turn = 3, hop = 9 })
		end
	end
	for index = 1, 6 do
		local cframe = place:At(0.08 + index * 0.14, index * 0.29 + 0.05, if index % 2 == 0 then 165 else 318)
		local thing, life = place:Put("film/duck", cframe, {
			scale = 2 + 0.5 * (index % 3),
			live = { bob = 7, drift = 9, sway = 10, period = 8, poses = 12, far = 900 },
		})
		place:Watch(thing, { life = life, near = 260, turn = 2 })
	end
end

local function steam(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 40))
	for index = 1, count do
		local outer = index % 3 ~= 0
		local size = if outer then rng:Float(1.8, 3.6) else rng:Float(0.7, 1.2)
		local radius = if outer then 315 + 10 * size + rng:Float(0, 80) else rng:Float(84, 165)
		place:Put("film/steam", place:At(0.05 + (index - 0.5) / count * 0.86, index * 0.618, radius), {
			scale = size,
			shadow = false,
			live = { drift = 6, breathe = 0.04, period = 16, poses = 12, far = 900 },
		})
	end
end

-- ─── The film skips ─────────────────────────────────────────────────────────────────

local Film = { bump = 0, last = 0 }

-- Is the flyer (the camera) between the floor and the ceiling of this place?
local function inside(place: Any): boolean
	local y = place:Eye().Y
	return y > place.Floor - 4 and y < place.Top
end

local function step(place: Any, beat: number)
	local data = place.Data
	local on = inside(place)
	if on ~= (data.air ~= nil) then
		if on then
			data.air = place.Stage.Light:Push("film.colour", Cel.AIR, 0.25)
		else
			data.air:Release(0.25)
			data.air = nil
		end
	end
	if not data.owned then
		data.owned = true
		place:Own(function()
			if data.air then
				data.air:Release(0.25)
				data.air = nil
			end
			data.owned = nil
		end)
	end
	if not on then
		return
	end
	-- By itself: a blink of the lamp every eighth beat. After a hit: the picture burns.
	local turn = math.floor(beat / 8)
	if turn ~= Film.last then
		Film.last = turn
		place.Stage.Fx:Flash(Color3.fromRGB(244, 239, 226), 0.12, 0.16)
	end
	if Film.bump > 0 then
		Film.bump = 0
		place.Stage.Freeze(0.09)
		place.Stage.Fx:Flash(Color3.fromRGB(255, 214, 140), 0.3, 0.55)
		place.Stage.Sound:Play("rip", { volume = 0.9 })
		local burnt = place.Stage.Light:Push(
			"film.burn",
			{ exposure = 1.1, grain = 1, contrast = 0.6, vignette = 0.8 },
			0.02
		)
		burnt:Release(0.55)
	end
end

return {
	Id = "film",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		steam(place)
	end,
	Step = step,

	-- From far away: a stack of dancing houses, two of the skyline, the reels. At most 12 parts, both together.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("film/reel", place:At(0, index / 3, 215), { scale = 3.2, shadow = false })
			end
		else
			for index = 0, 3 do
				place:Put(
					HOUSES[index + 1],
					place:At(index / 4, 0, 0),
					{ scale = place.Height / 4 / 10.6, shadow = false }
				)
			end
			for index = 0, 1 do
				place:Put(
					if index == 0 then "film/block_chimney" else "film/block_bowler",
					place:At(0.3 + index * 0.35, index * 0.5 + 0.2, 330),
					{ scale = 4.4, shadow = false }
				)
			end
		end
	end,

	Moments = Moments.List,

	-- The flyer touched a torn frame (init.luau hears it).
	Bump = function()
		Film.bump = 1
	end,

	Items = {
		star = "film/star",
		ring = "film/ring",
		glow = "film/glow",
		hazard = "film/skip",
		nest = "film/nest",
		cell = "film/cell",
	},
}
