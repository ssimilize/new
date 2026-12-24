--[[
	Seconds: the other way each meeting can end, so nobody has seen it all after five beats. Same rules, same lengths, same poses as in
	Clashes, which owns the table and hands over its small tools:  Seconds(Clashes, { up, leap, hit, sound, act, land })
	A tie begins in every version like its first one: the two stand nose to nose until it is known who was nearer the beat.
]]
local Track = require(script.Parent.Track)
local at, arc = Track.at, Track.arc
local V = Vector3.new
local sin, cos, pi, clamp, abs, max = math.sin, math.cos, math.pi, math.clamp, math.abs, math.max
local RUN = -0.2

return function(Clashes: any, kit: any)
	local up, leap, hit, sound, act, land = kit.up, kit.leap, kit.hit, kit.sound, kit.act, kit.land

	local function second(pair: string, row: any)
		Clashes[pair].other = row
	end

	-- Hill and house: a seal with its ball. Once up, once more off the nose, and back where it came from.
	second("32", {
		name = "ball",
		long = 1.15,
		meet = 0.35,
		cues = {
			{ -0.2, sound("whoosh", 0.7) },
			{
				0,
				function(c)
					hit(c, c.l.at + up(0.3 * c.dl), c.dl / 6, 6)
				end,
			},
			{ 0.05, sound("squeak", 0.8) },
			{ 0.34, sound("bounce", 0.9) },
			{ 0.66, sound("whoosh", 1) },
			{
				0.92,
				function(c)
					land(c, c.hl, c.dl, 0.3)
				end,
			},
			{ 0.92, sound("bounce", 0.7) },
			{ 0.72, act("w", "proud", 0.7) },
		},
		pose = function(c, t)
			local stand = c.hw:Lerp(c.hl, 0.2)
			local go = at(t, { RUN, 0, "out", -0.02, 1, "hold", 0.62, 1, 0.95, 0 })
			local nose = stand + V(c.side * 0.42, 0.35, 0.3) * c.dw
			local l
			if t < 0 then
				l = c.hl
			elseif t < 0.34 then
				l = leap(t, 0, 0.34, c.hl, nose, 0.03 * c.dw)
			elseif t < 0.62 then
				l = leap(t, 0.34, 0.62, nose, nose, 0.08 * c.dw)
			else
				l = leap(t, 0.62, 0.92, nose, c.hl, 0.02 * c.dw)
			end
			return {
				at = c.hw:Lerp(stand, go),
				turn = c.tw,
				mid = 0,
				pitch = at(t, {
					RUN,
					0,
					"out",
					-0.06,
					-12,
					"out",
					0.06,
					12,
					0.24,
					3,
					"out",
					0.36,
					11,
					0.52,
					4,
					"out",
					0.64,
					-8,
					0.85,
					0,
				}),
				press = at(
					t,
					{ RUN, 1, -0.04, 0.72, "out", 0.08, 0.84, 0.26, 0.74, 0.36, 0.84, 0.6, 0.8, 0.85, 1 }
				),
			}, {
				at = l,
				turn = c.tl,
				roll = at(t, { 0, 0, "line", 0.92, -1080 * c.side }),
				press = at(t, {
					0,
					0.8,
					0.1,
					1.05,
					0.32,
					1,
					0.35,
					0.75,
					0.43,
					1.05,
					0.88,
					1,
					"out",
					0.95,
					0.6,
					1.04,
					1.12,
					1.13,
					1,
				}),
			}
		end,
	})

	-- Hill and horse: it only breathes out. The horse runs against it as fast as it can, and does not get anywhere.
	second("31", {
		name = "puff",
		long = 1.2,
		meet = 0,
		cues = {
			{ -0.2, act("w", "yawn", 0.5) },
			{
				0,
				function(c)
					local mouth = c.w:Mouth()
					c.stage.Fx:Burst("poof", mouth, { size = c.dw / 10 })
					c.stage.Camera:Kick({ fov = 4 })
					c.stage.Camera:Shake(0.3)
					c.stage.Buzz("medium")
				end,
			},
			{ 0, sound("gust", 0.8) },
			{
				0.2,
				function(c)
					c.stage.Fx:Burst("dust", c.l.at, { size = c.dl / 5 })
				end,
			},
			{ 0.42, sound("squeak", 0.9) },
			{ 0.42, sound("whoosh", 1.2) },
			{
				0.84,
				function(c)
					c.stage.Fx:Burst("dust", c.l.at, { size = c.dl / 4 })
				end,
			},
			{ 0.84, sound("bounce", 1.1) },
			{ 0.6, act("w", "proud", 0.7) },
		},
		pose = function(c, t)
			local back = c.hl + V(c.side * 0.2, 0, 0.12) * c.dl
			local far = c.hl + V(c.side * 0.45, 0, -0.8) * c.dl
			local l
			if t < 0.42 then
				l = c.hl:Lerp(back, at(t, { 0.05, 0, "in", 0.42, 1 }))
			elseif t < 0.84 then
				l = leap(t, 0.42, 0.84, back, far, 0.9 * c.dl)
			else
				l = leap(t, 0.88, 1.1, far, c.hl, 0.25 * c.dl)
			end
			return {
				at = c.hw,
				turn = c.tw,
				mid = 0,
				pitch = at(t, { RUN, 0, "out", -0.03, 9, "in", 0.06, -8, 0.4, -7, 0.6, 0 }),
				press = at(
					t,
					{ RUN, 1, "out", -0.03, 1.16, "in", 0.08, 0.92, 0.42, 0.86, 0.6, 1.04, 0.72, 1 }
				),
			}, {
				at = l,
				turn = c.tl + at(t, { 0, 0, 0.08, -20 * c.side, "hold", 0.42, -20 * c.side, 0.84, 360 }),
				run = if t > 0 and t < 0.42 then 9 * c.dl else nil,
				mid = if t < 0.42 then 0 else 0.45,
				pitch = at(t, { 0, 0, "out", 0.08, -16, 0.4, -11, "line", 0.84, 360 }),
				roll = if t > 0 and t < 0.42 then 3 * sin(t * 60) else 0,
				press = at(
					t,
					{ 0, 1, 0.1, 0.9, 0.42, 1.05, 0.6, 1.2, "in", 0.86, 0.55, 0.96, 1.15, 1.1, 0.9, 1.2, 1 }
				),
			}
		end,
	})

	-- House and horse: skittles. It sways, it sways less, it stands still, all is well; and over it goes.
	second("21", {
		name = "skittle",
		long = 1.25,
		meet = 0.2,
		cues = {
			{ -0.2, sound("whoosh", 0.8) },
			{
				0,
				function(c)
					hit(c, c.hl + V(-c.side * 0.3, 0.4, 0.2) * c.dl, c.dl / 6, 5)
				end,
			},
			{ 0.1, sound("squeak", 1) },
			{ 0.3, sound("squeak", 1.15, 0.6) },
			{
				0.82,
				function(c)
					land(c, c.hl + V(c.side * 0.4, 0, 0) * c.dl, c.dl, 0.25)
				end,
			},
			{ 0.82, sound("thud", 1.2) },
			{ 0.84, act("w", "cheer", 0.5) },
		},
		pose = function(c, t)
			local there = c.hl + V(-c.side * 0.34 * c.dw, 0, -0.16 * c.dw)
			local sway = 30 * sin(t * 21) * at(t, { 0, 0, "out", 0.05, 1, "line", 0.5, 0 })
			local over = at(
				t,
				{ 0.64, 0, "in", 0.82, 88, "out", 0.88, 80, 0.94, 86, "hold", 1.02, 86, "back", 1.22, 0 }
			)
			local lean = math.rad(over)
			local half = 0.24 * c.dl
			return {
				at = if t < 0.05
					then c.hw:Lerp(there, at(t, { RUN, 0, "line", 0, 1 }))
					else leap(t, 0.05, 0.42, there, c.hw, 0.14 * c.dw),
				turn = c.tw,
				tall = if t < 0.4
					then at(t, { RUN, 1, -0.12, 0.58, "hold", 0.2, 0.58, "back", 0.38, 1 })
					else nil, -- curled up
				pitch = at(t, { RUN, 0, "line", 0, -360, "hold", 0.01, 0 }),
				press = at(t, {
					RUN,
					0.85,
					-0.15,
					0.95,
					0,
					0.92,
					"out",
					0.05,
					0.76,
					0.14,
					1.1,
					0.48,
					1,
					0.54,
					0.8,
					0.64,
					1.05,
					0.74,
					1,
				}),
			}, {
				at = c.hl + V(c.side * half * sin(lean) * 1.2, half * sin(lean), 0),
				turn = c.tl * (1 - 0.7 * sin(lean)),
				roll = sway - c.side * over,
				mid = 0,
				press = at(
					t,
					{ 0, 1, 0.05, 1.12, 0.2, 1, 0.55, 1, 0.6, 1.06, 0.8, 1, 0.84, 0.82, 0.94, 1.04, 1.02, 1 }
				),
			}
		end,
	})

	-- Horse and kitten: the kitten becomes a hat.
	second("10", {
		name = "hat",
		long = 1.15,
		meet = 0.25,
		cues = {
			{ -0.2, sound("whoosh", 1.3) },
			{
				0,
				function(c)
					c.stage.Fx:Burst("smack", c.l.at + up(0.4 * c.dl), { size = 0.7 })
					c.stage.Camera:Kick({ fov = -3 })
					c.stage.Buzz("medium")
				end,
			},
			{ 0.03, sound("squeak", 1.4) },
			{ 0.42, sound("bounce", 1.6) },
			{
				0.42,
				function(c)
					c.stage.Fx:Burst("sparkle", c.l.at + up(c.dl), { size = 0.6 })
				end,
			},
			{ 0.44, act("l", "sit", 0.36) },
			{ 1.02, sound("bounce", 1.8, 0.7) },
			{ 0.78, act("w", "proud", 0.4) },
		},
		pose = function(c, t)
			local grab = c.m + V(-c.side * 0.4, 0, -0.35) * c.dw
			local w = if t < 0
				then c.hw:Lerp(grab, clamp((t - RUN) / 0.2, 0, 1)) + up(0.12 * c.dw * arc((t - RUN) / 0.2))
				else leap(t, 0.1, 0.4, grab, c.hw, 0.08 * c.dw)
			c.hat = c.hat or c.w:Head() - c.w.at -- before anything has happened
			local low =
				at(t, { 0, 1, 0.3, 1, "out", 0.45, 0.6, 0.55, 0.76, "hold", 0.8, 0.74, 0.95, 1.05, 1.05, 1 })
			local top = w + V(c.hat.X, c.hat.Y * low, c.hat.Z)
			local l, roll, turn = c.hl, 0, c.tl
			if t >= 0 and t < 0.42 then
				l = leap(t, 0, 0.42, c.hl, top, 0.16 * c.dw)
				roll = at(t, { 0, 0, "line", 0.42, -720 * c.side })
			elseif t >= 0.42 and t < 0.8 then
				l, turn = top, 0
			elseif t >= 0.8 then
				l = leap(t, 0.8, 1.02, c.top or top, c.hl, 0.15 * c.dw)
			end
			if t >= 0.42 and t < 0.8 then
				c.top = top
			end
			return {
				at = w,
				turn = if t < 0.1 or t > 0.4 then c.tw else c.tw * 0.6,
				run = if t < 0 then 5 * c.dw else nil,
				mid = 0,
				pitch = at(
					t,
					{ RUN, 0, "out", -0.05, -20, "out", 0.06, 24, 0.3, 0, 0.42, -4, "hold", 0.8, -4, 0.9, 0 }
				),
				press = low,
			}, {
				at = l,
				turn = turn,
				roll = roll,
				tall = if t < 1.02 then at(t, { 0, 1, 0.3, 1.5, "hold", 0.8, 1.5, 1.02, 1 }) else nil,
				press = at(t, {
					0,
					0.8,
					0.08,
					1.2,
					0.4,
					1.1,
					"out",
					0.45,
					0.6,
					0.54,
					1.12,
					0.62,
					1,
					1,
					1.05,
					"out",
					1.05,
					0.7,
					1.15,
					1,
				}),
			}
		end,
	})

	-- Kitten and house: round and round. The house wants to see where it is, and at the end sees four of it.
	second("02", {
		name = "dizzy",
		long = 1.3,
		meet = 0.05,
		trail = true,
		cues = {
			{ -0.2, sound("whoosh", 1.6, 0.6) },
			{
				0,
				function(c)
					c.stage.Fx:Burst("dust", c.m, { size = c.dl / 8 })
					c.stage.Camera:Kick({ fov = -4 })
				end,
			},
			{ 0.02, sound("whoosh", 1.3) },
			{ 0.24, sound("whoosh", 1.5) },
			{ 0.5, sound("giggle", 1.5) },
			{
				0.6,
				function(c)
					c.stage.Fx:Burst("dizzy", c.l:Head(), { size = c.dl / 8 })
				end,
			},
			{ 0.82, act("l", "sit", 0.45) },
			{
				0.92,
				function(c)
					land(c, c.hl, c.dl, 0.4)
				end,
			},
			{ 0.92, sound("thud", 0.8) },
			{ 0.78, act("w", "cheer", 0.6) },
		},
		pose = function(c, t)
			local near = c.hl + V(0, 0, 0.62) * c.dl
			local w
			if t < 0 then
				w = c.hw:Lerp(near, clamp((t - RUN) / 0.2, 0, 1))
			elseif t < 0.5 then
				local a = at(t, { 0, 0, "line", 0.5, 4 * pi }) * c.side
				w = c.hl + V(sin(a) * 0.66, 0.03 * abs(sin(t * 50)), cos(a) * 0.62) * c.dl
			else
				w = leap(t, 0.5, 0.78, near, c.hw, 0.25 * c.dl)
			end
			local stagger = 13 * sin((t - 0.4) * 15) * at(t, { 0.4, 0, 0.55, 1, 0.8, 1, 0.92, 0 })
			return {
				at = w,
				turn = c.tw
					+ (if t > 0 and t < 0.5 then math.deg(t / 0.5 * 4 * pi) * c.side + 90 * c.side else 0),
				run = if t < 0.5 then 14 * c.dw else nil,
				tall = if t < 0.78 then at(t, { RUN, 1, 0, 2.4, 0.5, 2.4, 0.76, 1 }) else nil,
				press = at(t, { 0.5, 1, 0.55, 1.2, 0.76, 1.05, "out", 0.8, 0.65, 0.9, 1.12, 1, 1 }),
			}, {
				at = c.hl + V(0.05 * sin((t - 0.4) * 15) * at(t, { 0.4, 0, 0.55, 1, 0.92, 0 }), 0, 0) * c.dl,
				turn = c.tl + at(t, { 0.03, 0, "in", 0.3, 360 * c.side, "out", 0.85, 1080 * c.side }),
				roll = stagger,
				mid = 0,
				press = at(
					t,
					{ 0, 1, 0.2, 1.08, 0.5, 1.05, 0.84, 1.04, "in", 0.92, 0.74, 1.02, 1.08, 1.12, 1 }
				),
			}
		end,
	})

	-- Kitten and hill: boo. Ninety-six studs jump into the air, and what comes down lifts the little one off its feet.
	second("03", {
		name = "boo",
		long = 1.35,
		meet = 0.05,
		cues = {
			{ -0.2, sound("jump", 1.4, 0.6) },
			{
				0,
				function(c)
					c.stage.Fx:Burst("sparkle", c.w.at + up(1.6 * c.dw), { size = 0.9 })
					c.stage.Camera:Kick({ fov = -5 })
					c.stage.Freeze(0.05)
				end,
			},
			{ 0, sound("squeak", 0.7) },
			{ 0.04, act("l", "shiver", 0.5) },
			{ 0.08, sound("jump", 0.5) },
			{
				0.6,
				function(c)
					land(c, c.hl, c.dl, 0.8)
				end,
			},
			{ 0.6, sound("thud", 0.45) },
			{ 0.62, act("l", "sit", 0.6) },
			{ 0.64, sound("bounce", 1.6) },
			{ 1, act("w", "cheer", 0.6) },
		},
		pose = function(c, t)
			-- It has bent down to see what is there.
			local bow = at(t, { RUN, 0, "out", -0.02, 1, "out", 0.1, 0 })
			local small = c.hw + up(c.dw * (0.5 * arc((t - RUN) / 0.18) + 1.5 * arc((t - 0.63) / 0.34)))
			return {
				at = small,
				turn = c.tw + at(t, { 0.63, 0, "line", 0.97, 360 }),
				tall = if t < 0.35 then at(t, { -0.05, 1, "back", 0.03, 1.55, 0.2, 1.5, 0.34, 1 }) else nil,
				pitch = at(t, { -0.06, 0, "out", 0.02, 14, 0.25, 10, 0.4, 0 }),
				press = at(t, {
					RUN,
					0.8,
					-0.06,
					0.7,
					"out",
					0.02,
					1.4,
					0.2,
					1.15,
					0.35,
					1,
					0.6,
					1,
					0.66,
					1.2,
					0.95,
					1,
					"out",
					1,
					0.65,
					1.1,
					1,
				}),
			}, {
				at = c.hl:Lerp(c.m, bow) + up(0.1 * c.dl * arc((t - 0.08) / 0.52)),
				turn = c.tl,
				mid = 0,
				pitch = at(
					t,
					{ RUN, 0, "out", -0.02, -11, "hold", 0.04, -11, "out", 0.12, 7, 0.55, 3, 0.75, 0 }
				),
				roll = if t > 0.08 and t < 0.6 then 4 * sin(t * 50) else 0,
				press = at(t, {
					-0.02,
					0.96,
					"hold",
					0.04,
					0.8,
					0.12,
					0.7,
					0.3,
					0.84,
					0.5,
					0.86,
					"in",
					0.62,
					0.6,
					0.8,
					0.86,
					0.95,
					0.8,
					1.3,
					1,
				}),
			}
		end,
	})

	-- ─── Ties ────────────────────────────────────────────────────────────────────────

	-- The same beginning, another end:  after(c, t, w0, l0) -> winner, loser   (w0, l0 = where the first version has them at 0)
	local function tie(pair: string, name: string, long: number, cues: any, after: any)
		local first = Clashes[pair]
		local all = {}
		for _, cue in first.cues do
			if cue[1] <= 0 then
				table.insert(all, cue)
			end
		end
		table.move(cues, 1, #cues, #all + 1, all)
		second(pair, {
			name = name,
			long = long,
			cues = all,
			pose = function(c, t)
				if t < 0 then
					return first.pose(c, t)
				end
				local w0, l0 = first.pose(c, -0.001)
				return after(c, t, w0, l0)
			end,
		})
	end

	-- Kittens: one paw on the nose. The other one thinks about it, and falls over like a board.
	tie("00", "boop", 1.05, {
		{ 0.02, sound("squeak", 1.7) },
		{
			0.05,
			function(c)
				c.stage.Fx:Burst("sparkle", (c.w.at + c.l.at) / 2 + up(0.7 * c.dw), { size = 0.5 })
			end,
		},
		{ 0.3, sound("squeak", 0.9, 0.6) },
		{
			0.6,
			function(c)
				c.stage.Fx:Burst("dust", c.l.at, { size = 0.4 })
				c.stage.Fx:Burst("dizzy", c.l.at + up(0.6 * c.dl), { size = 0.35 })
			end,
		},
		{ 0.6, sound("bounce", 1.4) },
		{ 0.5, act("w", "wink", 0.5) },
	}, function(c, t, w0, l0)
		local a = V(w0.at.X, 0, w0.at.Z)
		local b = V(l0.at.X, 0, l0.at.Z) + V(c.side * 0.35, 0, 0) * c.dl
		return {
			at = if t < 0.3
				then a:Lerp(a + V(c.side * 0.12 * c.dw, 0, 0), arc(t / 0.16))
				else leap(t, 0.3, 0.52, a, c.hw, 0.35 * c.dw),
			turn = c.tw,
			pitch = at(t, { 0, w0.pitch or 0, "out", 0.05, -14, 0.18, 0 }),
			mid = 0,
			press = at(t, { 0, 0.85, 0.06, 1.12, 0.2, 1, 0.5, 1.05, "out", 0.56, 0.75, 0.68, 1 }),
		}, {
			at = if t < 0.8
				then (l0.at :: Vector3):Lerp(b, at(t, { 0, 0, "out", 0.12, 1 }))
				else leap(t, 0.8, 1, b, c.hl, 0.4 * c.dl),
			turn = c.tl,
			mid = 0,
			pitch = at(t, {
				0,
				l0.pitch or 0,
				0.1,
				6,
				0.3,
				4,
				"in",
				0.6,
				88,
				"out",
				0.65,
				76,
				0.7,
				86,
				"hold",
				0.78,
				86,
				0.92,
				0,
			}),
			roll = if t < 0.36 then 5 * sin(t * 34) else 0,
			press = at(t, { 0, 0.9, 0.08, 1.15, 0.2, 1, 0.8, 1, 0.9, 1.15, "out", 1, 0.85, 1.05, 1 }),
		}
	end)

	-- Horses: the quicker one turns round, and it is a broad bottom that says no.
	tie("11", "bottom", 1.1, {
		{ 0.04, sound("whoosh", 1.3) },
		{
			0.2,
			function(c)
				hit(c, c.l.at + V(-c.side * 0.3, 0.45, 0.2) * c.dl, c.dl / 7, 4)
			end,
		},
		{ 0.2, sound("bounce", 0.9) },
		{ 0.24, sound("squeak", 1) },
		{
			0.42,
			function(c)
				c.stage.Fx:Burst("dust", c.l.at, { size = c.dl / 5 })
			end,
		},
		{ 0.6, act("w", "proud", 0.5) },
	}, function(c, t, w0, l0)
		local a, b = V(w0.at.X, 0, w0.at.Z), V(l0.at.X, 0, l0.at.Z)
		local shove = a + V(c.side * 0.3 * c.dw, 0, 0)
		local away = b + V(c.side * 0.8, 0, 0.1) * c.dl
		return {
			at = if t < 0.34
				then a:Lerp(shove, at(t, { 0.08, 0, "in", 0.2, 1, 0.34, 0.6 }))
				else leap(t, 0.36, 0.62, a:Lerp(shove, 0.6), c.hw, 0.25 * c.dw),
			turn = at(t, { 0, w0.turn, "out", 0.13, -60 * c.side, "hold", 0.38, -60 * c.side, 0.6, c.tw }),
			pitch = at(t, { 0, w0.pitch or 0, 0.1, 0, "in", 0.2, -10, 0.34, 0 }),
			mid = 0,
			press = at(t, { 0, 1, 0.14, 1.08, 0.2, 0.86, 0.3, 1.05, 0.4, 1 }),
		}, {
			at = if t < 0.6
				then b:Lerp(away, at(t, { 0.2, 0, "out", 0.6, 1 })) + up(0.12 * c.dl * arc((t - 0.2) / 0.16))
				else leap(t, 0.68, 0.96, away, c.hl, 0.3 * c.dl),
			turn = at(t, { 0, l0.turn, 0.2, c.tl, "out", 0.62, c.tl + 360 * c.side }),
			pitch = at(t, { 0, l0.pitch or 0, 0.12, 0, 0.2, 0, "out", 0.3, 26, 0.6, 22, 0.72, 0 }),
			mid = 0,
			press = at(
				t,
				{ 0.18, 1, "out", 0.24, 0.72, 0.36, 0.9, 0.62, 0.88, 0.8, 1.1, "out", 0.98, 0.78, 1.08, 1 }
			),
		}
	end)

	-- Houses: they push and push, and then one of them simply is not there any more.
	tie("22", "sidestep", 1.25, {
		{ 0.06, sound("effort", 0.8) },
		{ 0.34, sound("whoosh", 1.1) },
		{
			0.62,
			function(c)
				land(c, c.l.at + V(-c.side * 0.4, 0, 0.1) * c.dl, c.dl, 0.45)
			end,
		},
		{ 0.62, sound("thud", 0.8) },
		{ 0.64, act("w", "wink", 0.5) },
	}, function(c, t, w0, l0)
		local a, b = V(w0.at.X, 0, w0.at.Z), V(l0.at.X, 0, l0.at.Z)
		local push = 0.04 * sin(t * 40) * at(t, { 0.05, 0, 0.12, 1, 0.32, 1, 0.36, 0 }) * c.dw
		local over =
			at(t, { 0.34, 0, "in", 0.62, 84, "out", 0.68, 74, 0.75, 82, "hold", 0.92, 82, "back", 1.15, 0 })
		local lean = math.rad(over)
		local half = 0.22 * c.dl
		return {
			at = if t < 0.34
				then a + up(w0.at.Y * (1 - at(t, { 0, 0, "in", 0.06, 1 }))) + V(push, 0, 0)
				else leap(t, 0.34, 0.56, a, c.hw, 0.16 * c.dw),
			turn = c.tw + at(t, { 0.05, 0, 0.12, 24 * c.side, "hold", 0.32, 24 * c.side, 0.5, 0 }),
			pitch = at(t, { 0, w0.pitch or 0, 0.1, -10, 0.32, -13, "out", 0.4, 6, 0.56, 0 }),
			mid = 0,
			press = at(t, {
				0,
				w0.press or 1,
				0.07,
				0.8,
				0.14,
				1,
				0.34,
				0.92,
				0.42,
				1.12,
				"out",
				0.58,
				0.8,
				0.7,
				1.05,
				0.8,
				1,
			}),
		}, {
			at = b
				+ up(l0.at.Y * (1 - at(t, { 0, 0, "in", 0.06, 1 })) + half * sin(lean) * 0.5)
				+ V(push - c.side * at(t, { 0.34, 0, 0.62, 0.08, "hold", 0.92, 0.08, 1.15, 0 }) * c.dl, 0, 0)
				+ (c.hl - b) * at(t, { 0.95, 0, 1.2, 1 }),
			turn = c.tl - at(t, { 0.05, 0, 0.12, 24 * c.side, "hold", 0.95, 24 * c.side, 1.15, 0 }),
			pitch = at(t, { 0, l0.pitch or 0, 0.1, -10, 0.34, -13 }) * (if t < 0.34 then 1 else 0)
				- (if t < 0.34 then 0 else max(13 * at(t, { 0.34, 1, 0.45, 1, 0.6, 0 }), over)),
			mid = 0,
			press = at(t, {
				0,
				l0.press or 1,
				0.07,
				0.8,
				0.14,
				1,
				0.55,
				1.05,
				"in",
				0.64,
				0.8,
				0.74,
				1.04,
				0.84,
				1,
				1.1,
				1.08,
				"out",
				1.18,
				0.88,
				1.25,
				1,
			}),
		}
	end)

	-- Hills: the deeper breath. One leans into it, leans, leans, and sits down.
	tie("33", "breath", 1.3, {
		{ 0.04, act("w", "yawn", 0.3) },
		{
			0.22,
			function(c)
				c.stage.Fx:Burst("poof", c.w:Mouth() + V(c.side * 0.1 * c.dw, 0, 0), { size = c.dw / 9 })
				c.stage.Camera:Shake(0.35)
				c.stage.Buzz("medium")
			end,
		},
		{ 0.22, sound("gust", 0.6) },
		{ 0.5, sound("effort", 0.55) },
		{ 0.66, act("l", "sit", 0.6) },
		{
			0.84,
			function(c)
				land(c, c.l.at, c.dl, 0.6)
			end,
		},
		{ 0.84, sound("thud", 0.5) },
		{ 0.9, act("w", "proud", 0.4) },
	}, function(c, t, w0, l0)
		local a, b = V(w0.at.X, 0, w0.at.Z), V(l0.at.X, 0, l0.at.Z)
		return {
			at = a:Lerp(c.hw, at(t, { 0.6, 0, 1, 1 })),
			turn = w0.turn + (c.tw - w0.turn) * at(t, { 0.6, 0, 1, 1 }),
			pitch = at(t, { 0, w0.pitch or 0, "out", 0.18, 9, "in", 0.25, -9, 0.6, -8, 0.8, 0 }),
			mid = 0,
			press = at(
				t,
				{ 0, w0.press or 1, "out", 0.18, 1.16, "in", 0.28, 0.95, 0.6, 0.88, 0.8, 1.03, 0.92, 1 }
			),
		}, {
			at = b:Lerp(c.hl, at(t, { 0.22, 0, "in", 0.84, 1 })),
			turn = l0.turn + (c.tl - l0.turn) * at(t, { 0.5, 0, 0.9, 1 }),
			pitch = at(t, { 0, l0.pitch or 0, 0.2, -4, "out", 0.3, 3, "in", 0.72, 13, "in", 0.84, 0 }),
			roll = if t > 0.24 and t < 0.7 then 2.5 * sin(t * 44) else 0,
			mid = 0,
			press = at(t, {
				0,
				l0.press or 1,
				0.2,
				1,
				0.35,
				0.94,
				0.7,
				1.05,
				"in",
				0.84,
				0.74,
				1,
				1.06,
				1.15,
				0.98,
				1.25,
				1,
			}),
		}
	end)
end
