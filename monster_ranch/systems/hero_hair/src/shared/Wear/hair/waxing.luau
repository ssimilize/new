--!native
--[[
	Waxing: short silver hair, and not one end of it hangs down: every tip has turned up. Out of the crown grows a crescent, as large as
	her head, open to her left; its upper horn is so thin that it dissolves into dust. It follows her head late, as everything does up
	there. Page: design/hero/lands/moon.md.
]]
local V = Vector3.new
local Systems = game:GetService("ReplicatedStorage").Systems
local Lunar = require(Systems.HeroWear.Build.Lunar)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Tone = require(Build.Tone)
local Tube = require(Build.Tube)
local Small = require(Build.Small)
local rad, sin, cos, clamp, abs, min, max, atan2, pi =
	math.rad, math.sin, math.cos, math.clamp, math.abs, math.min, math.max, math.atan2, math.pi

local OWN = 0xE6E1FF -- the hair it was drawn in

-- The crescent, from the middle of the head: its own middle, how large, from where to where (degrees, 0 = her right, 90 = up).
local C, R, Z = V(0.16, 1.74, 0.24), 0.86, 0.24
local FROM, TO = -152, 122
local FAT = 0.36
local function on(t: number, more: number?): Vector3
	local a = rad(FROM + (TO - FROM) * t)
	local r = R + (more or 0)
	return V(C.X + cos(a) * r, C.Y + sin(a) * r, Z)
end

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.mix(w, OWN, Tone.under(w, OWN, c.tip, 0.8), 0x1B1A48, 0.45),
		shade = Tone.mix(w, OWN, c.hair, c.tip, 0.42),
		deep = Tone.mix(w, OWN, c.hair, c.tip, 0.7),
		glint = 0xFFFFFF,
		lines = 1,
	}, { tipFrom = 0.62, tipMuch = 0.8, bones = 1 })
end

return {
	id = "waxing",
	slot = "hair",
	name = "Waxing",
	set = "fallsup",
	tier = 5,
	channels = { "hair", "tip" },
	line = { front = 0.7, side = 0.16, shade = 0.1 },
	cap = { back = -0.6, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local c, far, HEAD = w.colours, w.far, w.M.head
		Slick.put(w, hair, {
			lift = 0.12,
			line = Slick.COVER,
			knots = { { 172, 78 } },
			from = {
				{ 64, 20 },
				{ 92, -4 },
				{ 118, -20 },
				{ 146, -32 },
				{ 180, -38 },
				{ 214, -32 },
				{ 242, -20 },
				{ 268, -4 },
				{ 296, 20 },
				{ 24, 58 },
				{ 336, 58 },
			},
			lit = 0xFFFFFF,
		})
		-- What would hang down on anybody else.
		for _, one in
			{
				{ 84, -20, 0.42, 0.46, 0.9 },
				{ 112, -26, 0.46, 0.4, 1 },
				{ 142, -30, 0.44, 0.34, 1.02 },
				{ 176, -32, 0.42, 0.32, 1.06 },
				{ 212, -30, 0.44, 0.34, 1.02 },
				{ 244, -26, 0.46, 0.4, 1 },
				{ 274, -20, 0.42, 0.46, 0.9 },
			}
		do
			Mane.flick(lock, w, {
				turn = one[1],
				high = one[2],
				reach = one[3],
				up = one[4],
				size = one[5],
				lift = 0.13,
				root = 40,
				hold = 0.5,
				stiff = 0.6,
				rings = 9,
			})
		end

		-- ── The crescent ──
		local chain = w:Chain({
			name = "crescent",
			kind = "own",
			above = "neck",
			points = { HEAD + on(0.24), HEAD + on(0.5), HEAD + on(0.78), HEAD + on(1) },
			move = function(i, s)
				local own, dt = s.own, s.dt
				if i > 3 then
					return CFrame.identity
				end
				-- Slow, and each piece a little later than the one below it.
				local quick = 5.6 - i * 0.9
				local x = Act.spring(
					own,
					"x" .. i,
					clamp(s.jolt.X * 0.03 - s.turn * 0.028 + s.air.X * 0.12, -9, 9),
					quick,
					0.3,
					dt
				)
				local z =
					Act.spring(own, "z" .. i, clamp(s.jolt.Z * 0.03 + s.air.Z * 0.24, -6, 13), quick, 0.3, dt)
				local up = Act.spring(own, "u" .. i, clamp(-s.jolt.Y * 0.03, -7, 9), quick, 0.22, dt)
				return CFrame.Angles(
					rad(z + 1.2 * sin(s.time * 0.9 - i)),
					0,
					rad(x + up + 1.6 * sin(s.time * 0.7 - i * 0.8))
				)
			end,
		})
		local path, wide = {}, {}
		for i = 0, 12 do
			local t = i / 12
			path[i + 1] = HEAD + on(t)
			-- (Fat in the middle, two real points: half a circle less half an ellipse.)
			wide[i + 1] = FAT * max(sin(pi * t), 0) ^ 0.85 + 0.012
		end
		local blue = Tone.mix(w, OWN, c.hair, c.tip, 0.9)
		local shade = Tone.mix(w, OWN, c.hair, c.tip, 0.46)
		local line = Tone.mix(w, OWN, Tone.under(w, OWN, c.tip, 0.8), 0x1B1A48, 0.45)
		local moon = Tube.make(w, {
			path = path,
			wide = wide,
			sides = 12,
			rings = 26,
			flat = 0.74,
			up = V(0, 0, 1),
			colour = function(t)
				return if far then (if t > 0.84 then blue else c.hair) else c.hair
			end,
		})
		if not far then
			moon.rules = {
				{
					-- Inside of the arc it lies in its own shade; the edge of it is combed.
					field = function(_, _, _, _, _, _, p, q, h)
						return -q * 0.3 - 0.04 + 0.05 * sin(p * 40 + h * 3)
					end,
					inside = shade,
				},
				{
					-- Its horn turns blue, strand by strand.
					field = function(_, _, _, _, _, _, p, q, h)
						local a = atan2(h, q)
						return (abs(p - 0.44) - 0.375 + 0.045 * sin(a * 6)) * 1.6
					end,
					inside = blue,
				},
				{
					field = function(_, _, _, _, _, _, p, q, h)
						-- Strands: four lines that run from horn to horn, each only a part of the way.
						local a, best = atan2(h, q), -1
						for i, one in
							{
								{ 0.5, 0.12, 0.7 },
								{ 1.7, 0.3, 0.92 },
								{ -0.9, 0.2, 0.86 },
								{ -2.3, 0.1, 0.6 },
								{ 2.9, 0.34, 0.8 },
							}
						do
							local d = abs((a - one[1] - 0.25 * sin(p * 5 + i) + pi) % (2 * pi) - pi)
							best = max(best, min(0.011 - d * FAT * 0.8, p - one[2], one[3] - p))
						end
						return best
					end,
					inside = line,
				},
				{
					field = function(_, _, _, _, _, _, p, q, h)
						local a, best = atan2(h, q), -1
						for _, one in
							{
								{ -0.35, 0.28, 0.62, 0.07 },
								{ 0.2, 0.66, 0.78, 0.045 },
								{ 2.35, 0.36, 0.6, 0.05 },
							}
						do
							local t = clamp((p - one[2]) / (one[3] - one[2]), 0, 1)
							local d = abs((a - one[1] + pi) % (2 * pi) - pi)
							best = max(best, one[4] * sin(pi * t) - d * FAT * 0.8)
						end
						return best
					end,
					inside = 0xFFFFFF,
				},
			}
		end
		w:Put(moon, {
			name = "crescent",
			bind = chain,
			home = "neck",
			finish = hair.finish,
			line = 0.03,
			tones = false,
			thin = false,
			far = true,
		})
		if far then
			return
		end
		-- Dust from its horn: smaller and smaller, and up.
		for i, one in
			{
				{ 0.02, 0.07, 0.062 },
				{ 0.11, 0.15, 0.048 },
				{ 0.06, 0.29, 0.038 },
				{ 0.17, 0.36, 0.028 },
				{ 0.12, 0.49, 0.021 },
			}
		do
			local p = HEAD + on(1) + V(-one[1] - 0.06, one[2], 0.03 * sin(i * 2))
			w:Put(Small.move(w, Lunar.crumb(w, one[3], { seed = i, flat = 1 }), CFrame.new(p)), {
				name = "dust",
				bind = w.Hair.pin(chain, 3),
				home = "neck",
				finish = "matt",
				line = 0.014,
				tones = false,
				thin = false,
			})
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local HEAD = w.M.head
		-- Three broad locks from the parting to her left, each over the next; their ends have turned up. One to her right.
		for _, one in
			{
				{
					{ { 26, 74, 0.05 }, { 4, 54, 0.13 }, { -26, 36, 0.15 }, { -52, 26, 0.17 } },
					V(-1.12, 0.34, -0.5),
					V(-1.3, 0.62, -0.42),
					0.86,
				},
				{
					{ { 28, 70, 0.07 }, { 14, 48, 0.16 }, { -8, 31, 0.17 }, { -32, 27, 0.2 } },
					V(-0.86, 0.5, -0.92),
					V(-1.06, 0.78, -0.94),
					0.84,
				},
				{
					{ { 30, 66, 0.09 }, { 26, 44, 0.18 }, { 12, 29, 0.19 }, { -7, 27, 0.23 } },
					V(-0.36, 0.56, -1.24),
					V(-0.54, 0.82, -1.34),
					0.76,
				},
				{
					{ { 30, 72, 0.05 }, { 42, 50, 0.13 }, { 54, 30, 0.15 }, { 64, 18, 0.18 } },
					V(1.12, 0.22, -0.42),
					V(1.32, 0.52, -0.36),
					0.84,
				},
			}
		do
			local path = table.clone(one[1])
			table.insert(path, HEAD + one[2])
			table.insert(path, HEAD + one[3])
			lock("fringe", Mane.wide("leaf", one[4]), path, { hold = 0.6, rings = 13, stiff = 0.7 })
		end
	end,
}
