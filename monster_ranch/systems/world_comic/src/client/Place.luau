--[[
	Place: Comic City as the Stack wants it (design/LAYERS.md 7.5).

	The tower is a pile of comic panels as big as houses, each storey turned a little on the one below, and out of the panels
	look those who live there. On top stands the masked comet. Around it open books fly with small heroes on them, bangs hang
	in the air and beat, houses stand on clouds of ink, and pages as high as houses. The ground is one round
	page, and so is the lid (Pages.luau).
]]

local Far = require(game:GetService("ReplicatedStorage").Packages.Far)

local Comet = require(script.Parent.Comet)
local Moments = require(script.Parent.Moments)
local Pages = require(script.Parent.Pages)

type Any = any

local STOREY = 60
local HIGH = 0.4 -- share of the world up to which the tower goes
local KIDS = { "hero_cat", "hero_bunny" }
local BANGS = { "pow", "zap", "wow" }

local function tower(place: Any)
	local count = math.max(1, math.floor(place.Height * HIGH / STOREY + 0.5))
	local scale = place.Height * HIGH / count / STOREY
	for index = 0, count - 1 do
		Far.Put(
			place,
			if index % 2 == 0 then "comic/storey_one" else "comic/storey_two",
			place:At(0, 0, 0, index * STOREY * scale) * CFrame.Angles(0, 0.5 + index * 0.22, 0),
			{
				scale = scale,
				shadow = false,
				live = { breathe = 0.014, period = 2, phase = -index * 0.2, far = 1000 },
				dim = 330, -- studs: from there on its ink is thinner than a point of the screen
			}
		)
	end
	Comet.Build(place, place:At(0, 0, 0, place.Height * HIGH), scale)
end

local function near(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 50))
	place.Data.bangs = {}
	for index = 1, count do
		local size = rng:Float(0.95, 1.25)
		local share = 0.06 + (index - 0.5) / count * 0.72
		local cframe = place:At(share, index * 0.382 + 0.1, rng:Float(112, 170 - 20 * size))
		if index % 4 == 0 then
			-- A bang on its own, big, on the beat.
			local thing, life = place:Put("comic/bang_" .. BANGS[(index // 4) % 3 + 1], cframe, {
				scale = size * 1.7,
				shadow = false,
				live = { breathe = 0.09, sway = 6, period = 1, phase = index * 0.3, far = 700 },
			})
			table.insert(place.Data.bangs, { thing = thing, life = life, at = cframe.Position })
			continue
		end
		Far.Put(place, "comic/book", cframe, {
			scale = size,
			shadow = false,
			live = { bob = 2, sway = 3, period = 8, phase = index * 0.27, far = 700 },
		})
		for k = 0, index % 2 do
			local x = if index % 2 == 0 then 0 else (k * 2 - 1) * 10 * size
			local big = size * (1.85 - 0.25 * k)
			local thing, life = Far.Put(
				place,
				"comic/" .. KIDS[(index // 2 + k) % 2 + 1],
				cframe * CFrame.new(x, 0.5, 4 * size),
				{
					scale = big,
					live = { sway = 5, hop = 1.2, period = 2, phase = index * 0.21 + k * 0.5 },
				}
			)
			place:Watch(thing.instance, { life = life, near = 200, turn = 5, hop = 3 * big, tilt = 0.25 })
		end
	end
end

local function far(place: Any)
	local rng = place.Rng
	local count = place:Few(math.floor(place.Height / 38))
	for index = 1, count do
		local share = 0.02 + (index - 0.5) / count * 0.7
		local angle = index * 0.382 + 0.3
		if index % 3 == 0 then
			place:Put(
				if index % 2 == 0 then "comic/page_one" else "comic/page_two",
				place:At(share, angle, 350 + rng:Float(0, 30)) * CFrame.Angles(0.12, 0, 0),
				{
					scale = rng:Float(1, 1.3),
					shadow = false,
					live = { bob = 3, sway = 2.5, period = 8, phase = index * 0.3, far = 900 },
				}
			)
		else
			Far.Put(place, "comic/block", place:At(share, angle, 335 + rng:Float(0, 40), -40), {
				scale = rng:Float(0.95, 1.35),
				shadow = false,
				live = { bob = 3, period = 8, phase = index * 0.17, far = 900 },
			})
		end
	end
end

-- A bang is flat: from its edge it is a stick, from behind a black hole. So it always shows its front to the flyer.
local function face(place: Any)
	local eye = place:Eye()
	for _, bang in place.Data.bangs or {} do
		local to = eye - bang.at
		if bang.thing.Parent and to.Magnitude < 700 and Vector3.new(to.X, 0, to.Z).Magnitude > 1 then
			bang.life:Move(CFrame.lookAt(bang.at, eye) * CFrame.Angles(0, math.pi, 0))
		end
	end
end

local Pack
local function step(place: Any, beat: number, dt: number?)
	if Pack.Bang then
		-- Every ring makes its word, louder the longer the row.
		local chain, eye = Pack.Bang, place:Eye()
		if eye.Y > place.Floor and eye.Y < place.Top then
			Pack.Bang = false
			Comet.Cheer(place)
			place.Stage.Fx:Pop(
				({ "POW!", "ZAP!", "BAM!", "WOW!" })[(chain - 1) % 4 + 1],
				CFrame.new(eye) * CFrame.new(0, 26, 0) + (eye * Vector3.new(1, 0, 1)).Unit * -30,
				{ colour = place.Colours.accent, size = 1 + math.min(chain, 8) * 0.07, life = 0.7 }
			)
		else
			Pack.Bang = false
		end
	end
	face(place)
	Comet.Step(place, beat, dt or 1 / 60)
	Far.Step(place, dt or 1 / 60)
end

Pack = {
	Id = "comic",

	Floor = Pages.Build,
	Gate = Pages.Gate,
	Burst = Pages.Burst,

	Build = function(place: Any)
		tower(place)
		near(place)
		far(place)
		Pages.Lid(place)
	end,
	Step = step,

	-- From far away: the tower with the comet on it, houses, a page, three panels of the floor. At most 12 parts.
	Outline = function(place: Any, kind: string)
		if kind == "floor" then
			place:Put("comic/pane_star", place:At(0, 0.1, 200), { scale = 2.2, shadow = false })
			place:Put("comic/pane_star", place:At(0, 0.6, 200), { scale = 2.2, shadow = false })
			return
		end
		local high = place.Height * HIGH
		place:Put("comic/storey_one", place:At(0, 0, 0), { scale = high / STOREY / 2, shadow = false })
		place:Put("comic/block", place:At(0.3, 0.3, 335), { scale = 1.7, shadow = false })
		place:Put("comic/page_one", place:At(0.62, 0.72, 350), { scale = 1.6, shadow = false })
		place:Put("comic/bang_pow", place:At(0.6, 0, 0), { scale = 5, shadow = false })
	end,

	Moments = Moments.List,

	Items = {
		star = "comic/star",
		ring = "comic/ring",
		glow = "comic/glow",
		hazard = "comic/bomb",
		nest = "comic/nest",
		cell = "comic/cell",
	},

	Bang = false, -- init.luau: the length of the row, when a ring was hit
} :: Any

return Pack
