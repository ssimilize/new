--!native
--[[
	Up Periscope: her hair is one pipe, straight up from the crown and round the corner, with a glass at its end. It looks left, it looks
	right, it sees something and looks again. When she has bumped into something it goes under, and only the glass peeps out of her hair until the
	sea is calm. From afar: the only head with a corner in it.
]]
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tail = require(Build.Tail)
local Tone = require(Build.Tone)
local V = Vector3.new
local rad, sin, clamp = math.rad, math.sin, math.clamp

local OWN = 0x3E7C74 -- the hair it was drawn in
local ROOT, TOP = V(0, 0.86, 0.14), V(0, 2.62, 0.1)

-- Where it looks, in degrees to her left: { from this second on, there }.
local ROUND = 11
local LOOKS =
	{ { 0, 0 }, { 2.2, 78 }, { 3.6, 96 }, { 4.4, -64 }, { 5.9, -92 }, { 6.5, -70 }, { 7.3, -92 }, { 8.4, 0 } }

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		glint = Tone.glint(w, OWN),
		line = Tone.line(w, OWN, c.hair, 0x0A2430, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x0E3044, 0.42),
		deep = Tone.mix(w, OWN, c.hair, 0x0E3044, 0.6),
	}, { tipMuch = 0.5 })
end

return {
	id = "periscope",
	slot = "hair",
	name = "Up Periscope",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.18, shade = 0.1 },
	cap = { back = -0.5, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local far, Move, Pin = w.far, w.Move, w.Hair.pin
		local head = w.M.head
		Slick.put(w, hair, {
			lift = 0.13,
			knots = { { 180, 80 } },
			lit = Tone.glint(w, OWN),
			many = 30,
			both = true,
			from = {
				{ 24, 56 },
				{ 60, 24 },
				{ 80, 4 },
				{ 104, -4 },
				{ 124, -24 },
				{ 150, -36 },
				{ 180, -40 },
			},
		})
		local chain = w:Chain({
			name = "pipe",
			kind = "own",
			above = "neck",
			points = { head + ROOT, head + V(0, 1.7, 0.14), head + TOP, head + TOP + V(0, 0.06, -0.86) },
			move = function(i, s)
				local own, dt = s.own, s.dt
				if i == 1 then
					local fright = s.event == "bump" and s.since < 2.6
					local down =
						Move.spring(own, "down", if fright then 1 else 0, if fright then 16 else 5, 0.3, dt)
					local x = Move.spring(own, "x", clamp(s.jolt.X * 0.05, -9, 9), 9, 0.14, dt)
					local z = Move.spring(own, "z", clamp(s.jolt.Z * 0.05, -9, 9), 9, 0.14, dt)
					return CFrame.new(0, -1.5 * clamp(down, 0, 1.05), 0) * CFrame.Angles(rad(z), 0, rad(-x))
				elseif i == 2 then
					-- On her toes, when there is something to see; and a little breath all the time.
					local joy = (s.event == "star" or s.event == "gift" or s.event == "cheer")
						and s.since < 2.4
					local up = Move.spring(own, "up", if joy then 0.34 else 0, 9, 0.24, dt)
					return CFrame.new(0, up + 0.012 * sin(s.time * 1.9), 0)
				end
				local t, goal = s.time % ROUND, 0
				for _, one in LOOKS do
					if t >= one[1] then
						goal = one[2]
					end
				end
				-- In flight it looks ahead, and only now and then to a side.
				goal *= 1 - 0.6 * s.flat
				local turn = Move.spring(own, "turn", goal, 8, 0.32, dt)
				return CFrame.Angles(0, rad(turn), 0) * CFrame.Angles(rad(3 * sin(s.time * 2.3)), 0, 0)
			end,
		})
		-- ── The pipe: hair in long strands, one bend, wider at its mouth ──
		local first, second, third = Pin(chain, 1), Pin(chain, 2), Pin(chain, 3)
		local lower = w.Bind.mix(first, second, function(_, y)
			return clamp((y - head.Y - 1.35) / 0.5, 0, 1)
		end)
		local bind = w.Bind.mix(lower, third, function(_, y)
			return clamp((y - head.Y - 2.16) / 0.3, 0, 1)
		end)
		Tail.put(w, hair, {
			path = {
				V(0, 0.8, 0.14),
				V(0, 1.2, 0.14),
				V(0, 1.7, 0.14),
				V(0, 2.24, 0.14),
				V(0, 2.56, 0.02),
				V(0, 2.67, -0.26),
				V(0, 2.68, -0.6),
				V(0, 2.68, -0.72),
			},
			wide = { 0.42, 0.33, 0.29, 0.29, 0.31, 0.32, 0.38, 0.36 },
			chain = bind,
			up = V(1, 0, 0),
			flat = 1,
			sides = 14,
			rings = 26,
			strands = 11,
			lit = Tone.glint(w, OWN),
			tipFrom = 0.7,
			tipMuch = 0.8,
		})
		-- ── Two bands, and the glass ──
		local function put(shape: any, place: CFrame, own: any, line: any, finish: string?)
			local o = Small.on(w, CFrame.new(head) * place, own)
			o.line, o.finish, o.far = line, finish or "satin", true
			w:Put(shape, o)
		end
		put(
			Small.ring(w, 0.34, 0.11, 0xF6F2FF, { sides = 14, high = 1.3, around = 6 }),
			CFrame.new(0, 1.16, 0.14),
			first,
			0.026
		)
		local mouth = CFrame.new(0, 2.68, -0.72) * CFrame.Angles(rad(-90), 0, 0)
		put(Small.ring(w, 0.36, 0.11, 0xF6F2FF, { sides = 14, high = 1.3, around = 6 }), mouth, third, 0.026)
		local glass = w.Loft.make({
			{ -0.1, 0.32 },
			{ 0.02, 0.31 },
			{ 0.09, 0.22 },
			{ 0.12, 0.02 },
		}, { sides = if far then 6 else 14, crisp = 80, bottom = false, colour = 0x8FE3F5 })
		if not far then
			-- (After the turn its Y looks ahead: x stays, z is down.)
			w.Cut.split(glass, function(x, _, z)
				return 0.02 - math.abs(x * 0.7 + z * 0.7 - 0.17) * 0.6
			end, 0x4DB4DA)
			w.Cut.split(glass, function(x, _, z)
				return 0.075 - math.sqrt((x + 0.1) ^ 2 + (z + 0.11) ^ 2)
			end, 0xFFFFFF)
		end
		put(glass, mouth, third, false)
	end,
	front = function(w, hair)
		start(w, hair)
		-- A short straight fringe, as they wear it on board.
		Fan.put(w, hair, {
			name = "fringe",
			part = { 0, 78 },
			cuts = { { -82, 0.02 }, { -46, 0.44 }, { -16, 0.5 }, { 14, 0.46 }, { 44, 0.5 }, { 82, 0.02 } },
			tips = {
				{ -68, -0.24, 0, 0.8 },
				{ -31, 0.3, 0, 0.75 },
				{ -1, 0.26, 0, 0.75 },
				{ 29, 0.32, 0, 0.75 },
				{ 67, -0.3, 0, 0.8 },
			},
			lift = 0.18,
			puff = 0.06,
			step = 0.03,
			hug = 0.42,
			close = 0.3,
			across = 7,
			rows = 8,
			lines = 1.2,
			shine = Tone.glint(w, OWN),
			shineAt = 0.62,
			shade = hair.shadeOf,
			dark = 0.22,
		})
	end,
}
