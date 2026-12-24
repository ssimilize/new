--!native
--[[
	Rides: how she is on a monster, in four sizes, and how a pop throws her about. Rows of Poses like all others; who puts them
	in their place, holds her hands in the fur and lets her bounce is core/client/Hero/Ride.

		Rides.ON[size + 1]       { still, go, fast, up, down, brake, show? }: names of rows for what the monster does (kitten
		                         0, horse 1, house 2, hill 3)
		Rides.UP, Rides.DOWN     six ways to be thrown up, six to fall: { row, spin?, high?, hang? }

	What a row says besides (Ride reads it):
		hold = { left = "fur", right = "brow" }          "fur": that hand holds on where the pose has it; or a place on herself
		                                                 (Reach.SPOTS); nil = it is free
		legs = "hug" | "plant"                           her calves lie along the fur; her soles stand on it. nil = only not in it
		lay = true                                       her chest goes down until it lies on the fur
]]

return function(Poses: any): any
	local sin, cos, abs, max, min = math.sin, math.cos, math.abs, math.max, math.min
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS, P = Poses.ROWS, Poses.Acts.P
	local HALF, OPEN, FOLDED = ROWS.run.wings, ROWS.cheer.wings, ROWS.stand.wings
	local BACK = { up = -4, sweep = 30, bend = -4, beat = 8, pace = 5, flat = 0.6 } -- laid back by the wind
	local BOTH = { left = "fur", right = "fur" }
	local GRIP = 0.72

	local function row(name: string, p: any, more: any)
		local out = P(p)
		out.ground = p.ground == true
		out.high = p.high or 0
		out.saddle = not out.ground and out.high < -0.8 -- she sits: her feet hang lower than what she sits on
		for key, value in more do
			out[key] = value
		end
		ROWS[name] = out
	end
	-- Somebody who breathes and is not made of wood.
	local function alive(much: number, pace: number?): (number, any) -> ()
		local w = pace or 2.1
		return function(t, add)
			local b = sin(t * w) * much
			add("waist", 1.1 * b, 1.6 * much * sin(t * w * 0.43))
			add("neck", -1.2 * b, -2.4 * much * sin(t * w * 0.43 + 0.6), 1.5 * much * sin(t * w * 0.31))
		end
	end

	-- ─── A kitten: she is as small as its ear, and lies on it ────────────────────────

	-- On her belly, both hands deep in the fur, her chin up: everything is large from here.
	local CLING = {
		S = v(118, 0, 34),
		E = v(46),
		lh = v(6, 0, -24),
		rh = v(10, 0, 20),
		lk = -34,
		rk = -16,
		la = -30,
		ra = -34,
		w = -6,
		n = 46,
		tilt = -56,
		hand = GRIP,
		quick = 15,
		high = -1.5,
	}
	local function cling(more: any): any
		local out = table.clone(CLING)
		for key, value in more do
			out[key] = value
		end
		return out
	end
	row("cling", cling({ face = "happy" }), {
		hold = BOTH,
		legs = "hug",
		lay = true,
		move = function(t, add)
			-- She looks up a lot, and kicks her heels.
			local look = max(0, sin(t * 0.9)) ^ 2
			add("neck", 10 * look, 16 * sin(t * 0.63), 5 * sin(t * 0.4))
			add("leftknee", -26 * max(0, sin(t * 2.6)))
			add("rightknee", -26 * max(0, -sin(t * 2.6)))
			add("waist", 1.2 * sin(t * 2.1))
		end,
	})
	row(
		"clingrun",
		cling({
			face = "joy",
			n = 40,
			lh = v(0, 0, -20),
			rh = v(0, 0, 20),
			lk = -18,
			rk = -30,
			quick = 22,
			wings = BACK,
		}),
		{
			hold = BOTH,
			legs = "hug",
			lay = true,
			move = function(t, add)
				local p = t * 11
				add("lefthip", 7 * sin(p), 0, 3 * sin(p * 0.5))
				add("righthip", -7 * sin(p), 0, 3 * sin(p * 0.5))
				add("leftknee", -10 * max(0, sin(p)))
				add("rightknee", -10 * max(0, -sin(p)))
				add("neck", 2 * sin(p), 5 * sin(t * 1.9))
			end,
		}
	)
	-- The kitten leaps: her legs fly up behind her, only the hands are still there.
	row(
		"clingfly",
		cling({
			face = "shout",
			n = 34,
			lh = v(-34, 0, -18),
			rh = v(-24, 0, 26),
			lk = -12,
			rk = -34,
			quick = 20,
			high = -1.1,
			wings = OPEN,
		}),
		{
			hold = BOTH,
			move = function(t, add)
				add("lefthip", 13 * sin(t * 15))
				add("righthip", -13 * sin(t * 15))
				add("leftknee", -12 * max(0, sin(t * 15 + 1)))
				add("rightknee", -12 * max(0, -sin(t * 15 + 1)))
			end,
		}
	)
	row(
		"clingbrake",
		cling({
			face = "surprised",
			w = -20,
			n = 30,
			lh = v(14, 0, -30),
			rh = v(14, 0, 30),
			lk = -70,
			rk = -70,
			quick = 26,
		}),
		{
			hold = BOTH,
			lay = true,
		}
	)

	-- Asleep, with her cheek in its fur.
	row("clingnap", cling({ face = "calm", w = -10, n = v(12, 30, 24), lk = -10, rk = -24, quick = 5 }), {
		hold = BOTH,
		legs = "hug",
		lay = true,
		move = function(t, add)
			local b = sin(t * 1.4)
			add("waist", 1.8 * b)
			add("neck", -1.6 * b)
		end,
	})

	-- ─── A horse: she rides ──────────────────────────────────────────────────────────

	-- So deep that her seat is in the fur: there is nothing of her behind her thighs, and what stays free there looks like hovering.
	local SEAT = { lh = v(56, 0, -30), rh = v(56, 0, 30), lk = -74, rk = -74, la = 12, ra = 12, high = -1.58 }
	local function seat(more: any): any
		local out = table.clone(SEAT)
		for key, value in more do
			out[key] = value
		end
		return out
	end
	-- At ease: one hand in the fur, the other on her knee, her back round.
	row(
		"ride",
		seat({
			rs = v(52, 0, 10),
			re = 24,
			ls = v(20, 0, -26),
			le = v(38, 0, 18),
			w = v(-5, 8, 3),
			n = v(5, -8, -2),
			lk = -62,
			hand = { 2, GRIP },
			quick = 13,
			wings = FOLDED,
			face = "happy",
		}),
		{
			hold = { left = "knee", right = "fur" },
			legs = "hug",
			move = function(t, add)
				alive(1.2)(t, add)
				add("leftankle", 10 * sin(t * 2.3))
				add("rightankle", 7 * sin(t * 2.3 + 1.9))
				add("leftknee", 7 * sin(t * 1.7))
			end,
		}
	)
	-- On her own paint: her weight behind, her legs ahead, no hands.
	row(
		"rideslide",
		seat({
			rs = v(96, 0, 58),
			re = 12,
			ls = v(70, 0, -84),
			le = 18,
			lh = v(98, 0, -34),
			rh = v(98, 0, 34),
			lk = -34,
			rk = -34,
			la = 30,
			ra = 30,
			w = 22,
			n = v(-6, 0, 0),
			tilt = 8,
			hand = 0,
			quick = 12,
			wings = OPEN,
			face = "gale",
		}),
		{
			move = function(t, add)
				local s = sin(t * 2.7)
				add("waist", 0, 6 * s, 9 * s)
				add("neck", 0, 0, -8 * s)
				add("leftshoulder", 14 * sin(t * 5.1), 0, 8 * s)
				add("rightshoulder", 14 * sin(t * 5.1 + 2), 0, 8 * s)
			end,
		}
	)
	-- The clay one makes itself flat, and so does she: on her belly, both hands over her head.
	row(
		"rideduck",
		seat({
			S = v(150, 0, 14),
			E = 92,
			w = -40,
			n = v(-8, 10, 0),
			lh = v(38, 0, -34),
			rh = v(38, 0, 34),
			lk = -58,
			rk = -58,
			hand = 0.3,
			quick = 24,
			wings = FOLDED,
			face = "squeeze",
		}),
		{
			legs = "hug",
			lay = true,
			move = function(t, add)
				add("neck", 0, 6 * sin(t * 2.6))
				add("waist", 1.2 * sin(t * 31))
			end,
		}
	)
	-- Asleep on its neck, both arms round it.
	row(
		"ridenap",
		seat({
			S = v(86, 0, 14),
			E = 26,
			w = -34,
			n = v(-2, 28, 20),
			lk = -66,
			hand = 0.4,
			quick = 5,
			wings = FOLDED,
			face = "calm",
		}),
		{
			hold = BOTH,
			legs = "hug",
			lay = true,
			move = function(t, add)
				local b = sin(t * 1.4)
				add("waist", 1.8 * b)
				add("neck", -1.4 * b)
				add("leftankle", 3 * sin(t * 0.8))
			end,
		}
	)
	row(
		"ridetrot",
		seat({
			S = v(56, 0, 12),
			E = 30,
			w = -7,
			n = 8,
			hand = GRIP,
			quick = 16,
			wings = HALF,
			face = "happy",
		}),
		{ hold = BOTH, legs = "hug", move = alive(1) }
	)
	-- Flat over the neck, out of the seat, elbows wide: the hair does the rest.
	row(
		"ridefast",
		seat({
			S = v(82, 0, 30),
			E = 58,
			lh = v(44, 0, -30),
			rh = v(44, 0, 30),
			lk = -96,
			rk = -96,
			la = 6,
			ra = 6,
			w = -30,
			n = 36,
			high = -1.44,
			tilt = -14,
			hand = GRIP,
			quick = 17,
			wings = BACK,
			face = "determined",
		}),
		{
			hold = BOTH,
			legs = "hug",
			move = function(t, add)
				add("neck", 0, 5 * sin(t * 1.3), 2 * sin(t * 0.9))
			end,
		}
	)
	-- Because she can: on her feet, one arm back for balance, the other hand wide open to the front.
	row("ridestand", {
		ls = v(18, 0, -96),
		le = v(10, 0, -14),
		lw = v(0, 0, 24),
		rs = v(34, 0, 74),
		re = v(24),
		rw = v(0, 0, -20),
		lh = v(46, 16, -20),
		rh = v(22, -14, 22),
		lk = -72,
		rk = -58,
		la = 26,
		ra = 34,
		w = v(-16, 16, 0),
		n = v(18, -16, 0),
		hand = 0.05,
		quick = 13,
		ground = true,
		wings = OPEN,
		face = "joy",
	}, {
		legs = "plant",
		move = function(t, add)
			add("leftshoulder", 6 * sin(t * 3.1), 0, 9 * sin(t * 2.3))
			add("rightshoulder", 7 * sin(t * 2.7), 0, 9 * sin(t * 2.3 + 0.7))
			add("waist", 0, 0, 4 * sin(t * 2.3 + 0.3))
			add("neck", 0, 0, -4 * sin(t * 2.3 + 0.3))
		end,
	})
	-- One hand as high as it goes; the knees hold.
	row(
		"ridejump",
		seat({
			rs = v(-12, 0, 142),
			re = v(4, 0, 10),
			ls = v(64, 0, -10),
			le = 28,
			w = v(8, -6, 5),
			n = v(14, 4, -4),
			high = -0.9,
			hand = { GRIP, 0 },
			quick = 22,
			wings = OPEN,
			face = "joy",
		}),
		{
			hold = { left = "fur" },
			legs = "hug",
			move = function(t, add)
				add("rightshoulder", 0, 0, 7 * sin(t * 9))
				add("rightwrist", 0, 0, 16 * sin(t * 9 - 0.8))
			end,
		}
	)
	row(
		"ridefall",
		seat({
			S = v(60, 0, 22),
			E = 14,
			lh = v(26, 0, -40),
			rh = v(38, 0, 36),
			lk = -34,
			rk = -52,
			w = -12,
			n = 6,
			high = -0.55,
			hand = GRIP,
			quick = 18,
			wings = OPEN,
			face = "shout",
		}),
		{
			hold = BOTH,
			move = function(t, add)
				add("lefthip", 9 * sin(t * 13))
				add("righthip", -9 * sin(t * 13))
			end,
		}
	)
	row(
		"ridebrake",
		seat({
			S = v(62, 0, 14),
			E = 6,
			lh = v(78, 0, -26),
			rh = v(78, 0, 26),
			lk = -34,
			rk = -34,
			la = 24,
			ra = 24,
			w = 20,
			n = -8,
			hand = GRIP,
			quick = 26,
			wings = OPEN,
			face = "surprised",
		}),
		{ hold = BOTH, legs = "hug" }
	)

	-- Up a wall: she hangs on her back, both arms around the neck, and does not look down. Then she does.
	row(
		"rideclimb",
		seat({
			S = v(96, 0, 16),
			E = 44,
			lh = v(70, 0, -36),
			rh = v(70, 0, 36),
			lk = -104,
			rk = -104,
			w = -34,
			n = 30,
			high = -1.52,
			hand = GRIP,
			quick = 18,
			wings = FOLDED,
			face = "effort",
		}),
		{
			hold = BOTH,
			legs = "hug",
			lay = true,
			move = function(t, add)
				local peek = max(0, sin(t * 0.9)) ^ 6
				add("neck", -34 * peek, 46 * peek)
				add("waist", 2 * sin(t * 6))
			end,
		}
	)
	-- Gliding: her knees hold, and she is a plane.
	row(
		"rideglide",
		seat({
			S = v(8, 0, 92),
			E = v(8, 0, 6),
			W = v(-8),
			lh = v(40, 0, -32),
			rh = v(40, 0, 32),
			lk = -84,
			rk = -84,
			w = v(-10),
			n = 16,
			high = -1.46,
			hand = 0,
			quick = 9,
			wings = OPEN,
			face = "calm",
		}),
		{
			legs = "hug",
			move = function(t, add)
				local a = sin(t * 1.5)
				add("leftshoulder", 5 * sin(t * 2.2), 0, 12 * a)
				add("rightshoulder", 5 * sin(t * 2.2 + 1), 0, 12 * a)
				add("waist", 0, 0, 6 * a)
				add("neck", 0, 0, -5 * a)
			end,
		}
	)
	-- Through water: her feet come up, and she would rather not get wet. Now and then one foot tries it.
	row(
		"rideswim",
		seat({
			rs = v(54, 0, 8),
			re = 26,
			ls = v(28, 0, -58),
			le = v(30, 0, -10),
			lw = v(-20),
			lh = v(94, 0, -34),
			rh = v(94, 0, 34),
			lk = -58,
			rk = -58,
			la = 26,
			ra = 26,
			w = 6,
			n = v(-6, 12, 0),
			high = -1.46,
			hand = { 0.1, GRIP },
			quick = 11,
			wings = OPEN,
			face = "o",
		}),
		{
			hold = { right = "fur" },
			move = function(t, add)
				local dip = max(0, sin(t * 1.3)) ^ 4
				add("leftknee", -40 * dip)
				add("lefthip", -26 * dip)
				add("neck", -10 * dip, 14 * dip)
				add("leftshoulder", 0, 0, -8 * sin(t * 2.6))
				add("waist", 0, 0, 3 * sin(t * 1.9))
			end,
		}
	)

	-- ─── A house: she stands on its head and looks out ───────────────────────────────

	-- The hand over her eyes, the other fist on her hip.
	row("tower", {
		rs = v(66, 0, 60),
		re = v(96, 0, 0),
		rw = v(0, 0, 10),
		ls = v(-20, 0, -46),
		le = v(16, 0, 88),
		lh = v(2, 8, -15),
		rh = v(4, -10, 17),
		lk = -4,
		rk = -10,
		la = 2,
		ra = 6,
		w = v(-3, -8, 2),
		n = v(2, 6, -5),
		hand = { 1, 0 },
		quick = 14,
		ground = true,
		wings = HALF,
		face = "happy",
	}, {
		hold = { left = "hip", right = "brow" },
		legs = "plant",
		move = function(t, add)
			alive(1)(t, add)
			add("neck", 0, 20 * sin(t * 0.55)) -- from one end of the land to the other
			add("waist", 0, 9 * sin(t * 0.55 - 0.25))
		end,
	})
	-- As on a board: sideways, deep in her knees, her arms are the pole of a rope dancer.
	row("towergo", {
		rs = v(24, 0, 82),
		re = v(16, 0, 8),
		ls = v(-22, 0, -84),
		le = v(16, 0, -8),
		lh = v(38, 44, -34),
		rh = v(38, -44, 34),
		lk = -68,
		rk = -68,
		la = 32,
		ra = 32,
		w = v(-10, 26, 0),
		n = v(12, -26, 0),
		hand = 0.15,
		quick = 14,
		ground = true,
		wings = BACK,
		face = "joy",
	}, {
		legs = "plant",
		move = function(t, add)
			local s = sin(t * 2.2)
			add("leftshoulder", 5 * sin(t * 3.4), 0, 8 * s)
			add("rightshoulder", 5 * sin(t * 3.4 + 1), 0, 8 * s)
			add("waist", 0, 0, 3 * s)
			add("neck", 0, 4 * sin(t * 0.9), -3 * s)
		end,
	})
	-- On her own paint, twice as fast as she can run: sideways, low, as on a board.
	row("towerslide", {
		rs = v(34, 0, 96),
		re = v(10, 0, 4),
		ls = v(-10, 0, -112),
		le = v(26, 0, -14),
		lh = v(56, 62, -40),
		rh = v(34, -30, 44),
		lk = -92,
		rk = -58,
		la = 36,
		ra = 24,
		w = v(-22, 52, 8),
		n = v(16, -50, -6),
		hand = 0.1,
		quick = 13,
		ground = true,
		wings = OPEN,
		face = "gale",
	}, {
		legs = "plant",
		move = function(t, add)
			local s, c = sin(t * 3.1), sin(t * 2.3 + 1)
			add("leftshoulder", 7 * c, 0, 13 * s)
			add("rightshoulder", 7 * c, 0, 13 * s)
			add("waist", 3 * c, 0, 7 * s)
			add("neck", 0, 0, -6 * s)
		end,
	})
	-- It is quiet: on the edge, her feet over the world.
	row("towersit", {
		S = v(-30, 0, 26),
		E = 10,
		lh = v(74, 0, -10),
		rh = v(78, 0, 12),
		lk = -58,
		rk = -66,
		w = v(9, 0, 0),
		n = v(6, 0, 0),
		high = -1.62,
		hand = 0.2,
		quick = 10,
		wings = FOLDED,
		face = "happy",
	}, {
		hold = BOTH,
		move = function(t, add)
			alive(1.2, 1.7)(t, add)
			add("leftknee", 20 * sin(t * 2.7))
			add("rightknee", 20 * sin(t * 2.7 + 2.6))
			add("neck", 3 * sin(t * 0.7), 9 * sin(t * 0.45))
		end,
	})
	-- It has been quiet for long: her chin sinks, she starts up, and it sinks again.
	row("towernap", {
		S = v(24, 0, -16),
		E = 52,
		lh = v(74, 0, -10),
		rh = v(78, 0, 12),
		lk = -62,
		rk = -66,
		w = v(-13, 0, 6),
		n = v(-15, 0, 9),
		high = -1.62,
		hand = 0.3,
		quick = 5,
		wings = FOLDED,
		face = "calm",
	}, {
		move = function(t, add)
			local u = t % 7.6
			local sinks = min(u / 6.8, 1)
			local up = max(0, (u - 6.8) / 0.8)
			add("neck", -20 * sinks * (1 - up) + 2 * sin(t * 1.5), 0, 5 * sinks * (1 - up))
			add("waist", -5 * sinks * (1 - up) + 1.6 * sin(t * 1.5 + 0.6))
			add("leftknee", 4 * sin(t * 1.1))
			add("rightknee", 4 * sin(t * 1.1 + 2))
		end,
	})
	row("towerfall", {
		S = v(70, 0, 26),
		E = 40,
		lh = v(92, 0, -26),
		rh = v(60, 0, 24),
		lk = -120,
		rk = -110,
		la = 28,
		ra = 40,
		w = -40,
		n = 44,
		hand = GRIP,
		quick = 24,
		ground = true,
		wings = OPEN,
		face = "shout",
	}, { hold = BOTH, legs = "plant" })

	-- ─── A hill: the bow of a ship ───────────────────────────────────────────────────

	-- Arms wide open, chest out, eyes half closed: the wind does what it wants.
	row("prow", {
		rs = v(-24, 0, 92),
		re = v(8, 0, 10),
		rw = v(0, 0, -14),
		ls = v(-24, 0, -92),
		le = v(8, 0, -10),
		lw = v(0, 0, 14),
		lh = v(12, 6, -7),
		rh = v(-12, -8, 9),
		lk = -20,
		rk = -8,
		la = 10,
		ra = 18,
		w = v(13, 0, 0),
		n = v(12, 0, 0),
		hand = 0,
		quick = 9,
		ground = true,
		wings = OPEN,
		face = "happy",
	}, {
		legs = "plant",
		move = function(t, add)
			local s = sin(t * 1.4)
			add("leftshoulder", 4 * sin(t * 1.9), 0, 6 * s)
			add("rightshoulder", 4 * sin(t * 1.9 + 0.8), 0, -6 * s)
			add("leftwrist", 0, 0, 9 * sin(t * 1.9 - 0.9))
			add("rightwrist", 0, 0, -9 * sin(t * 1.9 - 0.1))
			add("waist", 1.5 * s, 0, 2 * sin(t * 0.9))
			add("neck", 3 * sin(t * 0.7), 8 * sin(t * 0.5), -2 * sin(t * 0.9))
		end,
	})
	-- Nothing moves: fists on her hips, one foot up on the fur, all this is hers.
	row("prowstill", {
		S = v(-22, 0, 48),
		E = v(14, 0, -88),
		lh = v(50, 6, -8),
		rh = v(-4, -8, 9),
		lk = -72,
		rk = -4,
		la = 22,
		ra = 8,
		w = v(5, 0, 0),
		n = v(3, 0, 0),
		hand = 1,
		quick = 11,
		ground = true,
		wings = OPEN,
		face = "determined",
	}, {
		hold = { left = "hip", right = "hip" },
		legs = "plant",
		move = function(t, add)
			alive(1, 1.6)(t, add)
			add("neck", 0, 14 * sin(t * 0.4))
		end,
	})

	-- ─── Thrown up ───────────────────────────────────────────────────────────────────

	row("popstar", {
		S = v(-8, 0, 126),
		E = v(4, 0, 6),
		lh = v(4, 0, -42),
		rh = v(4, 0, 42),
		lk = -6,
		rk = -6,
		la = -26,
		ra = -26,
		w = 10,
		n = 12,
		high = 0.3,
		hand = 0,
		quick = 30,
		wings = OPEN,
		face = "joy",
	}, {})
	row("poptuck", {
		S = v(64, 0, 4),
		E = v(74),
		lh = v(112, 0, -8),
		rh = v(112, 0, 8),
		lk = -128,
		rk = -128,
		la = 10,
		ra = 10,
		w = -30,
		n = -14,
		high = 0.3,
		hand = 0.7,
		quick = 30,
		wings = FOLDED,
		face = "blink",
	}, {})
	row("popswim", {
		S = v(120, 0, 30),
		E = 14,
		lh = v(-8, 0, -8),
		rh = v(-8, 0, 8),
		lk = -14,
		rk = -14,
		la = -40,
		ra = -40,
		w = 16,
		n = 38,
		tilt = -78,
		high = 0.3,
		hand = 0,
		quick = 24,
		wings = HALF,
		face = "surprised",
	}, {
		move = function(t, add)
			local p = t * 17
			add("leftshoulder", 62 * sin(p), 0, -20 * cos(p))
			add("rightshoulder", 62 * sin(p + math.pi), 0, 20 * cos(p + math.pi))
			add("lefthip", 26 * sin(p * 1.2))
			add("righthip", -26 * sin(p * 1.2))
		end,
	})
	-- Sits down on nothing, one leg over the other, and notices.
	row("popchair", {
		S = v(-46, 0, 74),
		E = v(104, 0, -30),
		lh = v(84, 0, -4),
		rh = v(96, -14, -16),
		lk = -84,
		rk = -66,
		la = 4,
		ra = 2,
		w = 14,
		n = 4,
		high = 0.3,
		hand = 0.2,
		quick = 26,
		wings = FOLDED,
		face = "wink",
	}, {})
	row("poptwirl", {
		S = v(-6, 0, 156),
		E = v(8, 0, 26),
		lh = v(2, 0, -2),
		rh = v(38, -16, -4),
		lk = -4,
		rk = -86,
		la = -44,
		ra = -40,
		w = 6,
		n = 14,
		high = 0.3,
		hand = 0.1,
		quick = 26,
		wings = HALF,
		face = "joy",
	}, {})
	row("popflop", {
		S = v(40, 0, 88),
		E = 22,
		lh = v(-24, 0, -30),
		rh = v(-18, 0, 34),
		lk = -34,
		rk = -48,
		la = -30,
		ra = -30,
		w = 18,
		n = 26,
		tilt = -82,
		high = 0.2,
		hand = 0,
		quick = 22,
		wings = OPEN,
		face = "surprised",
	}, {
		move = function(t, add)
			add("leftshoulder", 0, 0, 16 * sin(t * 24))
			add("rightshoulder", 0, 0, -16 * sin(t * 24))
		end,
	})

	-- ─── Falling ─────────────────────────────────────────────────────────────────────

	row("dropcoaster", {
		S = v(-14, 0, 152),
		E = v(4, 0, 6),
		lh = v(76, 0, -14),
		rh = v(82, 0, 14),
		lk = -70,
		rk = -78,
		la = 4,
		ra = 8,
		w = 6,
		n = 10,
		high = -0.6,
		hand = 0,
		quick = 26,
		wings = OPEN,
		face = "shout",
	}, {
		move = function(t, add)
			add("leftshoulder", 0, 0, 9 * sin(t * 19))
			add("rightshoulder", 0, 0, 9 * sin(t * 19 + 1))
		end,
	})
	row("dropsky", {
		S = v(10, 0, 98),
		E = v(8, 0, 66),
		lh = v(-6, 0, -28),
		rh = v(-6, 0, 28),
		lk = -62,
		rk = -62,
		la = -20,
		ra = -20,
		w = 20,
		n = 34,
		tilt = -84,
		high = 0.2,
		hand = 0,
		quick = 22,
		wings = OPEN,
		face = "joy",
	}, {
		move = function(t, add)
			add("leftshoulder", 5 * sin(t * 21), 0, 5 * sin(t * 17))
			add("rightshoulder", 5 * sin(t * 21 + 1), 0, 5 * sin(t * 17 + 2))
			add("roll", 5 * sin(t * 5))
		end,
	})
	row("dropseat", {
		S = v(110, 0, 42),
		E = 10,
		lh = v(112, 0, -20),
		rh = v(104, 0, 22),
		lk = -22,
		rk = -34,
		la = -10,
		ra = -4,
		w = -18,
		n = -10,
		tilt = 26,
		high = -0.5,
		hand = 0,
		quick = 24,
		wings = OPEN,
		face = "surprised",
	}, {
		move = function(t, add)
			add("leftshoulder", 9 * sin(t * 22))
			add("rightshoulder", 9 * sin(t * 22 + 2))
			add("lefthip", 7 * sin(t * 18))
			add("righthip", 7 * sin(t * 18 + 2))
		end,
	})
	row("drophead", {
		S = v(4, 0, 22),
		E = 10,
		lh = v(0, 0, -4),
		rh = v(18, 0, 6),
		lk = -10,
		rk = -42,
		la = -44,
		ra = -44,
		w = 6,
		n = 12,
		high = 0.2,
		hand = 2,
		quick = 24,
		wings = BACK,
		face = "determined",
	}, {})
	-- The floor is gone, her legs do not know it yet.
	row("droprun", {
		S = v(0, 0, 14),
		E = 84,
		lh = v(12, 0, -3),
		rh = v(12, 0, 3),
		lk = -40,
		rk = -40,
		w = -6,
		n = -16,
		high = 0.2,
		hand = 1,
		quick = 30,
		wings = HALF,
		face = "surprised",
	}, {
		move = function(t, add)
			local p = t * 25
			local s, c = sin(p), cos(p)
			add("righthip", 58 * s)
			add("lefthip", -58 * s)
			add("rightknee", -46 * c)
			add("leftknee", 46 * c)
			add("rightshoulder", -58 * s)
			add("leftshoulder", 58 * s)
		end,
	})
	row("dropball", {
		S = v(70, 0, -4),
		E = v(66),
		lh = v(118, 0, -10),
		rh = v(118, 0, 10),
		lk = -132,
		rk = -132,
		la = 14,
		ra = 14,
		w = -34,
		n = -4,
		high = -0.2,
		hand = 0.8,
		quick = 28,
		wings = FOLDED,
		face = "joy",
	}, {})

	-- ─── And there again ─────────────────────────────────────────────────────────────

	-- Down she comes: both hands into the fur, her face in it, and then she laughs.
	row(
		"ridegrab",
		seat({
			S = v(66, 0, 26),
			E = 46,
			lh = v(52, 0, -38),
			rh = v(52, 0, 38),
			lk = -86,
			rk = -86,
			w = -40,
			n = 8,
			high = -1.62,
			hand = GRIP,
			quick = 30,
			wings = HALF,
			face = "blink",
		}),
		{ hold = BOTH, legs = "hug" }
	)
	row(
		"ridelaugh",
		seat({
			S = v(56, 0, 16),
			E = 32,
			w = 6,
			n = 14,
			hand = GRIP,
			quick = 18,
			wings = OPEN,
			face = "joy",
		}),
		{
			hold = BOTH,
			legs = "hug",
			move = function(t, add)
				local h = abs(sin(t * 15))
				add("waist", -5 * h)
				add("neck", 7 * h, 0, 4 * sin(t * 4))
				add("high", 0.05 * h)
			end,
		}
	)
	row("towergrab", {
		S = v(60, 0, 24),
		E = 24,
		lh = v(104, 0, -24),
		rh = v(74, 0, 28),
		lk = -128,
		rk = -122,
		la = 26,
		ra = 44,
		w = -44,
		n = 40,
		ground = true,
		hand = { GRIP, GRIP },
		quick = 30,
		wings = OPEN,
		face = "blink",
	}, { hold = BOTH, legs = "plant" })
	row("towerlaugh", {
		S = v(-4, 0, 62),
		E = v(48, 0, 20),
		lh = v(16, 6, -14),
		rh = v(16, -6, 14),
		lk = -30,
		rk = -30,
		la = 14,
		ra = 14,
		w = 10,
		n = 16,
		ground = true,
		hand = 1,
		quick = 17,
		wings = OPEN,
		face = "joy",
	}, {
		legs = "plant",
		move = function(t, add)
			local h = abs(sin(t * 14))
			add("waist", -5 * h)
			add("neck", 6 * h, 0, 5 * sin(t * 4))
			add("leftshoulder", 0, 0, -8 * h)
			add("rightshoulder", 0, 0, 8 * h)
		end,
	})

	local Rides = {}

	Rides.ON = {
		{
			still = "cling",
			go = "clingrun",
			fast = "clingrun",
			up = "clingfly",
			down = "clingfly",
			brake = "clingbrake",
			grab = "clingbrake",
			laugh = "cling",
			climb = "cling",
			glide = "clingfly",
			swim = "clingbrake",
			duck = "clingbrake",
			nap = "clingnap",
		},
		{
			still = "ride",
			go = "ridetrot",
			fast = "ridefast",
			up = "ridejump",
			down = "ridefall",
			brake = "ridebrake",
			grab = "ridegrab",
			laugh = "ridelaugh",
			show = "ridestand",
			climb = "rideclimb",
			glide = "rideglide",
			swim = "rideswim",
			slide = "rideslide",
			duck = "rideduck",
			nap = "ridenap",
		},
		{
			still = "tower",
			go = "towergo",
			fast = "towergo",
			up = "towerfall",
			down = "towerfall",
			brake = "towergo",
			grab = "towergrab",
			laugh = "towerlaugh",
			rest = "towersit",
			nap = "towernap",
			climb = "towergrab",
			glide = "prow",
			slide = "towerslide",
			duck = "rideduck",
		},
		{
			still = "prowstill",
			go = "prow",
			fast = "prow",
			up = "towerfall",
			down = "towerfall",
			brake = "towergo",
			grab = "towergrab",
			laugh = "towerlaugh",
			rest = "towersit",
			nap = "towernap",
			climb = "towergrab",
			glide = "prow",
		},
	}

	-- While she comes with her entrance: up on its back, whatever size it is.
	ROWS.stage = table.clone(ROWS.stand)
	ROWS.stage.ground, ROWS.stage.high = true, 0

	-- Her own way to stand (look.idle), while her monster rests: on a house and a hill as on the ground; in the saddle of a horse all of
	-- her above the belt. On a kitten she lies, and stands in no way at all.
	local LEGS = {
		lefthip = true,
		righthip = true,
		leftknee = true,
		rightknee = true,
		leftankle = true,
		rightankle = true,
	}
	function Rides.own(still: string, idle: string): string
		local a, b = ROWS[still], ROWS[idle]
		if not b or a.lay then
			return still
		elseif a.ground then
			return idle
		end
		local name = still .. "_" .. idle
		if ROWS[name] then
			return name
		end
		local out = table.clone(a)
		out.hold = nil
		for _, key in { "hand", "arm", "elbow", "neck", "face", "wings", "quick", "damp" } do
			out[key] = b[key]
		end
		local more = {}
		for joint, way in a.more or {} do
			if LEGS[joint] then
				more[joint] = way
			end
		end
		for joint, way in b.more or {} do
			if not LEGS[joint] then
				more[joint] = way
			end
		end
		local function back(row: any): Vector3
			return row.more and row.more.waist or v(row.waist or 0)
		end
		more.waist = back(a) + back(b) * 0.6
		out.more = more
		local move = b.move or a.move
		out.move = move
			and function(t: number, add: any, share: number)
				move(t, function(joint: string, x: number, y: number?, z: number?)
					if joint == "waist" then
						add(joint, x * 0.7, (y or 0) * 0.7, (z or 0) * 0.7)
					elseif
						joint == "neck"
						or not LEGS[joint] and joint ~= "high" and joint ~= "tilt" and joint ~= "roll"
					then
						add(joint, x, y, z)
					end
				end, share)
			end
		ROWS[name] = out
		return name
	end

	local pi = math.pi
	local turn = CFrame.Angles
	-- spin(u) is her turn around her own middle, u = 0 when she is thrown, 1 when she lands. hang: she stays up there a moment.
	Rides.UP = {
		{
			row = "popstar",
			spin = function(u)
				return turn(0, 0, 0.22 * sin(u * pi * 2))
			end,
		},
		{
			row = "poptuck",
			high = 1.2,
			spin = function(u)
				return turn(2 * pi * u * u * (3 - 2 * u), 0, 0)
			end,
		},
		{
			row = "popswim",
			spin = function(u)
				return turn(0, 0, 0.3 * sin(u * 11))
			end,
		},
		{
			row = "popchair",
			spin = function(u)
				return turn(0.12 * sin(u * pi), 0, 0)
			end,
		},
		{
			row = "poptwirl",
			high = 1.15,
			spin = function(u)
				return turn(0, 4 * pi * (1 - (1 - u) ^ 2), 0)
			end,
		},
		{
			row = "popflop",
			spin = function(u)
				return turn(0.2 * u, 0, 0)
			end,
		},
	}
	Rides.DOWN = {
		{ row = "dropcoaster" },
		{ row = "dropsky" },
		{
			row = "dropseat",
			spin = function(u)
				return turn(0.25 * sin(u * pi), 0, 0)
			end,
		},
		{
			row = "drophead",
			spin = function(u)
				return turn(
					-(
							if u < 0.45
								then 0.82 * pi * sin(u / 0.45 * pi / 2)
								elseif u < 0.62 then 0.82 * pi
								else 0.82 * pi + 1.18 * pi * ((u - 0.62) / 0.38)
						),
					0,
					0
				)
			end,
		},
		{ row = "droprun", hang = 0.22 },
		{
			row = "dropball",
			spin = function(u)
				return turn(-2 * pi * u, 0, 0)
			end,
		},
	}
	return Rides
end
