--!native
--[[
	Do Not Lick: soft serve. All her hair goes round her head once and once more and comes together in a tip that has fallen over to one side,
	as it does when somebody lets go of the lever too late. The higher a round, the more it sways; when she lands it sinks into itself and gets
	up again. Everybody asks, and the answer is the name.
]]
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Tail = require(Build.Tail)
local Tone = require(Build.Tone)
local V = Vector3.new
local rad, sin, cos, clamp = math.rad, math.sin, math.cos, math.clamp

local OWN = 0xF4D9B8 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		glint = Tone.glint(w, OWN),
		line = Tone.line(w, OWN, c.hair, 0x7A3F3A, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0xD99A7E, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0xB8705E, 0.6),
	}, { tipMuch = 0.5 })
end

return {
	id = "donotlick",
	slot = "hair",
	name = "Do Not Lick",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.18, shade = 0.1 },
	cap = { back = -0.5, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local Move, Pin = w.Move, w.Hair.pin
		local head = w.M.head
		Slick.put(w, hair, {
			lift = 0.1,
			knots = { { 180, 80 } },
			lit = Tone.glint(w, OWN),
			many = 22,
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
			name = "swirl",
			kind = "own",
			above = "neck",
			points = {
				head + V(0, 0.6, 0.12),
				head + V(0, 1.2, 0.13),
				head + V(0, 1.75, 0.14),
				head + V(0, 2.25, 0.14),
				head + V(0.3, 2.8, 0.14),
			},
			move = function(i, s)
				local own, dt = s.own, s.dt
				local x = Move.spring(
					own,
					"x" .. i,
					clamp(s.jolt.X * 0.045 - s.turn * 0.02 + s.air.X * 0.4, -8, 8) * (0.6 + 0.3 * i),
					10 - i,
					0.1,
					dt
				)
				local z = Move.spring(
					own,
					"z" .. i,
					clamp(s.jolt.Z * 0.045 + s.air.Z * 0.45, -7, 9) * (0.6 + 0.3 * i),
					10 - i,
					0.1,
					dt
				)
				-- It sinks into itself, each round a little later than the one below.
				local y = Move.spring(own, "y" .. i, clamp(s.jolt.Y * -0.0016, -0.13, 0.08), 12 - i, 0.09, dt)
				return CFrame.new(0, y, 0)
					* CFrame.Angles(
						rad(z + 1.2 * sin(s.time * 1.3 - i * 0.7)),
						0,
						rad(-x + 1.2 * cos(s.time * 1.1 - i * 0.7))
					)
			end,
		})
		local pins = { Pin(chain, 1), Pin(chain, 2), Pin(chain, 3), Pin(chain, 4) }
		local bind: any = pins[1]
		for i = 2, 4 do
			local low = 0.55 * i - 0.12
			bind = w.Bind.mix(bind, pins[i], function(_, y)
				return clamp((y - head.Y - low) / 0.45, 0, 1)
			end)
		end
		-- ── One thick strand, three times round and up ──
		local path, wide = {}, {}
		local steps = 26
		for k = 0, steps do
			local t = k / steps
			local a = rad(200 + 360 * 3.1 * t)
			local r = 0.98 * (1 - t) ^ 0.82 + 0.02
			local up = 0.56 + 1.72 * t ^ 0.92
			path[k + 1] = V(sin(a) * r, up, 0.14 - cos(a) * r)
			wide[k + 1] = 0.36 * (1 - t) ^ 0.55 + 0.13
		end
		-- The tip has fallen over.
		for _, p in
			{
				{ 0.02, 2.46, 0.14, 0.15 },
				{ 0.16, 2.66, 0.14, 0.12 },
				{ 0.38, 2.68, 0.14, 0.07 },
				{ 0.48, 2.54, 0.14, 0.015 },
			}
		do
			table.insert(path, V(p[1], p[2], p[3]))
			table.insert(wide, p[4])
		end
		Tail.put(w, hair, {
			path = path,
			wide = wide,
			chain = bind,
			up = V(0, 1, 0),
			flat = 0.92,
			sides = 10,
			rings = if w.far then 66 else 78,
			strands = 5,
			lit = Tone.glint(w, OWN),
			tipFrom = 0.55,
			tipMuch = 0.8,
		})
	end,
	front = function(w, hair)
		start(w, hair)
		-- What ran down in front.
		Fan.put(w, hair, {
			name = "fringe",
			part = { 8, 82 },
			cuts = { { -84, 0.04 }, { -46, 0.5 }, { -18, 0.64 }, { 10, 0.56 }, { 40, 0.6 }, { 84, 0.04 } },
			tips = {
				{ -66, -0.22, 0, 0.45 },
				{ -31, 0.3, 0, 0.45 },
				{ -4, 0.42, 0, 0.45 },
				{ 25, 0.24, 0, 0.45 },
				{ 64, -0.3, 0, 0.45 },
			},
			lift = 0.2,
			puff = 0.1,
			step = 0.03,
			hug = 0.4,
			close = 0.3,
			across = 8,
			rows = 8,
			lines = 0.8,
			shine = Tone.glint(w, OWN),
			shineAt = 0.62,
			shade = hair.shadeOf,
			dark = 0.22,
		})
	end,
}
