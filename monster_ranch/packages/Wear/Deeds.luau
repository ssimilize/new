--!native
--# selene: allow(mixed_table)
--[[
	Deeds: what she does with her hands while her legs do something else: she pulls light on a rope while her monster gallops,
	pours it out, calls a size, waves. Rows of Poses for her back and her face, and for every hand a program: where it is, how
	far it is closed. Pure; who lays them over a ride, a run or a stand is core/client/Hero/Deed.

		Deeds.LIST[name] = {
			body = a row or an act          her upper half (as in Poses)
			arms = "both" | "right"         the other one goes on with what it does: it holds on
			long = seconds | fn(how)        nil: until somebody ends it
			turn = 0..1                     how much of the way her chest and head turn to where it happens
			hand = fn(d, side) -> goal?     goal = { at, out, way, share?, lift?, grip? } as Reach.arm takes it; nil: as the row has it
			rope = fn(d) -> { Vector3 }?, strength        a rope of light through these points
			grip = side                     somebody else's rope ends in this hand (hero:Grip)
			ball = fn(d) -> Vector3?, size                light in her hands
			touch = { left | right = { spot of Reach.SPOTS, from, to } }     a hand exactly on herself for so long
			whole = act                     what the whole of her does when nothing else keeps her legs busy
			next = name                     what comes after it
		}
		(Fond has some more of them: she strokes her own monster, and there d.flank is its fur)
		d = { t, long, u = 0..1, how = what was said with it, count, at = the thing, dir = the way there from her chest, knot = where
		      a rope ends at her, right, up, look, palm(side), near(point) -> point, way out (her monster's skin, or nil) }
		      all of it in her own size, before her palms are where they should be
]]

return function(Poses: any): any
	local sin, abs, max, pi = math.sin, math.abs, math.max, math.pi
	local clamp = math.clamp
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS, P = Poses.ROWS, Poses.Acts.P
	local HALF, OPEN = ROWS.run.wings, ROWS.cheer.wings
	local PINCH, TWO, FIST, CUP = v(0.62, 1, 0.7), v(0, 1, 1), 0.92, 0.42
	local LIST: { [string]: any } = {}

	local function smooth(x: number): number
		x = clamp(x, 0, 1)
		return x * x * (3 - 2 * x)
	end
	local function rise(t: number, from: number, to: number): number
		return smooth((t - from) / (to - from))
	end

	-- ─── A rope of light ─────────────────────────────────────────────────────────────

	--[[
		A hand closed around the rope, `far` studs before the knot. The nearer it comes the further it goes out to its side: her
		elbow stands away from her, and one sees from behind how she pulls.
	]]
	local function on(d: any, side: number, far: number, lift: number, grip: any): any
		local dir = d.dir
		local wide = 0.06 + 0.8 * max(0, 1 - far / 1.35)
		return {
			at = d.knot + dir * far + d.right * (wide * side) + d.up * lift,
			out = d.right * (0.8 * side) + d.up * 0.55,
			way = dir * 0.7 - d.up * 0.4 - d.right * (0.35 * side),
			pole = d.right * side + d.up * 0.25 - d.look * 0.4,
			grip = grip,
			lift = 0,
		}
	end

	-- One finger holds a thing: she has its light by the end and feels how heavy it is.
	LIST.reach = {
		body = P({
			S = v(66, 0, 8),
			E = 24,
			w = v(-20, 26, 0),
			n = v(12, -22, 0),
			face = "o",
			quick = 20,
			wings = HALF,
			hand = PINCH,
		}),
		arms = "right",
		turn = 1,
		hand = function(d, side)
			local tug = 0.05 * sin(d.t * 9) + 0.04 * sin(d.t * 23)
			return on(d, side, 1.62 - 0.16 * d.want + tug, 0.12, PINCH)
		end,
		rope = function(d)
			return { d.at, d.palm(1), d.palm(1) - d.dir * 0.3 - d.up * 0.5 }, 0.5 + 0.25 * d.want
		end,
	}
	-- For what is heavy: both hands from the beginning.
	LIST.reachboth = {
		body = P({
			S = v(66, 0, 4),
			E = 30,
			w = 18,
			n = -4,
			face = "effort",
			quick = 18,
			wings = HALF,
			hand = FIST,
		}),
		arms = "both",
		turn = 1,
		hand = function(d, side)
			local tug = 0.05 * sin(d.t * 11) + 0.05 * sin(d.t * 29)
			return on(d, side, (if side > 0 then 0.95 else 1.4) - 0.12 * d.want + tug, 0.04, FIST)
		end,
		rope = function(d)
			return { d.at, d.palm(-1), d.palm(1), d.palm(1) - d.dir * 0.4 - d.up * 0.55 }, 0.7 + 0.3 * d.want
		end,
	}

	-- One light: a flick of two fingers, and she has it.
	LIST.pull1 = {
		body = {
			seconds = 1,
			keys = {
				{
					0,
					P({
						S = 60,
						E = 50,
						w = v(-24, 32, 0),
						n = v(12, -26, 0),
						face = "determined",
						quick = 34,
						wings = HALF,
						hand = PINCH,
					}),
				},
				{
					0.15,
					P({
						S = v(40, 0, 50),
						E = 100,
						w = v(18, -34, 0),
						n = v(-4, 30, 6),
						face = "tease",
						quick = 30,
						wings = OPEN,
						hand = TWO,
					}),
				},
			},
		},
		arms = "right",
		long = 0.42,
		turn = 1,
		next = "catch1",
		hand = function(d, side)
			-- out to it, and back over her shoulder, faster than one can see
			local out = rise(d.t, 0, 0.12)
			local back = rise(d.t, 0.15, 0.33)
			local goal = on(
				d,
				side,
				0.4 + 1.25 * out - 1.6 * back,
				0.1 + 0.75 * back,
				if back < 0.9 then PINCH else TWO
			)
			goal.at += d.right * (0.35 * back)
			return goal
		end,
		rope = function(d)
			if d.t > 0.33 then
				return nil, 0
			end
			return { d.at, d.palm(1), d.palm(1) - d.dir * 0.3 - d.up * 0.4 }, 1
		end,
	}

	-- Three: hand over hand, three times.
	local GRIPS = 3
	LIST.pull3 = {
		body = P({
			S = v(58, 0, 6),
			E = 58,
			w = 4,
			n = 0,
			face = "effort",
			quick = 24,
			wings = HALF,
			hand = FIST,
			move = function(t, add)
				local p = t * GRIPS / 0.84 * pi
				add("waist", 26 * abs(sin(p)) - 8, -30 * sin(p))
				add("neck", -10 * abs(sin(p)), 25 * sin(p))
			end,
		}),
		arms = "both",
		long = 0.84,
		turn = 1,
		next = "catch",
		hand = function(d, side)
			-- Each hand pulls during its own stroke and goes out again, over the rope, during the other one's.
			local c = (d.t / d.long * GRIPS + (if side > 0 then 0 else 1)) % 2
			if c < 1 then
				return on(d, side, 1.6 - 1.5 * smooth(c), 0, FIST)
			end
			local u = smooth(c - 1)
			return on(d, side, 0.1 + 1.5 * u, 0.42 * sin(u * pi), 0.35)
		end,
		rope = function(d)
			local near = if d.far(1) > d.far(-1) then -1 else 1
			return { d.at, d.palm(-near), d.palm(near), d.palm(near) - d.dir * 0.4 - d.up * 0.6 }, 1
		end,
	}

	-- Eight: her whole weight, three times ho-ruck. It comes all at once.
	local HEAVES = 3
	local function heave(t: number, long: number): number
		local c = t / long * HEAVES % 1
		return if c < 0.62 then smooth(c / 0.62) else 1 - smooth((c - 0.62) / 0.38)
	end
	LIST.pull8 = {
		body = P({
			S = v(74, 0, 4),
			E = 30,
			w = 0,
			n = 0,
			face = "squeeze",
			quick = 30,
			wings = OPEN,
			hand = FIST,
			move = function(t, add)
				local h = heave(t, 1.5)
				add("waist", 80 * h - 22, -16 * h)
				add("neck", -16 * h + 8, 12 * h, 6 * sin(t * 31) * h)
			end,
		}),
		arms = "both",
		long = 1.5,
		turn = 1,
		next = "catchall",
		whole = "tug",
		hand = function(d, side)
			local h = heave(d.t, d.long)
			local far = (if side > 0 then 1.0 else 1.42) - 0.4 * h
			local c = d.t / d.long * HEAVES % 1
			local again = if c > 0.62 then sin((c - 0.62) / 0.38 * pi) else 0
			return on(d, side, far, (if side > 0 then 0.14 else 0.2) * again - 0.05, FIST - 0.5 * again)
		end,
		rope = function(d)
			return { d.at, d.palm(-1), d.palm(1), d.palm(1) - d.dir * 0.4 - d.up * 0.7 }, 1.35
		end,
	}
	-- The same without an end, for whoever pulls together with others. The rope is somebody else's: it is tied to `grip`.
	LIST.haul = table.clone(LIST.pull8)
	LIST.haul.long, LIST.haul.next, LIST.haul.rope, LIST.haul.whole = nil, nil, nil, "hauls"
	LIST.haul.body = table.clone(LIST.pull8.body)
	LIST.haul.hand = function(d, side)
		return LIST.pull8.hand({
			t = d.t,
			long = 1.5,
			knot = d.knot,
			dir = d.dir,
			right = d.right,
			up = d.up,
			look = d.look,
		}, side)
	end
	LIST.haul.grip = 1
	-- With her heels in the ground.
	Poses.ACTS.tug = {
		seconds = 1.5,
		keys = {},
	}
	Poses.ACTS.hauls = { seconds = 1.5, keys = Poses.ACTS.tug.keys, loop = true, work = true }
	for i = 0, HEAVES - 1 do
		local t = i * 1.5 / HEAVES
		table.insert(Poses.ACTS.tug.keys, {
			t,
			P({
				H = v(62, 0, 9),
				K = -52,
				A = 14,
				w = 14,
				n = -8,
				S = 70,
				E = 34,
				tilt = 24,
				hand = FIST,
				face = "squeeze",
				quick = 13,
				wings = OPEN,
			}),
			say = "stomp",
			press = 0.2,
		})
		table.insert(Poses.ACTS.tug.keys, {
			t + 0.34,
			P({
				H = v(46, 0, 9),
				K = -62,
				A = 18,
				w = 2,
				n = 0,
				S = 78,
				E = 22,
				tilt = 10,
				hand = FIST,
				face = "effort",
				quick = 20,
				wings = OPEN,
			}),
		})
	end

	-- ─── And she has it ──────────────────────────────────────────────────────────────

	-- A little light over two fingers, beside her cheek.
	LIST.catch1 = {
		body = P({
			rs = v(52, 0, 26),
			re = 104,
			n = v(2, -12, 6),
			w = 2,
			face = "wink",
			quick = 20,
			hand = TWO,
		}),
		arms = "right",
		long = 0.55,
		turn = 0.3,
		ball = function(d)
			return d.palm(1) + d.up * (0.34 + 0.08 * sin(d.t * 8)) + d.look * 0.12,
				0.3 * (1 - rise(d.t, 0.35, 0.55))
		end,
	}
	-- In both hands before her chest, it shines into her face; and up with it, there it begins to circle.
	LIST.catch = {
		body = {
			seconds = 0.9,
			keys = {
				{
					0,
					P({ S = v(44, 0, 6), E = 84, w = -6, n = -16, face = "sparkle", quick = 24, hand = CUP }),
				},
				{
					0.32,
					P({
						S = v(158, 0, 24),
						E = 16,
						w = 14,
						n = 18,
						face = "joy",
						quick = 24,
						hand = 0,
						wings = OPEN,
					}),
					press = -0.25,
				},
			},
		},
		arms = "both",
		long = 0.78,
		turn = 0.25,
		hand = function(d, side)
			if d.t > 0.32 then
				return nil
			end
			local close = rise(d.t, 0, 0.14)
			return {
				at = d.chest
					+ d.look * 0.62
					+ d.up * (0.02 + 0.1 * close)
					+ d.right * side * (0.42 - 0.24 * close),
				out = d.right * (0.55 * side) - d.up * 0.8,
				way = d.look * 0.8 - d.right * (0.5 * side) + d.up * 0.25,
				grip = CUP,
				lift = 0,
			}
		end,
		ball = function(d)
			local up = rise(d.t, 0.32, 0.55)
			return d.chest + d.look * (0.64 + 0.5 * sin(up * pi)) + d.up * (0.3 + 3.2 * up),
				0.5 * (1 - rise(d.t, 0.55, 0.78))
		end,
	}
	-- All eight at once: it throws her back, she hugs what she can.
	LIST.catchall = {
		body = {
			seconds = 1.1,
			keys = {
				{
					0,
					P({
						S = v(70, 0, 34),
						E = 40,
						w = 22,
						n = 12,
						face = "surprised",
						quick = 26,
						hand = 0,
						wings = OPEN,
					}),
					press = 0.5,
				},
				{
					0.26,
					P({ S = v(52, 0, -4), E = 88, w = -8, n = -10, face = "joy", quick = 20, hand = CUP }),
				},
				{
					0.68,
					P({
						S = v(150, 0, 48),
						E = 6,
						w = 20,
						n = 20,
						face = "laugh",
						quick = 24,
						hand = 0,
						wings = OPEN,
					}),
					press = -0.3,
				},
			},
		},
		arms = "both",
		long = 1.05,
		turn = 0.2,
		hand = function(d, side)
			if d.t < 0.24 or d.t > 0.68 then
				return nil
			end
			local close = rise(d.t, 0.24, 0.42)
			return {
				at = d.chest + d.look * 0.78 + d.right * side * (0.95 - 0.42 * close) - d.up * 0.05,
				out = d.right * side * 0.9 + d.look * 0.3,
				way = d.look * 0.75 - d.right * side * 0.45,
				grip = 0.3,
				lift = 0,
			}
		end,
		ball = function(d)
			local up = rise(d.t, 0.68, 0.95)
			return d.chest + d.look * (0.95 + 0.4 * sin(up * pi)) + d.up * (-0.1 + 3.6 * up),
				0.72 * rise(d.t, 0.1, 0.3) * (1 - rise(d.t, 0.9, 1.05))
		end,
	}

	-- ─── Pouring ─────────────────────────────────────────────────────────────────────

	-- One: out of the wrist, like a ball for somebody small.
	LIST.pour1 = {
		body = {
			seconds = 0.75,
			keys = {
				{
					0,
					P({
						rs = v(-46, 0, 44),
						re = 14,
						w = v(2, -26, 0),
						n = v(0, 8, 0),
						face = "determined",
						quick = 30,
						hand = CUP,
					}),
				},
				{
					0.1,
					P({
						rs = v(138, 0, 26),
						re = 4,
						w = v(-8, 24, 0),
						n = v(6, -8, 0),
						face = "happy",
						quick = 24,
						hand = 0,
					}),
				},
			},
		},
		arms = "right",
		long = 0.7,
		turn = 1,
		ball = function(d)
			return d.palm(1) + d.up * 0.18, 0.34 * (1 - rise(d.t, 0.08, 0.16))
		end,
	}
	-- Three: from her heart, and her arms stay open behind it, wide: whoever plays sees her from behind.
	LIST.pour3 = {
		body = {
			seconds = 1,
			keys = {
				{
					0,
					P({ S = v(30, 0, 10), E = 112, w = 8, n = -8, face = "effort", quick = 30, hand = CUP }),
				},
				{
					0.11,
					P({
						S = v(82, 0, 16),
						E = 10,
						w = -14,
						n = 12,
						face = "happy",
						quick = 26,
						hand = 0,
						wings = OPEN,
					}),
					press = 0.2,
				},
				{
					0.36,
					P({
						S = v(62, 0, 104),
						E = 6,
						w = 4,
						n = 8,
						face = "smile",
						quick = 12,
						hand = 0,
						wings = OPEN,
					}),
				},
			},
		},
		arms = "both",
		long = 0.95,
		turn = 1,
		ball = function(d)
			return d.chest + d.look * (0.6 + 0.5 * rise(d.t, 0.08, 0.16)) + d.up * 0.1,
				0.6 * (1 - rise(d.t, 0.1, 0.2))
		end,
	}
	-- Eight: from over her head with everything she has.
	LIST.pour8 = {
		body = {
			seconds = 1.2,
			keys = {
				{
					0,
					P({
						S = v(168, 0, 10),
						E = 40,
						w = 26,
						n = 14,
						face = "effort",
						quick = 26,
						hand = CUP,
						wings = OPEN,
					}),
				},
				{
					0.16,
					P({
						S = v(74, 0, 14),
						E = 6,
						w = -30,
						n = 20,
						face = "shout",
						quick = 26,
						hand = 0,
						wings = OPEN,
					}),
					press = 0.6,
				},
				{
					0.5,
					P({
						S = v(48, 0, 122),
						E = 4,
						w = 10,
						n = 12,
						face = "joy",
						quick = 11,
						hand = 0,
						wings = OPEN,
					}),
				},
			},
		},
		arms = "both",
		long = 1.15,
		turn = 1,
		ball = function(d)
			return (d.palm(1) + d.palm(-1)) / 2 + d.up * 0.35, 1.1 * (1 - rise(d.t, 0.14, 0.26))
		end,
	}
	-- Into the one she sits on: both palms go down, and the light with them. Then it pops, and she flies.
	LIST.feed = {
		body = P({ S = v(48, 0, 4), E = 20, w = -26, n = 22, face = "determined", quick = 34, hand = 0 }),
		arms = "both",
		long = 0.4,
		turn = 0,
		hand = function(d, side)
			local down = rise(d.t, 0, 0.1)
			local at = d.chest + d.look * 0.75 + d.right * (0.34 * side) - d.up * (0.3 + 0.7 * down)
			local spot, out = d.near(at)
			if not spot then
				return { at = at, out = d.up, way = d.look, grip = 0, lift = 0 }
			end
			return { at = at:Lerp(spot, down), out = out, way = d.look, grip = 0, lift = 0.03 }
		end,
		ball = function(d)
			return (d.palm(1) + d.palm(-1)) / 2, (0.35 + 0.1 * d.count) * (1 - rise(d.t, 0.08, 0.3))
		end,
	}

	-- Too few, or not here.
	LIST.no = {
		body = P({
			S = v(20, 0, 44),
			E = 92,
			w = -3,
			n = 2,
			face = "pout",
			quick = 20,
			hand = 0,
			move = function(t, add)
				local d = max(0, 1 - t * 1.5)
				add("neck", 0, 24 * sin(t * 17) * d)
				add("waist", 0, 5 * sin(t * 17) * d)
			end,
		}),
		arms = "both",
		long = 0.75,
		turn = 0.4,
	}

	-- Her monster holds a size it has not lived for and sways more and more: arms out like somebody on a rope, against it. Until it is over.
	LIST.totter = {
		body = P({
			S = v(4, 0, 80),
			E = 8,
			W = v(-24, 0, 0),
			w = -4,
			n = 4,
			face = "wobble",
			quick = 11,
			hand = 0,
			wings = OPEN,
			move = function(t, add)
				local much = clamp(0.35 + t * 0.09, 0, 1)
				local s, c = sin(t * (1.6 + 0.16 * clamp(t, 0, 10))), sin(t * 5.3)
				add("waist", 0, 0, 18 * much * s)
				add("neck", 0, 0, -13 * much * s)
				-- the one goes up as the other goes down, and both paddle a little
				add("leftshoulder", 14 * much * c, 0, -40 * much * s)
				add("rightshoulder", -14 * much * c, 0, -40 * much * s)
			end,
		}),
		arms = "both",
	}

	-- Two on foot meet: hand against hand, over their heads. `at` is halfway between them; both begin at the same time.
	Poses.ACTS.five = {
		seconds = 1.7,
		keys = {
			{
				0,
				P({
					rs = v(96, 0, 40),
					re = v(58),
					ls = v(-14, 0, -24),
					le = v(30),
					w = v(10, -16, 0),
					n = v(4, 12, 0),
					dip = 12,
					ahead = -0.1,
					quick = 21,
					hand = 0,
				}),
				face = "determined",
			},
			{
				0.3,
				P({
					rs = v(128, 0, 6),
					re = v(6),
					ls = v(-26, 0, -30),
					le = v(24),
					w = v(-9, 14, 0),
					n = v(12, -8, 0),
					A = -24,
					ahead = 0.42,
					quick = 27,
					hand = 0,
				}),
				face = "laugh",
			},
			-- That one was good: she shakes her hand and laughs.
			{
				0.66,
				P({
					rs = v(52, 0, 34),
					re = v(70),
					ls = v(4, 0, -20),
					le = v(28),
					w = v(6, 0, -3),
					n = v(6, 0, 7),
					ahead = -0.05,
					quick = 17,
					hand = 0.1,
					move = function(t, add)
						add("rightwrist", 0, 0, 34 * sin(t * 30) * max(0, 1 - t * 1.6))
					end,
				}),
				face = "laugh",
				say = "giggle",
			},
		},
	}
	LIST.five = {
		body = "five",
		whole = "five",
		arms = "right",
		long = 1.7,
		turn = 0.5,
		hits = 0.43,
		hand = function(d)
			if d.t > 0.7 then
				return nil
			end
			local wind = d.chest + d.right * 0.8 + d.up * 0.95 - d.look * 0.15
			local at = wind:Lerp(d.at, rise(d.t, 0.26, 0.43) - 0.7 * rise(d.t, 0.5, 0.72))
			return {
				at = at,
				out = -d.look,
				way = d.up + d.look * 0.12,
				share = rise(d.t, 0, 0.14),
				grip = 0,
				lift = 0.02,
			}
		end,
	}

	-- What she does with her own monster beside her.
	Poses.Fond = require(script.Parent.Fond)(Poses)
	for name, one in Poses.Fond.LIST do
		LIST[name] = one
	end

	-- Which of them for so many lights.
	local function step(count: number): number
		return if count >= 6 then 8 elseif count >= 2 then 3 else 1
	end

	return {
		LIST = LIST,
		Step = step,
		-- Rows that the scenes and calls have need not be here: whatever Poses knows can be laid over a ride.
		Any = function(name: string): any
			local one = LIST[name]
			if one then
				return one
			end
			if Poses.ACTS[name] or ROWS[name] then
				one = {
					body = name,
					arms = "both",
					long = Poses.seconds(name),
					turn = 0,
					whole = name,
					touch = Poses.Calls.TOUCH[name] or Poses.Jobs.TOUCH[name] or Poses.Life.TOUCH[name],
				}
				LIST[name] = one
				return one
			end
			return nil
		end,
	}
end
