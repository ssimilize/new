--[[
	Fluff Peaks: morning in a bed as large as the sky, and nobody wants to get up.

	The tower is the neck of a llama without an end. Around it pillows and tufts with somebody on them and somebody hanging
	below; behind the way beasts of cloud, as large as towns, asleep with all paws hanging down. The rule of the world: it
	breathes. Everything fills and sinks together, eight beats a breath, ground and beasts and hills. And it is made of
	dust: whoever touches a puff makes the whole neighbourhood sneeze.
]]

local Wool = require(game:GetService("ReplicatedStorage").Systems.WorldFluff.Wool)

local Ceiling = require(script.Parent.Ceiling)
local Moments = require(script.Parent.Moments)

type Any = any

local BREATH = 8 -- beats, the same for everything: one lung
local STOREY = 60

local function breathing(much: number, more: Any?): Any
	local out: Any = { breathe = much, period = BREATH, phase = 0, far = 900 }
	for key, value in more or {} do
		out[key] = value
	end
	return out
end

local STOREYS = { "neck", "neck_scarf", "neck", "neck_nest" }

local function tower(place: Any)
	local count = math.ceil(place.Height / (STOREY * 1.25))
	local size = place.Height / count / STOREY
	for index = 0, count - 1 do
		place:Put("fluff/" .. STOREYS[index % 4 + 1], place:At(index / count, index * 0.31, 0), {
			scale = size,
			shadow = false,
			live = breathing(0.02, { far = 1000 }),
		})
	end
	-- Two storeys before the end she looks out of her own wool; the neck goes on: nobody knows why.
	local head = place:At((count - 2) / count, 0.55, 0) * CFrame.new(0, 0, 10 * size)
	place:Put("fluff/llama", head, { scale = size, shadow = false })
	place:Put("fluff/nightcap", head * CFrame.new(0, 11 * size, 56 * size) * CFrame.Angles(-0.3, 0, 0.2), {
		scale = size * 0.5,
		shadow = false,
		live = { sway = 4, period = 8 },
	})
	for side = -1, 1, 2 do
		local ear, life = place:Put(
			"fluff/llama_ear",
			head * CFrame.new(side * 12 * size, 9 * size, 55 * size) * CFrame.Angles(0, 0, side * -0.95),
			{
				scale = size,
				shadow = false,
				live = { sway = 9, period = if side == 1 then 3 else 4, far = 700 },
			}
		)
		place:Watch(ear, { life = life, near = 240, hop = 4 })
	end
end

local FOLK = { "sheep", "owl", "dustbunny", "alpaca", "chick", "mouse", "bottle" }
local HOME = { "hut", "bed", "pile", "tree", "hut", "brush" }
local LIGHT = { "lamp", "tree", "fence", "lamp", "pile" }

local function guest(place: Any, name: string, cframe: CFrame, scale: number)
	local thing, life = place:Put("fluff/" .. name, cframe, {
		scale = scale,
		live = { breathe = 0.05, sway = 3, period = 4, phase = scale },
	})
	place:Watch(thing, { life = life, near = 150, hop = 4 * scale, tilt = 0.3 })
end

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 46))
	for index = 1, count do
		local size = rng:Float(1, 1.4)
		local pillow = index % 2 == 0
		local share = 0.1 + (index - 0.5) / count * 0.82
		local cframe = place:At(share, index * 0.382 + 0.1, rng:Float(100, 175 - 22 * size))
		place:Put(
			if pillow then "fluff/pillow" else "fluff/tuft",
			cframe,
			{ scale = size, shadow = false, live = breathing(0.03, { bob = 1.5, far = 700 }) }
		)
		place:Put("fluff/" .. HOME[(index - 1) % #HOME + 1], cframe * CFrame.new(-6 * size, 0, -2 * size), {
			scale = size * 1.15,
			live = { breathe = 0.03, period = 4 },
		})
		guest(
			place,
			FOLK[(index - 1) % #FOLK + 1],
			cframe * CFrame.new(4.5 * size, 0.3, 5 * size),
			size * 1.6
		)
		place:Put("fluff/" .. LIGHT[(index - 1) % #LIGHT + 1], cframe * CFrame.new(10 * size, 0, -2 * size), {
			scale = size,
			live = { sway = 3, period = 4 },
		})
		-- Those who climb see the undersides: somebody always hangs there.
		local below = cframe
			* CFrame.new(rng:Float(-7, 7) * size, (if pillow then -10 else -9) * size, 6 * size)
		guest(place, if pillow then "bat" else "sloth", below, size * 1.5)
	end
	for index = 1, 6 do
		local bee = index % 2 == 0
		local thing, life = place:Put(
			if bee then "fluff/bee" else "fluff/moth",
			place:At(0.06 + index * 0.14, index * 0.27 + 0.2, rng:Float(120, 170)),
			{ scale = 3, live = { bob = 5, drift = 8, sway = 8, period = if bee then 4 else 8 } }
		)
		place:Watch(thing, { life = life, near = 200, turn = 2 })
	end
end

local BEASTS = { "bear", "whale", "rabbit" }

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 60))
	for index = 1, count do
		local size = rng:Float(2, 2.9)
		local cframe = place:At(
			0.05 + (index - 0.5) / count * 0.86,
			index * 0.382 + 0.3,
			306 + 36 * size + rng:Float(0, 40)
		)
		place:Put("fluff/" .. BEASTS[index % 3 + 1], cframe * CFrame.Angles(0, rng:Float(-0.6, 0.6), 0), {
			scale = size,
			shadow = false,
			live = breathing(0.045, { bob = 4 }),
		})
	end
	count = place:Few(math.floor(place.Height / 66))
	for index = 1, count do
		local size = rng:Float(1.8, 2.6)
		local thing, life = place:Put(
			"fluff/peak",
			place:At(
				0.02 + (index - 0.5) / count * 0.86,
				index * 0.382 + 0.12,
				304 + 21 * size + rng:Float(0, 50)
			),
			{ scale = size, shadow = false, live = breathing(0.05, { bob = 3 }) }
		)
		place:Watch(thing, { life = life, near = 300, turn = 1.5, hop = 6 })
	end
end

local function down(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 42))
	for index = 1, count do
		local outer = index % 3 ~= 0
		local size = if outer then rng:Float(2, 4) else rng:Float(0.8, 1.3)
		local radius = if outer then 306 + 17 * size + rng:Float(0, 90) else rng:Float(88, 165)
		place:Put("fluff/bank", place:At(0.04 + (index - 0.5) / count * 0.88, index * 0.618, radius), {
			scale = size,
			shadow = false,
			live = breathing(0.04, { drift = 6 }),
		})
	end
	-- Feather rain: they sink a little and are blown up again.
	for index = 1, place:Few(24) do
		local radius = if index % 2 == 0 then rng:Float(85, 178) else rng:Float(302, 350)
		place:Put(
			"fluff/feather",
			place:At(rng:Float(0.04, 0.95), index * 0.618, radius)
				* CFrame.Angles(rng:Float(-1, 1), rng:Float(0, 6), 0),
			{
				scale = rng:Float(1, 2.4),
				shadow = false,
				live = { drift = 14, bob = 12, sway = 40, period = 8 },
			}
		)
	end
end

-- ─── Air and dust ───────────────────────────────────────────────────────────────────

local Dust = { bump = 0 }

local function step(place: Any)
	local data = place.Data
	local eye = place:Eye()
	local on = eye.Y > place.Floor - 4 and eye.Y < place.Top
	if on ~= (data.air ~= nil) then
		if on then
			data.air = place.Stage.Light:Push("fluff.air", Wool.AIR, 0.3)
		else
			data.air:Release(0.3)
			data.air = nil
		end
	end
	if not data.owned then
		data.owned = true
		place:Own(function()
			if data.air then
				data.air:Release(0.3)
				data.air = nil
			end
			data.owned = nil
		end)
	end
	if on and Dust.bump > 0 then
		Dust.bump = 0
		local stage = place.Stage
		local camera = workspace.CurrentCamera.CFrame
		stage.Fx:Burst("feathers", camera * CFrame.new(0, 0, -26), { size = 4 })
		stage.Sound:Play("sneeze", { volume = 0.9 })
		stage.Camera:Kick({ fov = 4 })
		-- And one after the other everybody near catches it.
		for index = 1, 3 do
			stage.Sound:Play("sneeze", {
				at = camera * CFrame.new((index - 2) * 60, 0, -60),
				volume = 0.6,
				pitch = 1 + index * 0.25,
				delay = 0.2 + index * 0.22,
			})
		end
	end
end

return {
	Id = "fluff",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		down(place)
	end,
	Step = step,

	-- From far away: the neck, two sleepers, the pillows. At most 12 parts, both together.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put("fluff/floor_pillow", place:At(0, index / 3, 215), { scale = 3.2, shadow = false })
			end
		else
			for index = 0, 3 do
				place:Put(
					if index == 1 then "fluff/neck_scarf" else "fluff/neck",
					place:At(index / 4, index * 0.3, 0),
					{ scale = place.Height / 4 / STOREY, shadow = false }
				)
			end
			for index = 0, 2 do
				place:Put(
					"fluff/" .. BEASTS[index + 1],
					place:At(0.2 + index * 0.27, index * 0.37 + 0.2, 400),
					{ scale = 3, shadow = false }
				)
			end
		end
	end,

	Moments = Moments.List,

	-- The flyer touched a puff (init.luau hears it).
	Bump = function()
		Dust.bump = 1
	end,

	Items = {
		star = "fluff/star",
		ring = "fluff/ring",
		glow = "fluff/glow",
		hazard = "fluff/puff",
		nest = "fluff/nest",
		cell = "fluff/cell",
	},
}
