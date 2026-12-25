--!strict
--[[
	Film: the Crow Screen (design/wild/lands/toon.md, four corners, south-east). Every evening at six a silent film runs on the bed sheet: what
	players did in the meadows today, each played by his own monster in front of the real thing, cut out like paper. Pure: which scenes, when,
	and who stands where in each picture.

		Film.program(moments) -> { scene }          up to SCENES: every player once before anybody twice, no act twice in a row; with too few
		                                            the land plays its own (OWN)
		Film.long(film) -> seconds
		Film.now(film, unix) -> part, index, share  "leader" (3, 2, 1) | "scene" | "end" (who sits before it waves out of it); nil: not running
		Film.pose(what, share, h, n) -> picture     what each one does; h = how tall she is as a share of the picture
	moment, scene = { what, user, name, line, stuff, coat, size, prop? }      film = { at, scenes }
	picture = { pets = { { x, y, h, roll, flip } }, prop = { x, y, h, roll } | nil, rings = { { x, y, r } }, heart = share | nil }
	          x, y: shares of the picture, y = where the feet are, 0 = its upper edge; rings: r = share of its height
]]

local Film = {}

local sin, cos, pi, abs, min, max = math.sin, math.cos, math.pi, math.abs, math.min, math.max

Film.HOUR = 18.1
Film.SCENES = 6
Film.LEADER, Film.SCENE, Film.END = 3.6, 9, 9
Film.RATE = 12 -- pictures a second
Film.FLOOR = 0.84
Film.TALL = { 0.17, 0.25, 0.36, 0.5 } -- of the picture, by size
Film.AT = { x = 575, z = 575 } -- the sheet
Film.SEES = 130 -- studs: whoever is nearer sees it, and is in its last scene
Film.STARS = 40 -- once a day, for whoever stays to the end

-- What stands there: recipe, how tall in the picture, how tall it is (when land/Sizes does not know), turned, a piece on top { recipe, up, pitch }.
local PROPS: { [string]: { any } } = {
	shot = { "toon/decor_cannon", 0.26, 4, -math.pi / 2, { "toon/decor_cannon_barrel", 3.4, -math.rad(35) } },
	floated = { "toon/balloon", 0.42, 43 },
	gong = { "toon/decor_gong", 0.52, 9, 0, { "toon/decor_gong_sun", 6.3, 0 } },
	leant = { "toon/dog_far", 0.4, 640, math.pi / 2 },
	under = { "toon/dog_far", 0.44, 640, math.pi / 2 },
	climbed = { "toon/stalk", 0.95, 107 },
}
Film.PROPS = PROPS

-- Sounds: { share, name of the stage, pitch }.
Film.KEYS = {
	shot = { { 0.32, "bang", 1.2 }, { 0.8, "thud", 1.3 } },
	floated = { { 0.08, "whoosh", 1.2 }, { 0.92, "pop", 1 } },
	gong = { { 0.4, "bell", 1 } },
	dents = { { 0.16, "ding", 1 }, { 0.36, "ding", 1.26 }, { 0.56, "ding", 1.5 }, { 0.76, "ding", 2 } },
	leant = { { 0.34, "effort", 1 }, { 0.5, "roll", 0.8 } },
	under = { { 0.3, "breath", 0.8 }, { 0.9, "land", 0.8 } },
	climbed = { { 0.2, "jump", 1 }, { 0.4, "jump", 1.2 }, { 0.6, "jump", 1.4 }, { 0.86, "star", 1 } },
	touched = { { 0.34, "jump", 1.3 }, { 0.38, "bounce", 1 } },
	nosed = { { 0.52, "heart", 1 } },
} :: { [string]: { any } }

-- Nobody has been here today: then the meadow plays what it likes best.
Film.OWN = {
	{ what = "nosed", line = "budling", other = "staticat", size = 1, user = 0, name = "" },
	{ what = "climbed", line = "staticat", size = 0, user = 0, name = "" },
	{ what = "leant", line = "bubblin", size = 2, user = 0, name = "" },
} :: { any }

function Film.program(moments: { any }): { any }
	local out: { any }, used: { [any]: boolean } = {}, {}
	local users: { [any]: number } = {}
	for round = 1, Film.SCENES do
		for i = #moments, 1, -1 do -- the newest first
			local one = moments[i]
			if #out < Film.SCENES and not used[one] and (users[one.user] or 0) < round then
				used[one] = true
				users[one.user] = (users[one.user] or 0) + 1
				table.insert(out, one)
			end
		end
	end
	for i = 1, #Film.OWN do
		if #out < 3 then
			table.insert(out, Film.OWN[i])
		end
	end
	-- as different as they can be, one after the other
	for i = 2, #out - 1 do
		if out[i].what == out[i - 1].what then
			for k = i + 1, #out do
				if out[k].what ~= out[i - 1].what then
					out[i], out[k] = out[k], out[i]
					break
				end
			end
		end
	end
	return out
end

function Film.long(film: any): number
	return Film.LEADER + #film.scenes * Film.SCENE + Film.END
end

function Film.now(film: any, unix: number): (string?, number, number)
	local t = unix - film.at
	if t < 0 or t >= Film.long(film) then
		return nil, 0, 0
	elseif t < Film.LEADER then
		return "leader", 0, t / Film.LEADER
	end
	t -= Film.LEADER
	local i = t // Film.SCENE + 1
	if i <= #film.scenes then
		return "scene", i, t % Film.SCENE / Film.SCENE
	end
	return "end", 0, (t - #film.scenes * Film.SCENE) / Film.END
end

local function smooth(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- From a to b while the share runs from s0 to s1, on short paper legs.
local function walk(s: number, s0: number, s1: number, a: number, b: number): (number, number)
	local t = math.clamp((s - s0) / (s1 - s0), 0, 1)
	local steps = if t > 0 and t < 1 then abs(sin(t * 7 * pi)) * 0.02 else 0
	return a + (b - a) * t, Film.FLOOR - steps
end

local function rings(s: number, from: number, x: number, y: number): { any }
	local list = {}
	for i = 0, 2 do
		local t = (s - from - i * 0.05) / 0.3
		if t > 0 and t < 1 then
			table.insert(list, { x, y, 0.1 + 0.8 * t })
		end
	end
	return list
end

function Film.pose(what: string, s: number, h: number, n: number?): any
	local F = Film.FLOOR
	local tall = if PROPS[what] then PROPS[what][2] else 0.36
	if what == "shot" then
		local shake = if s < 0.32 then 3 * sin(s * 190) * smooth(s * 3) else 14 * math.exp(-(s - 0.32) * 24)
		local pet: any = nil
		if s >= 0.32 then
			local t = min(1, (s - 0.32) / 0.48)
			local bow = if t < 1 then 4 * 0.42 * t * (1 - t) else 0
			pet = { 0.24 + 0.58 * t, F - 0.24 * (1 - t) - bow, h, if t < 1 then 720 * t else 0, false }
		end
		return { pets = { pet }, prop = { 0.19, F, tall, -shake }, rings = rings(s, 0.32, 0.28, F - 0.3) }
	elseif what == "floated" then
		local x = 0.06 + 0.86 * s
		local up = 0.36 * smooth(s * 5) - (if s > 0.92 then 0.36 * ((s - 0.92) / 0.08) ^ 2 else 0)
		local bob = 0.02 * sin(s * 9 * pi)
		local pop = s > 0.92
		return {
			pets = { { x, F - up + bob, h, 9 * sin(s * 7 * pi), false } },
			prop = { x, F - up + bob - h * 0.8, if pop then 0 else tall, 4 * sin(s * 5 * pi) },
			rings = rings(s, 0.92, x, F - up - h),
		}
	elseif what == "gong" then
		local x, y = walk(s, 0, 0.34, 0.02, 0.4)
		local hit = if s > 0.34 and s < 0.46 then sin((s - 0.34) / 0.12 * pi) else 0
		local after = max(0, s - 0.4)
		return {
			pets = {
				{ x + 0.08 * hit, y - (if s > 0.62 then 0.07 * abs(sin(s * 22)) else 0), h, 22 * hit, false },
			},
			prop = { 0.7, F, tall, if after > 0 then 16 * sin(after * 60) * math.exp(-after * 5) else 0 },
			rings = rings(s, 0.4, 0.7, F - tall * 0.55),
		}
	elseif what == "dents" then
		local t = s * 5
		local k = min(3, math.floor(max(0, t - 0.3)))
		local f = math.clamp(t - 0.3 - k, 0, 1)
		local from, to = 0.04 + 0.2 * k, 0.04 + 0.2 * (k + 1)
		local out = { { to, F, 0.06 + 0.3 * f } }
		return {
			pets = {
				{
					if t < 0.3 then 0.04 else from + (to - from) * min(1, f * 1.4),
					F - 0.2 * sin(pi * min(1, f * 1.4)),
					h * (0.7 + 0.2 * k),
					0,
					false,
				},
			},
			rings = if f > 0.7 then out else {},
		}
	elseif what == "leant" then
		local x, y = walk(s, 0, 0.3, 0.02, 0.3)
		local push = smooth((s - 0.34) / 0.16)
		local roll = smooth((s - 0.46) / 0.4)
		return {
			pets = { { x + 0.2 * roll, y, h, 14 * push * (1 - roll), false } },
			prop = { 0.62 + 0.24 * roll, F, tall, 8 * push + 24 * sin(pi * roll) },
			rings = {},
		}
	elseif what == "under" then
		local up = 0.36 * smooth(s / 0.25) * (1 - smooth((s - 0.82) / 0.1))
		local x, y = walk(s, 0.25, 0.8, 0.02, 0.96)
		return {
			pets = { { x, y, h * 0.7, 0, false } },
			prop = { 0.5, F - up, tall, 2.5 * sin(s * 70) * (if up > 0.3 then 1 else 0) },
			rings = {},
		}
	elseif what == "climbed" then
		local t = min(4, s * 5)
		local k, f = math.floor(t), t % 1
		local side = if k % 2 == 0 then 1 else -1
		local top = s > 0.8
		return {
			pets = {
				{
					if top then 0.5 else 0.5 + side * 0.13 * cos(pi * f),
					(if top then 0.3 else F - 0.135 * (k + smooth(f)) - 0.07 * sin(pi * f)),
					h,
					if top then 0 else -side * 20 * sin(pi * f),
					side < 0,
				},
			},
			prop = { 0.5, F + 0.13, tall, 1.6 * sin(s * 5 * pi) },
			rings = rings(s, 0.84, 0.5, 0.24),
		}
	elseif what == "nosed" then
		local a, y = walk(s, 0, 0.46, 0.04, 0.41)
		local lean = 8 * smooth((s - 0.46) / 0.08)
		return {
			pets = { { a, y, h, lean, false }, { 1 - a, y, h, -lean, true } },
			rings = {},
			heart = if s > 0.52 then smooth((s - 0.52) / 0.12) else nil,
		}
	elseif what == "end" then -- who sits there now, in a row, waving
		local many = n or 1
		local pets = {}
		for i = 1, many do
			local hop = 0.05 * abs(sin(s * 12 * pi / 2 + i * 1.7))
			pets[i] = { (i - 0.5) / many * 0.8 + 0.1, F - hop, h, 5 * sin(s * 20 + i * 2), false }
		end
		return { pets = pets, rings = {}, heart = if s > 0.5 then smooth((s - 0.5) / 0.1) else nil }
	end
	-- a golden thing: she goes there, it squashes, she flies up, turns over and comes down beside it
	local x, y = walk(s, 0, 0.32, 0.02, 0.42)
	local t = math.clamp((s - 0.36) / 0.4, 0, 1)
	local squash = if s > 0.3 and s < 0.44 then sin((s - 0.3) / 0.14 * pi) else 0
	return {
		pets = { { x - 0.14 * t, y - 4 * 0.5 * t * (1 - t), h, -360 * t, false } },
		prop = { 0.6, F, tall * (1 - 0.2 * squash), 9 * sin(s * 40) * (if t > 0 then (1 - t) else 0) },
		rings = rings(s, 0.36, 0.56, F - tall * 0.6),
	}
end

return Film
