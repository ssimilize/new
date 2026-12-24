--[[
	Clashes: the ten meetings everybody knows and the six a power makes possible, as pure functions of time. t = 0 is the hit, on the one; the run-in begins at -0.2.
		They use only what every body has: place, turning, tilting, pressing flat, and the acts all families know.
	Whoever is hit is the clearest thing in the picture for the half second after it: before the winner and not behind it, the
	face to the lens, large enough to be read (picture.spec measures it).

		Clashes.of(winnerSize, loserSize, times?) -> { name, long, cues = { { t, fn(c) } }, pose = fn(c, t) -> winner, loser }
		c = { w, l = fighters; hw, hl = their homes; m = where they meet; tw, tl = their turns; dw, dl = heights in studs;
		      side = 1 when the loser is right of the winner; stage (Stand); gone = { w?, l? } (popped into something else since) }

	The two live in rows far apart (Places), so they meet between them: `meet` is how far the loser comes towards the winner.
	All lengths are shares of their heights, so nothing here changes when content/Big does. Its sound of second 0 is
	Stage's `clash`; here are only the noises of what follows.

	A pose: at, turn; pitch (nose up), roll, mid (height it tilts around, share), press (1 = as it is, 0.1 = pancake),
	run (studs a second: the legs go), tall (share of its height).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Places = require(ReplicatedStorage.Systems.Ring.Places)
local Track = require(script.Parent.Track)
local at, arc, wobble = Track.at, Track.arc, Track.wobble
local V = Vector3.new
local sin, cos, pi, clamp, min = math.sin, math.cos, math.pi, math.clamp, math.min
local RUN = -0.2

local function up(y: number): Vector3
	return V(0, y, 0)
end

-- From one place to another with a hop of `high` studs between the times a and b.
local function leap(t: number, a: number, b: number, from: Vector3, to: Vector3, high: number): Vector3
	local u = clamp((t - a) / (b - a), 0, 1)
	return from:Lerp(to, u) + up(high * arc(u))
end

local function hit(c, where: Vector3, size: number, kick: number)
	local stage = c.stage
	stage.Fx:Burst("smack", where, { size = size })
	stage.Camera:Kick({ fov = -kick, push = kick * 0.12 })
	stage.Camera:Shake(kick / 16)
	stage.Freeze(0.034 + 0.004 * kick)
end

local function sound(name: string, pitch: number?, volume: number?)
	return function(c)
		c.stage.Sound:Play(name, { at = c.l.at, pitch = pitch or 1, volume = volume or 1 })
	end
end

local function act(who: string, name: string, seconds: number?)
	return function(c)
		if not c.gone[who] then
			c[who]:Act(name, seconds)
		end
	end
end

-- Dust of the size of whoever makes it, and behind the two: for half a second whoever was hit is what one looks at.
local function land(c, where: Vector3, studs: number, shake: number)
	c.stage.Fx:Burst("land", where - V(0, 0, 0.35 * studs), { size = studs / 5 })
	c.stage.Fx:Wave(where, { size = studs / 8 })
	c.stage.Camera:Shake(shake)
	c.stage.Buzz(if shake > 0.3 then "heavy" else "medium")
end

local Clashes = {}

-- ─── Hill flattens house: a pancake ─────────────────────────────────────────────────
Clashes["32"] = {
	name = "pancake",
	long = 1.1,
	meet = 0.78,
	cues = {
		{ -0.2, sound("whoosh", 0.7) },
		{
			0,
			function(c)
				hit(c, c.m + up(0.1 * c.dl), c.dl / 5, 8)
				land(c, c.m, c.dw, 0.7)
			end,
		},
		{ 0.14, sound("deflate", 0.8) },
		{ 0.6, sound("pop", 0.8) },
		{ 0.5, act("w", "proud", 0.9) },
	},
	pose = function(c, t)
		local flat = at(t, {
			-0.05,
			1,
			"in",
			0,
			0.1,
			"hold",
			0.1,
			0.1,
			"out",
			0.2,
			0.34,
			0.3,
			0.2,
			"hold",
			0.56,
			0.24,
			"out",
			0.68,
			1.45,
			0.82,
			0.75,
			0.95,
			1.1,
			1.08,
			1,
		})
		if t > 0.3 and t < 0.56 then
			flat += 0.05 * wobble((t - 0.3) / 0.26, 3)
		end
		local front = c.m + V(c.side * 0.12, 0, 0.42) * c.dl -- it slides out from under the foot, towards us
		return {
			at = if t < 0.06
				then leap(t, RUN, 0, c.hw, c.m, c.dw * 0.35)
				else leap(t, 0.06, 0.36, c.m, c.hw, c.dw * 0.1),
			turn = c.tw,
			press = at(t, {
				RUN,
				1,
				"out",
				-0.12,
				1.2,
				0,
				1.05,
				"out",
				0.05,
				0.72,
				0.14,
				1.1,
				0.3,
				1.15,
				0.42,
				0.8,
				0.55,
				1,
			}),
		}, {
			at = if t < 0.02
				then c.hl:Lerp(c.m, at(t, { RUN, 0, "both", 0, 1 }))
				else c.m
					:Lerp(front, at(t, { 0.02, 0, "out", 0.24, 1 }))
					:Lerp(c.hl, at(t, { 0.24, 0, "out", 0.46, 0.4, "hold", 0.58, 0.4, 0.9, 1 })) + up(
					c.dl * 0.35 * arc((t - 0.6) / 0.3)
				),
			turn = c.tl * at(t, { 0, 1, 0.1, 0.35, "hold", 0.6, 0.35, 0.9, 1 }),
			roll = if t > 0.24 and t < 0.6 then 5 * sin(t * 40) else 0,
			mid = 0,
			press = flat,
		}
	end,
}

-- ─── Hill and horse: one stamp, and the wind takes it ───────────────────────────────
Clashes["31"] = {
	name = "stamp",
	long = 1.05,
	meet = 0,
	cues = {
		{ -0.2, sound("whoosh", 0.6) },
		{
			0,
			function(c)
				local foot = c.hw:Lerp(c.hl, 0.35)
				land(c, foot, c.dw * 0.8, 0.75)
				c.stage.Camera:Kick({ fov = 6 })
				c.stage.Freeze(0.05)
			end,
		},
		{ 0.05, sound("gust", 1) },
		{ 0.05, act("l", "tumble", 0.9) },
		{ 0.56, sound("bounce", 1) },
		{
			0.56,
			function(c)
				c.stage.Fx:Burst("dust", c.l.at, { size = c.dl / 5 })
			end,
		},
		{ 0.35, act("w", "proud", 0.9) },
	},
	pose = function(c, t)
		local fore = c.hw:Lerp(c.hl, 0.22)
		local far = c.hl + V(c.side * 0.5, 0, -0.9) * c.dl
		return {
			at = c.hw:Lerp(fore, at(t, { RUN, 0, "out", 0, 1, "hold", 0.25, 1, 0.6, 0 })),
			turn = c.tw,
			pitch = at(t, { RUN, 0, "out", -0.08, 15, "in", 0, -5, 0.12, 0 }),
			mid = 0,
			press = at(t, { RUN, 1, -0.08, 1.12, "in", 0, 0.8, 0.15, 1.05, 0.3, 1 }),
		}, {
			at = if t < 0.56
				then leap(t, 0.02, 0.56, c.hl, far, c.dl * 1.3)
				else leap(t, 0.56, 0.95, far, c.hl, c.dl * 0.35),
			turn = c.tl + at(t, { 0.02, 0, "line", 0.56, 540, "out", 0.95, 720 }),
			roll = at(t, { 0.02, 0, "line", 0.56, -360 * c.side, "hold", 0.561, 0 }),
			press = at(t, { 0, 1, "out", 0.1, 1.2, 0.5, 1.1, "in", 0.58, 0.5, 0.7, 1.2, 0.82, 0.9, 0.95, 1 }),
		}
	end,
}

-- ─── House sits on horse: the front half is squeezed out before it, and looks at us ───
Clashes["21"] = {
	name = "sofa",
	long = 1.15,
	meet = 0.55,
	cues = {
		{ -0.2, sound("jump", 0.8) },
		{ -0.16, act("w", "sit", 0.9) },
		{
			0,
			function(c)
				hit(c, c.m + up(0.3 * c.dl), c.dl / 5, 5)
				land(c, c.m, c.dw, 0.45)
			end,
		},
		{ 0.04, sound("deflate", 1.2) },
		{ 0.85, sound("pop", 1.1) },
	},
	pose = function(c, t)
		local seat = c.m + V(-c.side * 0.04, 0.05, -0.3) * c.dw
		local out = c.m + V(c.side * 0.1, 0, 0.36) * c.dw
		return {
			at = if t < 0.6
				then leap(t, RUN, 0, c.hw, seat, c.dw * 0.5)
				else leap(t, 0.68, 0.98, seat, c.hw, c.dw * 0.35),
			turn = at(t, { RUN, c.tw, "both", -0.02, c.tw * 0.25, "hold", 0.68, c.tw * 0.25, 0.95, c.tw }),
			roll = if t > 0.12 and t < 0.6 then 7 * sin(t * 30) else 0,
			mid = 0,
			press = at(t, {
				RUN,
				1,
				-0.1,
				1.2,
				"in",
				0,
				1,
				"out",
				0.06,
				0.7,
				0.16,
				1,
				0.6,
				1,
				0.68,
				0.85,
				0.8,
				1.15,
				0.98,
				0.8,
				1.1,
				1,
			}),
		}, {
			at = c.hl:Lerp(out, at(t, { RUN, 0, 0, 1, "hold", 0.82, 1, 1.08, 0 }))
				+ up(c.dl * 0.6 * arc((t - 0.82) / 0.26)),
			turn = at(t, { -0.05, c.tl, 0.02, c.tl * 0.2, "hold", 0.8, c.tl * 0.2, 1.1, c.tl }),
			roll = if t > 0.1 and t < 0.8 then 4 * sin(t * 24) else 0,
			mid = 0,
			-- Whatever is squeezed out in front is large and round.
			tall = if t < 0.98 then at(t, { -0.02, 1, "out", 0.08, 1.4, "hold", 0.8, 1.4, 0.96, 1 }) else nil,
			press = at(t, {
				-0.03,
				1,
				"in",
				0.02,
				0.5,
				"out",
				0.12,
				0.72,
				0.2,
				0.62,
				"hold",
				0.8,
				0.62,
				"out",
				0.9,
				1.4,
				1,
				0.8,
				1.12,
				1,
			}) + (if t > 0.2 and t < 0.8 then 0.04 * sin(t * 30) else 0),
		}
	end,
}

-- ─── Horse catches kitten: by the scruff, and shows us what it has got ──────────────
Clashes["10"] = {
	name = "scruff",
	long = 1.15,
	meet = 0.4,
	cues = {
		{ -0.2, sound("whoosh", 1.2) },
		{
			0,
			function(c)
				c.stage.Fx:Burst("smack", c.m + up(c.dl), { size = 0.7 })
				c.stage.Camera:Kick({ fov = -3 })
				c.stage.Buzz("medium")
			end,
		},
		{ 0.9, sound("bounce", 1.6) },
		{ 0.72, act("w", "proud", 0.7) },
	},
	pose = function(c, t)
		local mouth = c.w:Mark("mouth")
		local big = 1.6 -- a kitten that hangs there with its eyes wide open
		-- It stops where its mouth is at the kitten's neck, then prances towards the lens and swings it to the left and right.
		local grab = c.m + V(-c.side * 0.5, 0, -0.2) * c.dw
		local w, turn, run
		if t < 0 then
			local u = clamp((t - RUN) / 0.2, 0, 1)
			w, turn, run = c.hw:Lerp(grab, u) + up(0.2 * c.dw * arc(u)), c.tw + 20 * u * c.side, 5 * c.dw
		elseif t < 0.72 then
			local u = clamp((t - 0.04) / 0.68, 0, 1)
			w = grab:Lerp(c.hw, at(t, { 0.3, 0, "both", 0.72, 1 }))
				+ V(0, 0.1 * math.abs(sin(t * 16)), 0.3 * arc(u)) * c.dw
			turn = (c.tw + 20 * c.side) * at(t, { 0, 1, "out", 0.14, 0.45, "hold", 0.56, 0.45, 0.72, 1 })
				+ 26 * sin(u * 4 * pi) * at(t, { 0.1, 0, 0.2, 1, 0.5, 1, 0.6, 0 })
				- 20 * c.side * at(t, { 0.5, 0, 0.72, 1 })
			run = if u > 0.01 and u < 0.98 then 4 * c.dw else nil
		else
			w, turn = c.hw, c.tw
		end
		local facing = CFrame.new(w) * CFrame.Angles(0, math.rad(turn) + pi, 0)
		local held = (facing * mouth) - up(c.dl * 0.86 * big)
		local l, roll, lturn = c.hl:Lerp(c.m, clamp((t - RUN) / 0.2, 0, 1)), 0, c.tl
		if t >= 0 and t < 0.7 then
			l, roll, lturn = held + V(0, 0, 0.12) * c.dw, 24 * sin(t * 18), 14 * sin(t * 9)
		elseif t >= 0.7 then
			l = leap(t, 0.7, 0.92, held + V(0, 0, 0.12) * c.dw, c.hl, c.dl)
			roll = at(t, { 0.7, 0, "line", 0.92, 360 })
		end
		return { at = w, turn = turn, run = run, pitch = if t > 0 and t < 0.7 then 10 else 0, mid = 0 }, {
			at = l,
			turn = lturn,
			roll = roll,
			mid = if t < 0.7 then 0.9 else 0.45,
			tall = if t < 0.92 then at(t, { -0.02, 1, "out", 0.12, big, "hold", 0.7, big, 0.9, 1 }) else nil,
			press = at(t, { 0, 1, 0.05, 1.3, 0.7, 1.22, 0.9, 1.1, "out", 0.95, 0.55, 1.04, 1.15, 1.13, 1 }),
		}
	end,
}

-- ─── Kitten under the house: tickled, it falls over laughing ────────────────────────
Clashes["02"] = {
	name = "tickle",
	long = 1.25,
	meet = 0.12, -- the little one runs all the way: were the house to come nearer, its laughing face would be out of the picture
	trail = true,
	cues = {
		{ -0.2, sound("whoosh", 1.6, 0.6) },
		{
			0,
			function(c)
				c.stage.Fx:Burst("feathers", c.m + V(0, 0.15, 0.3) * c.dl, { size = c.dl / 8 })
				c.stage.Camera:Kick({ fov = -4 })
			end,
		},
		{ 0.04, act("l", "pet", 1.2) },
		{ 0.06, sound("giggle", 0.8) },
		{
			0.6,
			function(c)
				land(c, c.m + V(c.side * 0.5, 0, -0.1) * c.dl, c.dl, 0.45)
			end,
		},
		{ 0.6, sound("thud", 0.8) },
		{ 0.62, act("w", "cheer", 0.8) },
	},
	pose = function(c, t)
		local under = c.m + V(0, 0, 0.36) * c.dl
		local w
		if t < 0 then
			w = c.hw:Lerp(under, clamp((t - RUN) / 0.2, 0, 1))
		elseif t < 0.36 then
			w = under + V(0.13 * sin(t * 26), 0.04 * math.abs(sin(t * 40)), 0.05 * cos(t * 26)) * c.dl
		else
			w = leap(t, 0.36, 0.66, under, c.hw, 0.2 * c.dl)
		end
		local laugh = if t > 0 and t < 0.4 then 9 * sin(t * 46) else 0
		local over = at(t, { 0.36, 0, "in", 0.6, 88, 0.68, 78, 0.76, 86, "hold", 0.96, 86, "back", 1.2, 0 })
		if t > 0.62 and t < 0.96 then
			over += 5 * sin(t * 38)
		end
		-- It rolls over its edge: the pivot is on the ground at its side.
		local lean = math.rad(over)
		local half = c.dl * 0.3
		return {
			at = w,
			turn = if t > 0 and t < 0.36 then c.tw + t * 1400 else c.tw,
			run = if t < 0.36 then 12 * c.dw else nil,
			tall = if t < 0.66 then at(t, { RUN, 1, 0, 2.6, 0.4, 2.6, 0.64, 1 }) else nil, -- a crumb, so far away
			press = if t < 0 then 0.85 else at(t, { 0.62, 1, 0.66, 0.65, 0.74, 1.15, 0.82, 1 }),
		}, {
			at = c.hl:Lerp(c.m, at(t, { RUN, 0, 0, 1, "hold", 0.95, 1, 1.22, 0 }))
				+ V(c.side * half * sin(lean) * 1.2, half * sin(lean) + 0.05 * c.dl * math.abs(laugh) / 9, 0),
			turn = c.tl * (1 - sin(lean) * 0.75),
			roll = laugh - c.side * over,
			mid = 0,
			press = at(t, {
				0,
				1,
				"out",
				0.06,
				1.18,
				0.14,
				0.92,
				0.3,
				1.08,
				0.55,
				1,
				0.62,
				0.8,
				0.72,
				1.08,
				0.8,
				1,
				1.18,
				1,
				1.21,
				0.9,
				1.25,
				1,
			}),
		}
	end,
}

-- ─── Kitten into the hill's ear: it twitches, sneezes, sits down ────────────────────
Clashes["03"] = {
	name = "ear",
	long = 1.35,
	meet = 0.04,
	trail = true,
	cues = {
		{ -0.2, sound("jump", 1.5) },
		{
			0,
			function(c)
				c.stage.Fx:Burst("sparkle", c.l:Head(), { size = c.dl / 9 })
			end,
		},
		{ 0.03, act("l", "shake", 0.5) },
		{ 0.08, sound("giggle", 1.5) },
		{ 0.42, act("l", "sneeze", 0.5) },
		{
			0.58,
			function(c)
				local out = c.l:Mouth()
				c.stage.Fx:Burst("poof", out, { size = c.dl / 9 })
				c.stage.Fx:Burst("smack", out, { size = c.dl / 14 })
				c.stage.Camera:Kick({ fov = 9, push = -0.5 })
				c.stage.Camera:Shake(0.4)
				c.stage.Buzz("heavy")
			end,
		},
		{ 0.56, sound("sneeze", 0.6) },
		{ 0.84, act("l", "sit", 0.7) },
		{
			0.98,
			function(c)
				land(c, c.hl, c.dl, 0.5)
			end,
		},
		{ 0.98, sound("thud", 0.5) },
		{ 1, act("w", "cheer", 0.8) },
	},
	pose = function(c, t)
		-- It bows to the little one, so its head comes into the picture.
		local bow = at(t, { RUN, 0, "out", 0, 1, "hold", 0.5, 1, 0.85, 0 })
		local ear = c.l:Head() + V(-c.side * 0.08, -0.05, 0.05) * c.dl
		local out = c.l:Mouth()
		local big = math.max(1, 0.1 * c.dl / c.dw) -- so far away it would be a crumb: it grows on the way there
		local w, tall
		if t < 0 then
			w = leap(t, RUN, 0, c.hw, ear, 0.1 * c.dl)
			tall = 1 + (big - 1) * (t - RUN) / 0.2
		elseif t < 0.56 then
			w, tall = ear, 0.55 * big -- head first: what looks out of the ear is a small behind, and it kicks
		else
			c.out = c.out or out
			w = leap(t, 0.56, 0.9, c.out, c.hw, 0.1 * c.dl)
			tall = at(t, { 0.56, big, "line", 0.88, 1 })
		end
		return {
			at = w,
			turn = c.tw + (if t > 0.56 then at(t, { 0.56, 0, "line", 0.9, 1080 }) else 0),
			tall = if t < 0.9 then tall else nil,
			pitch = at(t, { RUN, 40, 0, 70, "hold", 0.56, 0, "line", 0.9, -720 }),
			roll = if t > 0 and t < 0.56 then 22 * sin(t * 50) else 0,
			press = at(t, { RUN, 1.3, 0, 1.3, "hold", 0.9, 1.1, "out", 0.94, 0.55, 1.03, 1.2, 1.12, 1 }),
		}, {
			at = c.hl:Lerp(c.m, bow) + up(0.05 * c.dl * arc((t - 0.84) / 0.14)),
			turn = c.tl,
			roll = if t > 0 and t < 0.42 then 5 * sin(t * 42) else 0,
			mid = 0,
			pitch = at(t, { RUN, 0, "out", 0, -12, 0.36, -12, "out", 0.54, 9, "in", 0.6, -16, 0.8, 0 }),
			press = at(t, {
				RUN,
				1,
				"out",
				0,
				0.74,
				0.36,
				0.74,
				"out",
				0.54,
				1.02,
				"in",
				0.6,
				0.76,
				0.75,
				0.9,
				0.9,
				0.95,
				"in",
				0.98,
				0.66,
				1.12,
				0.96,
				1.3,
				1,
			}),
		}
	end,
}

-- ─── The same size: they meet in the middle, and the one nearer the beat stays ──────

local function middle(c): (Vector3, Vector3, Vector3)
	local m = (c.hw + c.hl) / 2
	local reach = c.dw * 0.42
	return m, m + V(-c.side * reach, 0, 0), m + V(c.side * reach, 0, 0)
end

-- Kittens: a ball of dust with ears.
Clashes["00"] = {
	name = "tussle",
	long = 1,
	cues = {
		{ 0.02, sound("poof", 1.3) },
		{ 0.2, sound("squeak", 1.3) },
		{ 0.45, sound("bounce", 1.5) },
	},
	pose = function(c, t)
		local m = (c.hw + c.hl) / 2
		if t > 0 and t < 0.42 and (c.puffs or -1) < t then
			c.puffs = t + 0.07
			c.stage.Fx:Burst("poof", m + V(sin(t * 60) * 0.35, 0.5, 0.4) * c.dw, { size = 0.4 })
			c.stage.Fx:Burst("dizzy", m + up(c.dw), { size = 0.35 })
		end
		if t < 0 then
			local u = (t - RUN) / 0.2
			return { at = c.hw:Lerp(m, u * 0.85) + up(0.5 * c.dw * arc(u)), turn = c.tw, pitch = 10 }, {
				at = c.hl:Lerp(m, u * 0.85) + up(0.5 * c.dw * arc(u)),
				turn = c.tl,
				pitch = 10,
			}
		elseif t < 0.42 then
			local a = t * 26
			local r = 0.45 * c.dw
			local h = 0.3 * c.dw
			return {
				at = m + V(cos(a) * r, h + sin(a) * h, sin(a) * h * 0.5),
				turn = c.tw,
				roll = -math.deg(a),
				press = 0.9,
			}, {
				at = m + V(-cos(a) * r, h - sin(a) * h, -sin(a) * h * 0.5),
				turn = c.tl,
				roll = -math.deg(a),
				press = 0.9,
			}
		end
		return {
			at = leap(t, 0.42, 0.62, m, c.hw, 0.5 * c.dw),
			turn = c.tw,
			press = at(t, { 0.6, 1, 0.66, 0.7, 0.76, 1.1, 0.85, 1 }),
		}, {
			at = leap(t, 0.42, 0.8, m, c.hl, 1.2 * c.dw),
			turn = c.tl,
			roll = at(t, { 0.42, 0, "line", 0.8, -720 * c.side }),
			press = at(t, { 0.78, 1, "out", 0.83, 0.5, 0.91, 1.15, 1, 1 }),
		}
	end,
}

-- Horses: up on the hind legs, hooves clap, the slower one spins away.
Clashes["11"] = {
	name = "hooves",
	long = 1,
	cues = {
		{
			0,
			function(c)
				local m = middle(c)
				hit(c, m + up(c.dw * 0.8), c.dw / 6, 4)
				c.stage.Buzz("medium")
			end,
		},
		{ 0.18, sound("whoosh", 1.2) },
		{ 0.6, act("w", "proud", 0.6) },
	},
	pose = function(c, t)
		local _, a, b = middle(c)
		local go = at(t, { RUN, 0, "out", -0.03, 1, "hold", 0.16, 1 })
		local rear = at(t, { RUN, 0, "out", -0.05, 34, "in", 0.02, 22, "hold", 0.16, 22, "in", 0.28, 0 })
		return {
			at = if t < 0.16 then c.hw:Lerp(a, go) else leap(t, 0.2, 0.5, a, c.hw, 0.3 * c.dw),
			turn = c.tw + 25 * c.side * go,
			pitch = rear,
			mid = 0,
			run = if t < 0 then 5 * c.dw else nil,
		}, {
			at = if t < 0.16 then c.hl:Lerp(b, go) else leap(t, 0.16, 0.7, b, c.hl, 0.12 * c.dw),
			turn = c.tl - 25 * c.side * go + at(t, { 0.16, 0, "out", 0.75, 720 * c.side }),
			pitch = rear,
			mid = 0,
			press = at(t, { 0.6, 1, 0.72, 0.65, 0.84, 1.12, 0.95, 1 }),
		}
	end,
}

-- Houses: belly against belly in the air. One lands, the other bounces.
Clashes["22"] = {
	name = "bellies",
	long = 1.15,
	cues = {
		{ -0.2, sound("jump", 0.8) },
		{
			0,
			function(c)
				local m = middle(c)
				hit(c, m + up(c.dw * 0.8), c.dw / 8, 6)
				c.stage.Buzz("heavy")
			end,
		},
		{ 0.38, sound("thud", 0.9) },
		{ 0.42, sound("bounce", 0.8) },
		{ 0.75, sound("bounce", 0.9) },
	},
	pose = function(c, t)
		local _, a, b = middle(c)
		local high = c.dw * 0.38
		if t < 0.05 then
			local u = at(t, { RUN, 0, "out", 0, 1 })
			local squash = at(t, { RUN, 0.75, -0.1, 1.2, 0, 1.25 })
			return { at = c.hw:Lerp(a, u) + up(high * u), turn = c.tw, pitch = 12 * u, press = squash }, {
				at = c.hl:Lerp(b, u) + up(high * u),
				turn = c.tl,
				pitch = 12 * u,
				press = squash,
			}
		end
		local function ball(home: Vector3, from: Vector3, bounces: boolean)
			if t < 0.4 then
				local u = (t - 0.05) / 0.35
				return from:Lerp(home, u) + up(high * (1 - u) + c.dw * 0.25 * arc(u))
			end
			if not bounces then
				return home
			end
			return home + up(c.dw * 0.42 * arc((t - 0.42) / 0.33) + c.dw * 0.14 * arc((t - 0.77) / 0.2))
		end
		return {
			at = ball(c.hw, a, false),
			turn = c.tw,
			press = at(t, { 0.05, 1.25, 0.2, 1, 0.38, 1.05, "out", 0.44, 0.72, 0.56, 1.08, 0.68, 1 }),
		}, {
			at = ball(c.hl, b, true),
			turn = c.tl,
			roll = at(t, { 0.05, 0, "line", 0.4, -360 * c.side }),
			press = at(t, {
				0.05,
				1.25,
				0.2,
				1,
				0.39,
				1,
				0.42,
				0.55,
				0.5,
				1.15,
				0.72,
				1,
				0.76,
				0.7,
				0.84,
				1.08,
				0.96,
				0.85,
				1.05,
				1,
			}),
		}
	end,
}

-- Hills: forehead against forehead, the ground trembles, one slides back and sits down.
Clashes["33"] = {
	name = "foreheads",
	long = 1.25,
	cues = {
		{
			0,
			function(c)
				local m = middle(c)
				hit(c, m + up(c.dw * 0.6), c.dw / 10, 7)
				c.stage.Fx:Wave(m, { size = c.dw / 8 })
				c.stage.Buzz("heavy")
			end,
		},
		{ 0.05, act("w", "shove", 0.6) },
		{ 0.1, sound("effort", 0.6) },
		{ 0.5, act("l", "sit", 0.8) },
		{
			0.78,
			function(c)
				land(c, c.hl, c.dl, 0.45)
			end,
		},
		{ 0.78, sound("thud", 0.6) },
	},
	pose = function(c, t)
		local m = (c.hw + c.hl) / 2
		local a, b = m:Lerp(c.hw, 0.62), m:Lerp(c.hl, 0.62)
		local go = at(t, { RUN, 0, "in", 0, 1 })
		local shake = if t > 0 and t < 0.32 then 0.011 * c.dw * sin(t * 90) else 0
		local push = at(t, { 0.28, 0, "in", 0.5, 1 })
		return {
			at = (if t < 0.3
				then c.hw:Lerp(a, go)
				else a:Lerp(b, push * 0.35):Lerp(c.hw, at(t, { 0.55, 0, 0.95, 1 }))) + V(shake, 0, 0),
			turn = c.tw + 22 * c.side * go * at(t, { 0.5, 1, 0.9, 0 }),
			pitch = at(t, { RUN, 0, 0, -9, 0.3, -9, 0.5, -13, 0.8, 0 }),
			mid = 0,
			run = if t < 0 or (t > 0.28 and t < 0.5) then c.dw else nil,
			press = at(t, { -0.03, 1, 0.04, 0.85, 0.3, 0.92, 0.5, 1.05, 0.7, 1 }),
		}, {
			at = (if t < 0.3 then c.hl:Lerp(b, go) else b:Lerp(c.hl, at(t, { 0.28, 0, "out", 0.78, 1 })))
				+ V(shake, 0, 0.16 * c.dl * at(t, { RUN, 0, 0, 1, 0.4, 1, 0.9, 0 })),
			turn = c.tl - 22 * c.side * go * at(t, { 0.5, 1, 0.9, 0 }),
			pitch = at(t, { RUN, 0, 0, -9, 0.3, -7, "out", 0.5, 8, 0.8, 0 }),
			mid = 0,
			press = at(
				t,
				{ -0.03, 1, 0.04, 0.85, 0.3, 0.9, 0.6, 1.05, "in", 0.78, 0.74, 0.95, 1.05, 1.15, 1 }
			),
		}
	end,
}

-- ─── What only a power can do ───────────────────────────────────────────────────────

-- Slam: down comes the big one, and up goes the kitten, higher than it has ever been.
local function slam(c, t)
	local fly = c.hl + up(1.15 * c.dw)
	return {
		at = c.hw + up(0.3 * c.dw * arc((t - RUN) / 0.2)),
		turn = c.tw,
		press = at(t, { RUN, 0.8, -0.1, 1.2, "in", 0, 0.7, "out", 0.12, 1.08, 0.25, 1 }),
	}, {
		at = if t < 0.45
			then c.hl:Lerp(fly, at(t, { 0, 0, "out", 0.45, 1 }))
			else c.hl:Lerp(fly, at(t, { 0.45, 1, "in", 0.85, 0 })),
		turn = c.tl + at(t, { 0, 0, "line", 0.85, 900 }),
		tall = at(t, {
			0,
			1,
			"out",
			0.3,
			math.max(1, 0.16 * c.dw / c.dl),
			0.6,
			math.max(1, 0.16 * c.dw / c.dl),
			0.85,
			1,
		}),
		roll = 14 * sin(t * 30) * at(t, { 0, 0, 0.1, 1, 0.8, 1, 0.85, 0 }),
		press = at(t, { 0, 1.3, 0.8, 1.2, "out", 0.88, 0.5, 0.98, 1.2, 1.08, 1 }),
	}
end
for _, size in { "2", "3" } do
	Clashes[size .. "0"] = {
		name = "catapult",
		long = 1.1,
		flies = true, -- out of the picture, and the lens does not look after it: that is the joke
		cues = {
			{ 0.04, sound("whoosh", 1.5) },
			{ 0.08, sound("squeak", 1.2) },
			{ 0.86, sound("bounce", 1.6) },
			{ 0.4, act("w", "proud", 0.7) },
		},
		pose = slam,
	}
end

-- Copy: somebody small wins, for there are two of it. The big one is bumped from both sides and turns like a top.
local function both(c, t)
	local there = c.m + V(-c.side * 0.35 * c.dl, 0, 0.1 * c.dl)
	local edge = 0.8 * Places.WEDGE * Places.PHONE * -there.Z -- beside a hill that would be out of the picture
	there = V(clamp(there.X, -edge, edge), there.Y, there.Z)
	local high = min(0.35 * c.dl, 1.4 * c.dw)

	return {
		at = if t < 0
			then c.hw:Lerp(there, clamp((t - RUN) / 0.2, 0, 1)) + up(0.85 * high * arc((t - RUN) / 0.2))
			else leap(t, 0.02, 0.45, there, c.hw, high),
		turn = c.tw,
		pitch = at(t, { 0.02, 0, "line", 0.42, 360 }),
		press = at(
			t,
			{ RUN, 0.8, -0.1, 1.2, 0, 0.8, 0.08, 1.1, 0.43, 1, "out", 0.5, 0.65, 0.6, 1.1, 0.7, 1 }
		),
	}, {
		at = c.hl + V(c.side * c.dl * (0.12 * arc(t / 0.2) - 0.1 * arc((t - 0.17) / 0.3)), 0, 0) + up(
			0.07 * c.dl * arc(t / 0.18) + 0.07 * c.dl * arc((t - 0.17) / 0.2)
		),
		turn = c.tl + at(t, { 0.17, 0, "out", 0.85, 720 * c.side }),
		roll = 9 * sin(t * 18) * at(t, { 0, 0, 0.1, 1, 0.8, 1, 0.95, 0 }),
		mid = 0,
		press = at(t, { 0, 0.85, 0.1, 1.05, 0.17, 0.85, 0.3, 1.05, 0.85, 1, "in", 0.95, 0.78, 1.08, 1 }),
	}
end
for _, pair in { "01", "12", "13", "23" } do
	Clashes[pair] = {
		name = "both",
		long = 1.1,
		cues = {
			{
				0,
				function(c)
					hit(c, c.hl + V(-c.side * 0.4, 0.4, 0.2) * c.dl, c.dl / 7, 4)
				end,
			},
			{ 0.17, sound("bounce", 1.2) },
			{ 0.2, sound("whoosh", 1) },
			{ 0.95, sound("thud", 1.1) },
			{ 0.55, act("w", "cheer", 0.6) },
		},
		pose = both,
	}
end

-- A tie that nobody has pushed: both bounce off each other, look at each other, and nothing has happened.
Clashes.EVEN = {
	name = "even",
	long = 0.8,
	cues = {
		{ 0.01, sound("bounce", 0.9) },
		{ 0.12, sound("squeak", 1.1, 0.7) },
		{ 0.5, act("w", "shake", 0.7) },
		{ 0.5, act("l", "shake", 0.7) },
	},
	pose = function(c, t)
		local _, a, b = middle(c)
		local press = at(t, { -0.03, 0.8, "out", 0.1, 1.15, 0.4, 1, "out", 0.46, 0.7, 0.58, 1.1, 0.7, 1 })
		return {
			at = leap(t, 0, 0.44, a, c.hw, 0.35 * c.dw),
			turn = c.tw,
			pitch = at(t, { 0, 0, "out", 0.15, 24, 0.44, 0 }),
			press = press,
		}, {
			at = leap(t, 0, 0.44, b, c.hl, 0.35 * c.dl),
			turn = c.tl,
			pitch = at(t, { 0, 0, "out", 0.15, 24, 0.44, 0 }),
			press = press,
		}
	end,
}

-- The friends who fight beside me have the same second, but the picture is mine: they jump at it and come back, one
-- with a somersault and a landing, the other rolling. c = { home, foe (where it stands), tall, turn }
Clashes.BESIDE = 0.95
function Clashes.beside(c: any, t: number, won: boolean): any
	local way = c.foe - c.home
	local there = c.home + V(way.X, 0, way.Z).Unit * math.min(way.Magnitude * 0.4, c.tall * 1.1)
	if t < 0 then
		local u = clamp((t - RUN) / -RUN, 0, 1)
		return {
			at = c.home:Lerp(there, u) + up(0.5 * c.tall * arc(u)),
			turn = c.turn,
			pitch = -14 * u,
			press = at(t, { RUN, 0.8, -0.1, 1.15, 0, 1 }),
		}
	elseif won then
		return {
			at = leap(t, 0.04, 0.5, there, c.home, 0.7 * c.tall),
			turn = c.turn,
			pitch = at(t, { 0.04, 0, "line", 0.48, 360 }),
			press = at(t, { 0, 0.85, 0.06, 1.1, 0.48, 1, "out", 0.54, 0.7, 0.64, 1.1, 0.76, 1 }),
		}
	end
	return {
		at = leap(t, 0.02, 0.62, there, c.home + V(-0.12 * c.tall, 0, 0), 0.35 * c.tall),
		turn = c.turn,
		roll = at(t, { 0.02, 0, "out", 0.7, 720 }),
		press = at(t, { 0, 0.6, 0.08, 1.05, 0.62, 1, "out", 0.7, 0.6, 0.8, 1.12, 0.92, 1 }),
	}
end

require(script.Parent.Seconds)(Clashes, {
	up = up,
	leap = leap,
	hit = hit,
	sound = sound,
	act = act,
	land = land,
})

-- `times` = how often she has seen these two meet: the first one first, then in turns.
function Clashes.of(winner: number, loser: number, times: number?): any
	local row = Clashes[winner .. "" .. loser]
	return if row and row.other and (times or 0) % 2 == 1 then row.other else row
end

return Clashes
