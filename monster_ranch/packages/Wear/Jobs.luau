--!native
--# selene: allow(mixed_table)
--[[
	Jobs: she shows a monster its work, once, with her own hands (systems/work: twelve places). Each one is that one job and
	nothing else, seen from the couch without a tool in her hand: pulling a carrot, turning a crank, blowing a horn.
	Her stroke falls at Jobs.STROKE, when the place itself answers (Places.strike), and at the end she looks at the monster:
	now you.

		Jobs.ACT[place of systems/work] = name of an act          Jobs.STROKE = seconds
		Jobs.TOUCH[act] = { left | right = { spot, from, to } }   as in Calls
]]

return function(Poses: any): any
	local sin, cos, max = math.sin, math.cos, math.max
	local function v(x: number, y: number?, z: number?): Vector3
		return Vector3.new(x, y or 0, z or 0)
	end
	local ROWS, ACTS, P = Poses.ROWS, Poses.ACTS, Poses.Acts.P
	local HALF, OPEN = ROWS.run.wings, ROWS.cheer.wings
	local FIST, GRIP = v(1, 1, 1), 0.86
	local STROKE = 0.35

	local Jobs = { ACT = {}, TOUCH = {}, STROKE = STROKE }

	-- Legs that bend for it: on a monster nobody sees them, and nothing here depends on them.
	local STAND = { H = v(16, 0, 13), K = -24, A = 8 }
	local LUNGE = { rh = v(58, 0, 8), rk = -64, ra = 4, lh = v(-26, 0, -12), lk = -14, la = -16 }
	local function with(legs: any, more: any): any
		local out = table.clone(legs)
		for key, value in more do
			out[key] = value
		end
		return P(out)
	end
	-- Now you: her open hand shows the place, her head is with the monster.
	local function you(at: number, face: string): any
		return {
			at,
			with(STAND, {
				rs = v(64, 0, 34),
				re = 18,
				rw = v(-40),
				ls = v(-18, 0, -42),
				le = 88,
				w = v(-4, -18, 0),
				n = v(8, 30, -8),
				hand = { FIST, 0 },
				face = face,
				quick = 15,
				wings = HALF,
			}),
		}
	end
	local function job(place: string, face: string, keys: { any }, touch: any?)
		local name = "job" .. place
		table.insert(keys, you(1.55, face))
		ACTS[name] = { seconds = 2.3, keys = keys }
		Jobs.ACT[place] = name
		local all = { left = { "hip", 1.6, 2.2 } }
		for side, row in touch or {} do
			all[side] = row
		end
		Jobs.TOUCH[name] = all
	end

	-- Garden: deep down, both hands around the leaves, and out with it, up over her head.
	job("garden", "smile", {
		{
			0,
			with(STAND, {
				S = v(76, 0, -8),
				E = 6,
				H = v(88, 0, 20),
				K = -104,
				w = -38,
				n = 20,
				hand = GRIP,
				face = "effort",
				quick = 32,
				wings = HALF,
				move = function(t: number, add: any)
					add("waist", 2.5 * sin(t * 44))
				end,
			}),
			press = 0.35,
		},
		{
			STROKE,
			with(STAND, {
				S = v(168, 0, 6),
				E = 12,
				K = -6,
				H = v(4, 0, 12),
				A = -18,
				w = 16,
				n = 22,
				high = 0.12,
				hand = GRIP,
				face = "joy",
				quick = 40,
				damp = 0.45,
				wings = OPEN,
			}),
			press = -0.5,
			say = "pop",
		},
		{
			0.95,
			with(STAND, {
				S = v(62, 0, -10),
				E = 78,
				w = 2,
				n = -12,
				hand = GRIP,
				face = "love",
				quick = 18,
				wings = HALF,
			}),
		},
	})

	-- Mill: her arms are the sails.
	local function sails(wide: number): (number, any) -> ()
		return function(t: number, add: any)
			local a = t * 9.5
			add("leftshoulder", wide * sin(a), 0, -wide * cos(a))
			add("rightshoulder", -wide * sin(a), 0, -wide * cos(a))
			add("waist", 0, 0, 9 * sin(a))
			add("neck", 0, 0, -7 * sin(a))
		end
	end
	job("mill", "happy", {
		{
			0,
			with(STAND, {
				S = v(30, 0, 60),
				E = 66,
				w = -6,
				n = 4,
				hand = 0.1,
				face = "squeeze",
				quick = 30,
				wings = HALF,
			}),
			press = 0.2,
		},
		{
			STROKE - 0.12,
			with(STAND, {
				S = v(20, 0, 92),
				E = 0,
				w = 4,
				n = 8,
				hand = 0,
				face = "gale",
				quick = 26,
				wings = OPEN,
				move = sails(58),
			}),
			say = "whirl",
		},
	})

	-- Fetching: the rope sings over her head, flies, and she hauls it in.
	job("fetch", "smirk", {
		{
			0,
			with(LUNGE, {
				rs = v(150, 0, 18),
				re = 44,
				ls = v(48, 0, -34),
				le = 30,
				w = v(6, -20, 0),
				n = v(8, 18, 0),
				hand = { 0.2, GRIP },
				face = "determined",
				quick = 30,
				wings = HALF,
				move = function(t: number, add: any)
					add("rightshoulder", 16 * sin(t * 26), 0, 16 * cos(t * 26))
					add("rightwrist", 26 * sin(t * 26 - 0.7), 0, 26 * cos(t * 26 - 0.7))
				end,
			}),
			say = "whirl",
		},
		{
			STROKE,
			with(LUNGE, {
				rs = v(92, 0, -6),
				re = 0,
				ls = v(-40, 0, -30),
				le = 40,
				w = v(-26, 36, 0),
				n = v(20, -32, 0),
				hand = { FIST, 0 },
				face = "shout",
				quick = 44,
				damp = 0.5,
				wings = OPEN,
			}),
			press = 0.3,
		},
		{
			0.85,
			with(LUNGE, {
				rs = v(46, 0, 26),
				re = 104,
				ls = v(70, 0, 6),
				le = 30,
				w = v(20, -26, 0),
				n = v(-8, 22, 0),
				hand = GRIP,
				face = "effort",
				quick = 26,
				wings = HALF,
				move = function(t: number, add: any)
					local a = sin(t * 13)
					add("rightshoulder", 24 * a)
					add("rightelbow", -26 * a)
					add("leftshoulder", -22 * a)
					add("leftelbow", 30 * a)
					add("waist", 0, 14 * a)
				end,
			}),
		},
	})

	-- Collector: she takes in everything there is, and holds it, cheeks full.
	job("collector", "smug", {
		{
			0,
			with(STAND, {
				S = v(56, 0, 88),
				E = 4,
				w = 16,
				n = 18,
				hand = 0,
				face = "o",
				quick = 32,
				wings = OPEN,
			}),
			press = -0.2,
		},
		{
			STROKE,
			with(STAND, {
				S = v(66, 0, -22),
				E = 82,
				W = v(10),
				w = -20,
				n = 4,
				hand = 0.4,
				face = "squeeze",
				quick = 30,
				damp = 0.5,
				wings = HALF,
				move = function(t: number, add: any)
					add("waist", 0, 5 * sin(t * 21))
				end,
			}),
			press = 0.3,
			say = "hug",
		},
	})

	-- Post: a stamp, thump, and off it flies; she looks after it.
	job("post", "wink", {
		{
			0,
			with(STAND, {
				rs = v(118, 0, 18),
				re = 66,
				ls = v(58, 0, 4),
				le = 30,
				lw = v(-50),
				w = v(4, -14, 0),
				n = v(-10, 10, 0),
				hand = { 0, FIST },
				face = "tease",
				quick = 32,
				wings = HALF,
			}),
		},
		{
			STROKE - 0.08,
			with(STAND, {
				rs = v(58, 0, -14),
				re = 34,
				ls = v(58, 0, 6),
				le = 30,
				lw = v(-50),
				w = v(-22, 14, 0),
				n = v(4, -8, 0),
				hand = { 0, FIST },
				face = "squeeze",
				quick = 48,
				damp = 0.45,
				wings = HALF,
			}),
			press = 0.3,
			say = "drum",
		},
		{
			0.75,
			with(STAND, {
				ls = v(148, 0, -26),
				le = 4,
				rs = v(20, 0, 30),
				re = 60,
				w = v(14, 16, 0),
				n = v(30, 0, 0),
				A = -16,
				hand = { 0, 0.3 },
				face = "happy",
				quick = 24,
				wings = OPEN,
			}),
		},
	})

	-- Oven: she blows into the fire, all cheeks, jumps back from it and wipes her brow.
	job("oven", "smile", {
		{
			0,
			with(LUNGE, {
				S = v(-24, 0, 34),
				E = 40,
				w = -34,
				n = 34,
				hand = 0.2,
				face = "kiss",
				quick = 30,
				wings = HALF,
				move = function(t: number, add: any)
					add("neck", 5 * sin(t * 30))
				end,
			}),
			say = "whirl",
		},
		{
			STROKE,
			with(STAND, {
				S = v(84, 0, 40),
				E = 44,
				W = v(-60),
				w = 22,
				n = -6,
				hand = 0,
				face = "surprised",
				quick = 44,
				damp = 0.45,
				wings = OPEN,
			}),
			press = -0.4,
		},
		{
			0.9,
			with(STAND, {
				rs = v(96, 0, 14),
				re = 110,
				ls = v(-14, 0, -40),
				le = 84,
				w = 6,
				n = v(8, 0, -6),
				hand = { FIST, 0.2 },
				face = "gale",
				quick = 20,
				wings = HALF,
			}),
			say = "wash",
		},
	}, { right = { "brow", 0.95, 1.5 }, left = { "hip", 0.95, 2.2 } })

	-- Press: both fists from the very top, and it shakes her through.
	job("press", "power", {
		{
			0,
			with(STAND, {
				S = v(176, 0, 2),
				E = 30,
				w = 20,
				n = 4,
				A = -22,
				K = -4,
				H = v(2, 0, 14),
				hand = FIST,
				face = "effort",
				quick = 30,
				wings = OPEN,
			}),
			press = -0.3,
		},
		{
			STROKE + 0.1, -- the stamp of the place falls just then
			with(STAND, {
				S = v(44, 0, -8),
				E = 6,
				H = v(72, 0, 18),
				K = -92,
				w = -36,
				n = 26,
				hand = FIST,
				face = "power",
				quick = 52,
				damp = 0.42,
				wings = HALF,
			}),
			press = 0.7,
			say = "stomp",
		},
		{
			0.95,
			with(STAND, {
				S = v(24, 0, 34),
				E = 58,
				w = 4,
				n = 0,
				hand = 0.2,
				face = "dizzy",
				quick = 22,
				wings = HALF,
				move = function(t: number, add: any)
					local a = max(0, 1 - t * 1.8) * sin(t * 46)
					add("leftshoulder", 0, 0, 12 * a)
					add("rightshoulder", 0, 0, 12 * a)
					add("neck", 0, 0, 7 * a)
				end,
			}),
			say = "wobble",
		},
	})

	-- Dye: a paddle taller than she is, round and round, her hips go along.
	job("dye", "sparkle", {
		{
			0,
			with(STAND, {
				S = v(62, 0, -14),
				E = 40,
				w = -12,
				n = -6,
				hand = GRIP,
				face = "tease",
				quick = 26,
				wings = HALF,
				move = function(t: number, add: any)
					local a = t * 8.5
					local x, z = cos(a), sin(a)
					add("leftshoulder", 16 * z, 0, 22 * x)
					add("rightshoulder", 16 * z, 0, 22 * x)
					add("leftelbow", -26 * z)
					add("rightelbow", -26 * z)
					add("waist", 7 * z, 0, -8 * x)
					add("neck", 0, 0, 8 * x)
				end,
			}),
			press = 0.15,
			say = "wash",
		},
	})

	-- Rain: down it comes from her fingers; then she holds out a hand and looks up whether it does.
	job("rain", "happy", {
		{
			0,
			with(STAND, {
				S = v(168, 0, 14),
				E = 22,
				W = v(-60),
				w = 10,
				n = 24,
				A = -16,
				hand = 0.1,
				face = "o",
				quick = 30,
				wings = OPEN,
			}),
			press = -0.2,
		},
		{
			STROKE - 0.05,
			with(STAND, {
				S = v(56, 0, 22),
				E = 30,
				W = v(48),
				w = -12,
				n = 6,
				H = v(34, 0, 14),
				K = -48,
				hand = 0.15,
				face = "smile",
				quick = 9,
				wings = HALF,
				move = function(t: number, add: any)
					local a = sin(t * 34)
					add("leftwrist", 22 * a)
					add("rightwrist", -22 * a)
					add("leftelbow", 6 * a)
					add("rightelbow", -6 * a)
				end,
			}),
			say = "wash",
		},
		{
			1.05,
			with(STAND, {
				rs = v(66, 0, 26),
				re = 34,
				rw = v(-64),
				ls = v(-10, 0, -24),
				le = 30,
				w = v(6, -10, 0),
				n = v(34, -8, 6),
				hand = 0,
				face = "surprised",
				quick = 20,
				wings = HALF,
			}),
		},
	})

	-- Dynamo: a crank with both hands, with all of her, faster and faster; her hair knows what comes out of it.
	job("dynamo", "sparkle", {
		{
			0,
			with(LUNGE, {
				S = v(60, 0, -12),
				E = 46,
				w = v(-14, 14, 0),
				n = v(8, -12, 0),
				hand = FIST,
				face = "effort",
				quick = 28,
				wings = HALF,
				move = function(t: number, add: any)
					local a = t * (8 + 7 * t)
					local up, out = cos(a), sin(a)
					add("leftshoulder", 34 * up)
					add("rightshoulder", 34 * up)
					add("leftelbow", -34 * out)
					add("rightelbow", -34 * out)
					add("waist", 11 * up)
					add("neck", -6 * up)
				end,
			}),
			say = "tick",
		},
		{
			1.12,
			with(STAND, {
				S = v(30, 0, 66),
				E = 30,
				W = v(0, 0, 20),
				w = 8,
				n = 10,
				A = -20,
				hand = 0,
				face = "sparkle",
				quick = 46,
				damp = 0.35,
				wings = OPEN,
				move = function(t: number, add: any)
					local a = sin(t * 60) * max(0, 1 - t * 2)
					add("leftshoulder", 0, 0, 7 * a)
					add("rightshoulder", 0, 0, 7 * a)
				end,
			}),
			press = -0.4,
			say = "aha",
		},
	})

	-- Copier: once like this, once the other way round: she is her own mirror.
	local function twin(side: number): any
		local a, b = if side > 0 then "r" else "l", if side > 0 then "l" else "r"
		return with(STAND, {
			[a .. "s"] = v(150, 0, 34 * side),
			[a .. "e"] = 24,
			[b .. "s"] = v(-16, 0, -44 * side),
			[b .. "e"] = 92,
			[a .. "h"] = v(4, 0, 22 * side),
			[a .. "k"] = -4,
			[b .. "h"] = v(30, 0, -10 * side),
			[b .. "k"] = -52,
			w = v(4, -12 * side, 10 * side),
			n = v(6, 10 * side, -14 * side),
			hand = if side > 0 then { FIST, 0 } else { 0, FIST },
			face = if side > 0 then "wink" else "tease",
			quick = 46,
			damp = 0.5,
			wings = OPEN,
		})
	end
	job("copier", "laugh", {
		{ 0.02, twin(1), press = 0.2, say = "tick" },
		{ 0.5, twin(-1), press = 0.2, say = "tick" },
		{ 0.95, twin(1), press = 0.2, say = "tick" },
	})

	-- Tower: both hands before her mouth, a deep breath, and all the land hears it; then she listens who answers.
	job("tower", "happy", {
		{
			0,
			with(STAND, {
				S = v(88, 0, 24),
				E = 96,
				w = 18,
				n = 10,
				hand = 0.35,
				face = "o",
				quick = 32,
				wings = HALF,
			}),
			press = -0.25,
		},
		{
			STROKE - 0.05,
			with(LUNGE, {
				S = v(92, 0, 20),
				E = 92,
				w = -20,
				n = 26,
				hand = 0.35,
				face = "shout",
				quick = 40,
				damp = 0.5,
				wings = OPEN,
				move = function(t: number, add: any)
					add("neck", 1.6 * sin(t * 40))
				end,
			}),
			press = 0.35,
			say = "call",
		},
		{
			1,
			with(STAND, {
				rs = v(80, 0, 40),
				re = 120,
				ls = v(20, 0, -40),
				le = 30,
				w = v(-6, 14, 8),
				n = v(2, 22, 14),
				hand = { 0, 0.1 },
				face = "surprised",
				quick = 24,
				wings = HALF,
			}),
		},
	}, { right = { "ear", 1.05, 1.5 } })

	return Jobs
end
