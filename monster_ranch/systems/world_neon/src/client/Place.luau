--[[
	Neon Stage: a night city that is one stage show. In the middle a tower of singing loudspeakers, on top of it a kitten a
	hundred studs tall who sings how high the player is; over her a crown of screens and a mirror ball. Around it records as
	islands with fans on them, behind the way stands full of light sticks, big screens with our pets, houses whose lamps run
	up on the beat. Light is the subject: dark violet bodies, few colours, pink, cyan, violet and gold.
]]

local Ceiling = require(script.Parent.Ceiling)
local Idol = require(script.Parent.Idol)
local Moments = require(script.Parent.Moments)

type Any = any

local TAU = 2 * math.pi
local STOREY = 60
local HIGH = 0.4 -- share of the world up to which the tower goes
local PINK, CYAN = Color3.fromRGB(255, 60, 160), Color3.fromRGB(50, 225, 255)
local SCREENS = { "kitten", "frog", "heart", "chick" }

local function tower(place: Any)
	local count = math.max(1, math.floor(place.Height * HIGH / STOREY + 0.5))
	local scale = place.Height * HIGH / count / STOREY
	for index = 0, count - 1 do
		local thing, life = place:Put(
			if index % 2 == 0 then "neon/storey_look" else "neon/storey_sing",
			place:At(0, 0, 0, index * STOREY * scale),
			{
				scale = scale,
				shadow = false,
				-- The bass runs up through them.
				live = { breathe = 0.022, period = 1, phase = -index * 0.16, far = 1000 },
			}
		)
		place:Watch(thing, { life = life, near = 420, turn = 1.4 + index * 0.5 })
	end
	local top = place:At(0, 0, 0, place.Height * HIGH)
	Idol.Build(place, top, scale)
	for index = 0, place:Few(4) - 1 do
		local a = (index + 0.5) / 4 * TAU
		place:Put(
			"neon/beam",
			top * CFrame.Angles(0, a, 0) * CFrame.new(0, -4, 28) * CFrame.Angles(0.62, 0, 0),
			{
				scale = 1.15,
				shadow = false,
				colour = if index % 2 == 0 then PINK else CYAN,
				live = { sway = 18, period = 8, phase = index * 0.25, far = 1200 },
			}
		)
	end
end

local function crown(place: Any)
	local middle = place:At(0.76, 0, 0)
	place:Put("neon/crown", middle, { shadow = false, live = { bob = 2, period = 8, far = 1200 } })
	for index = 0, 3 do
		place:Put(
			"neon/screen_" .. SCREENS[index + 1],
			middle * CFrame.Angles(0, index / 4 * TAU, 0) * CFrame.new(0, 0, 40) * CFrame.Angles(0.42, 0, 0),
			{
				scale = 1.25,
				shadow = false,
				live = { bob = 2, period = 8, phase = 0, far = 1200 },
			}
		)
	end
	place:Put("neon/ball", place:At(1, 0, 0, -6), {
		scale = 2.3,
		shadow = false,
		live = { spin = 1, period = 16, far = 1200 },
	})
end

local FANS = { "fan_cat", "fan_bear", "fan_bunny" }
local function fan(place: Any, index: number, cframe: CFrame, scale: number)
	local thing, life = place:Put("neon/" .. FANS[index % 3 + 1], cframe, {
		scale = scale,
		live = { sway = 9, hop = 1.4, period = 2, phase = index * 0.21 },
	})
	place:Watch(thing, { life = life, near = 200, turn = 5, hop = 3 * scale, tilt = 0.25 })
end

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 46))
	for index = 1, count do
		local size = rng:Float(1, 1.4)
		local share = 0.06 + (index - 0.5) / count * 0.86
		local cframe = place:At(share, index * 0.382 + 0.1, rng:Float(108, 172 - 20 * size))
		place:Put("neon/record", cframe, {
			scale = size,
			shadow = false,
			live = { spin = if index % 2 == 0 then 1 else -1, period = 32, far = 700 },
		})
		for k = 0, index % 3 do
			local x = (k - (index % 3) / 2) * 12 * size
			fan(
				place,
				index + k,
				cframe * CFrame.new(x, 0.1, 8 * size - math.abs(x) * 0.2),
				size * (1.7 - 0.2 * k)
			)
		end
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 30))
	for index = 1, count do
		local share = 0.03 + (index - 0.5) / count * 0.9
		local angle = index * 0.382 + 0.3
		local kind = index % 4
		if kind == 0 then
			local size = rng:Float(2, 2.6)
			place:Put(
				"neon/screen_" .. SCREENS[(index // 4) % 4 + 1],
				place:At(share, angle, 340 + rng:Float(0, 30)),
				{
					scale = size,
					shadow = false,
					live = { bob = 3, sway = 1.5, period = 8, far = 900 },
				}
			)
		elseif kind == 2 then
			place:Put("neon/house", place:At(share, angle, 336 + rng:Float(0, 40), -70), {
				scale = rng:Float(1, 1.4),
				shadow = false,
				live = { blink = 1, bob = 2, period = 8, far = 900 },
			})
		else
			local size = rng:Float(1.15, 1.6)
			-- It leans forward: those who climb look into its rows.
			local cframe = place:At(share, angle, 322 + 30 * (size - 1)) * CFrame.Angles(0.6, 0, 0)
			place:Put("neon/stand", cframe, { scale = size, shadow = false })
			place:Put("neon/stand_sticks", cframe, {
				scale = size,
				shadow = false,
				-- One wave through the whole city: the higher, the later.
				live = { sway = 5, hop = 2, period = 2, phase = share * 2, far = 1000 },
			})
		end
	end
end

local Pack
local function step(place: Any, beat: number, dt: number?)
	if Pack.Sigh then
		local y = place:Eye().Y
		if y > place.Floor and y < place.Top then
			Pack.Sigh = false
			Idol.Sigh(place)
		end
	end
	if Pack.Answer then
		local y = place:Eye().Y
		if y > place.Floor and y < place.Top then
			place.Data.answer = { beat = beat + 0.5, step = Pack.Answer }
		end
		Pack.Answer = false
	end
	local answer = place.Data.answer
	if answer and beat >= answer.beat then
		place.Data.answer = nil
		place.Stage.Sound:Note(answer.step, { volume = 0.35, grid = 0.5 })
		Idol.Cheer(place)
	end
	Idol.Step(place, beat, dt or 1 / 60)
end

Pack = {
	Id = "neon",

	Floor = Ceiling.Build,
	Gate = Ceiling.Gate,
	Burst = Ceiling.Burst,

	Build = function(place: Any)
		tower(place)
		crown(place)
		near(place)
		far(place)
	end,
	Step = step,

	-- From far away: the tower with the singer on it, two stands, three lamps of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			for index = 0, 2 do
				place:Put(
					if index == 1 then "neon/pad_star" else "neon/pad_heart",
					place:At(0, index / 3, 215),
					{ scale = 2.4, shadow = false }
				)
			end
		else
			local high = place.Height * HIGH
			place:Put("neon/storey_look", place:At(0, 0, 0), { scale = high / STOREY / 2, shadow = false })
			place:Put("neon/screen_kitten", place:At(0.76, 0.1, 0), { scale = 2.4, shadow = false })
			place:Put("neon/stand_sticks", place:At(0.3, 0.3, 330), { scale = 2, shadow = false })
		end
	end,

	Moments = Moments.List,

	Items = {
		star = "neon/star",
		ring = "neon/ring",
		glow = "neon/glow",
		hazard = "neon/amp",
		nest = "neon/nest",
		cell = "neon/cell",
	},

	Sigh = false, -- init.luau: the row of rings is broken
	Answer = false, -- init.luau: the length of the row, when a ring was hit
} :: Any

return Pack
