--!native
--[[
	Starstorm: she burns with starlight. Painted tongues of flame rise behind her from the feet to above the hair and hug her
	outline, a soft shine stands behind them, light comes from below; under her turn two painted circles against each other,
	one with signs, one with a great star. Three comets circle her, small lightning jumps.
]]
local V = Vector3.new
local sin, cos, rad, clamp = math.sin, math.cos, math.rad, math.clamp

-- Tilted so that they pass low in front of her and high behind: never across the face.
local COMETS = {
	{ far = 1.95, high = 1.7, tilt = -24, lean = 10, quick = 2.9, turn = 0, colour = "glow" },
	{ far = 2.2, high = 1.5, tilt = -20, lean = -16, quick = -2.4, turn = 2, colour = "accent" },
	{ far = 1.75, high = 0.9, tilt = -8, lean = 6, quick = 3.5, turn = 4, colour = "metal" },
}

-- Little signs, as strokes in a square of one: a language of its own.
local SIGNS = {
	{ { { -0.5, -0.9 }, { 0, 0.9 }, { 0.5, -0.9 } }, { { -0.3, -0.2 }, { 0.3, -0.2 } } },
	{ { { 0, -0.9 }, { 0, 0.9 } }, { { -0.6, 0.3 }, { 0, 0.9 }, { 0.6, 0.3 } } },
	{ { { -0.6, 0.8 }, { 0.6, 0.8 }, { -0.6, -0.8 }, { 0.6, -0.8 } } },
	{ { { -0.6, -0.8 }, { -0.6, 0.8 }, { 0.6, 0 }, { -0.6, -0.1 } } },
	{ { { -0.6, 0.8 }, { 0, 0 }, { 0.6, 0.8 } }, { { 0, 0 }, { 0, -0.9 } } },
	{ { { 0, 0.9 }, { 0.6, 0 }, { 0, -0.9 }, { -0.6, 0 }, { 0, 0.9 } } },
	{ { { -0.5, 0.8 }, { -0.5, -0.5 }, { 0.5, 0.5 }, { 0.5, -0.8 } } },
	{ { { 0, 0.9 }, { 0, -0.9 } }, { { -0.6, -0.3 }, { 0.6, 0.3 } } },
}

local function lines(b: any, B: any, points: { { number } }, wide: number)
	for i = 1, #points - 1 do
		local p, q = points[i], points[i + 1]
		b:Fill(B.ribbon({ p, q }, { wide, wide }, 1), 0xFFFFFF)
		b:Fill(B.oval(p[1], p[2], wide / 2, wide / 2), 0xFFFFFF)
		b:Fill(B.oval(q[1], q[2], wide / 2, wide / 2), 0xFFFFFF)
	end
end

local function round(b: any, B: any, r: number, wide: number)
	b:Fill(B.ring(B.oval(0, 0, r, r), wide), 0xFFFFFF)
end

local function near(r: number, at: number, wide: number): number
	local d = (r - at) / wide
	return math.exp(-d * d)
end

-- The outer circle: two rings, eight signs and four stars between them.
local function signs(colour: number, side: number): any
	return {
		side = side,
		tone = colour,
		draw = function(b, B)
			round(b, B, 0.94, 0.034)
			round(b, B, 0.72, 0.02)
			for i = 0, 11 do
				local a = rad(i * 30)
				local s, c = sin(a), cos(a)
				if i % 3 == 0 then
					b:Fill(B.star(s * 0.83, c * 0.83, 0.12, 0.46, 5, -i * 30), 0xFFFFFF)
				else
					for _, stroke in SIGNS[i - i // 3] do
						local points = {}
						for k, p in stroke do
							local x, y = p[1] * 0.058, p[2] * 0.062
							points[k] = { s * (0.83 + y) + c * x, c * (0.83 + y) - s * x }
						end
						lines(b, B, points, 0.02)
					end
				end
				local h = a + rad(15)
				b:Fill(B.oval(sin(h) * 0.83, cos(h) * 0.83, 0.013, 0.013), 0xFFFFFF)
			end
		end,
		soft = function(u, v, much)
			local r = math.sqrt(u * u + v * v)
			return math.max(much, 0.34 * near(r, 0.94, 0.045) + 0.2 * near(r, 0.83, 0.12))
		end,
	}
end

-- The inner one: a five-pointed star drawn in one line, small moons at its points.
local function great(colour: number, side: number): any
	return {
		side = side,
		tone = colour,
		draw = function(b, B)
			round(b, B, 0.93, 0.03)
			round(b, B, 0.86, 0.012)
			local points = {}
			for i = 0, 5 do
				local a = rad(i * 144)
				points[i + 1] = { sin(a) * 0.86, cos(a) * 0.86 }
			end
			lines(b, B, points, 0.028)
			for i = 0, 4 do
				local a = rad(i * 72 + 36)
				local x, y = sin(a) * 0.6, cos(a) * 0.6
				b:Fill(B.ring(B.oval(x, y, 0.09, 0.09), 0.02), 0xFFFFFF)
				b:Fill(B.star(x, y, 0.06, 0.4, 4, 0), 0xFFFFFF)
			end
			round(b, B, 0.3, 0.018)
		end,
		soft = function(u, v, much)
			local r = math.sqrt(u * u + v * v)
			local fill = 0.3 * clamp((0.95 - r) / 0.1, 0, 1) * (0.35 + 0.65 * r * r)
			return math.max(much, fill + 0.34 * near(r, 0.93, 0.045))
		end,
	}
end

-- One tongue of flame: white at the heart, then the glow, then the accent; its edge melts, its foot is not there.
local function tongue(c: any, mix: any, turn: number): any
	-- From the glow to the accent over a violet of their own: straight across it would be grey.
	local low, high = mix(c.glow, 0xFFFFFF, 0.5), c.accent
	local middle = mix(mix(c.glow, c.accent, 0.45), 0x6E4BFF, 0.62)
	local function split(value: number): (number, number, number)
		return value // 65536, value // 256 % 256, value % 256
	end
	local ar, ag, ab = split(low)
	local br, bg, bb = split(middle)
	local cr, cg, cb = split(high)
	return {
		side = 96,
		draw = function(b, B)
			for i, one in { { 1, 0x5C5C5C }, { 0.88, 0xB4B4B4 }, { 0.74, 0xFFFFFF } } do
				local k = one[1]
				local path = {}
				for n, p in
					{
						{ -0.3, -0.95 },
						{ -0.56, -0.45 },
						{ -0.4, 0.0 },
						{ -0.42, 0.34 },
						{ -0.12, 0.56 },
						{ 0.06, 0.97 },
						{ 0.2, 0.5 },
						{ 0.42, 0.26 },
						{ 0.36, -0.1 },
						{ 0.56, -0.5 },
						{ 0.3, -0.95 },
					}
				do
					path[n] = { p[1] * 1.55 * k * turn, (p[2] + 0.55) * (0.72 + 0.28 * k) - 0.55 }
				end
				b:Fill(B.smooth(path, true, 6), one[2])
				_ = i
			end
		end,
		tone = function(_, v, much)
			-- The heart is lighter than the edge at the same height.
			local t = clamp((v + 0.75) / 1.5 + 0.22 * (1 - much), 0, 1) * 2
			if t < 1 then
				return ar + (br - ar) * t, ag + (bg - ag) * t, ab + (bb - ab) * t
			end
			t -= 1
			return br + (cr - br) * t, bg + (cg - bg) * t, bb + (cb - bb) * t
		end,
		soft = function(_, v, much)
			local foot = clamp((v + 0.98) / 0.6, 0, 1)
			return much * foot * foot * (3 - 2 * foot)
		end,
	}
end

return {
	id = "starstorm",
	slot = "aura",
	name = "Starstorm",
	set = "stormstar",
	tier = 4,
	channels = { "glow", "accent", "metal" },
	budget = { particles = 95, parts = 12, lights = 1 },
	start = function(kit)
		local c, own = kit.colours, kit.own
		local state: any = { comets = {}, bolts = {}, next = 0.2, shown = 0 }
		local mix = kit.mix
		local side = if own then 256 else 128
		state.outer = kit:Floor(kit:Picture("starstorm.signs" .. side, signs(c.metal, side)), 5.6)
		state.inner = kit:Floor(kit:Picture("starstorm.great" .. side, great(c.glow, side)), 4.15)
		state.outerSize, state.innerSize = state.outer.Size, state.inner.Size
		for i, row in COMETS do
			local part = kit:Mesh("starstorm.comet" .. i, function(w)
				local star = w.Loft.star(0.17, 0.5, 0.12, c[row.colour])
				w:Put(
					w.Shape.new():Add(star, CFrame.Angles(rad(90), 0, 0)),
					{ finish = "glow", bind = "root" }
				)
			end)
			kit:Trail(part, { width = 0.26, life = 0.45, colour = c[row.colour], tip = c.accent })
			state.comets[i] = { part = part, row = row, size = part.Size }
		end
		for i = 1, if own then 4 else 2 do
			local part = kit:Mesh("starstorm.bolt" .. i, function(w)
				local points, at = {}, 0
				for k = 0, 6 do
					at = ((k * 7 + i * 3) % 5 - 2) * 0.13
					points[k + 1] = V(at, k * 0.2 - 0.6, ((k * 5 + i) % 3 - 1) * 0.09)
				end
				w:Put(w.Lock.zig(points, 0.1, c.glow), { finish = "glow", bind = "root" })
			end)
			state.bolts[i] = { part = part, size = part.Size, ends = 0 }
		end
		state.foot, state.body, state.low = kit:Point(), kit:Point(), kit:Point()
		state.back = kit:Point()
		state.foot.Size, state.body.Size = V(3.2, 0.2, 3.2), V(3.3, 3.2, 0.6)
		local function flame(key: string, turn: number, more: any): any
			local row = {
				picture = kit:Picture("starstorm.tongue" .. key, tongue(c, mix, turn)),
				colour = 0xFFFFFF,
				from = "up",
				spread = 5,
				upright = true,
				glow = 0.25,
				bright = 1.1,
				stretch = { { 0, 0.2 }, { 0.5, 0.65 }, { 1, 1.2 } },
				see = { { 0, 1 }, { 0.14, 0 }, { 0.6, 0.1 }, { 1, 1 } },
				gravity = -4,
			}
			for name, value in more do
				row[name] = value
			end
			return kit:Spray(state.body, row)
		end
		state.sprays = {
			-- The shine behind her: always one or two of them, one melts into the next.
			kit:Spray(state.back, {
				sprite = "glow",
				rate = 1.6,
				life = { 1.5, 1.5 },
				size = { { 0, 6.8 }, { 1, 7.4 } },
				stretch = 0.12,
				see = { { 0, 1 }, { 0.4, 0.5 }, { 0.6, 0.5 }, { 1, 1 } },
				colour = c.glow,
				ride = true,
				behind = 2.6,
				glow = 0.9,
			}),
			flame("a", 1, {
				rate = 26,
				life = { 0.6, 0.95 },
				speed = { 3, 5 },
				size = { { 0, 1.8 }, { 0.4, 3 }, { 1, 1.2 } },
				behind = 1.6,
			}),
			flame("b", -1, {
				rate = 24,
				life = { 0.5, 0.8 },
				speed = { 4, 6.5 },
				size = { { 0, 1.2 }, { 0.4, 2.2 }, { 1, 0.6 } },
				behind = 1.3,
			}),
			-- Thin streaks that shoot up, dust that is blown from the ground, stars that rise.
			kit:Spray(state.body, {
				sprite = "streak",
				rate = 9,
				life = { 0.35, 0.6 },
				speed = { 11, 17 },
				size = { { 0, 0.6 }, { 0.5, 1.3 }, { 1, 0.3 } },
				colour = { 0xFFFFFF, c.glow },
				from = "up",
				spread = 3,
				aim = true,
				behind = 1.4,
				glow = 0.8,
			}),
			kit:Spray(state.foot, {
				sprite = "smoke",
				rate = 7,
				life = { 0.6, 1 },
				speed = { 1, 2.6 },
				size = { { 0, 0.3 }, { 1, 1.3 } },
				see = { { 0, 1 }, { 0.2, 0.5 }, { 1, 1 } },
				colour = { mix(c.glow, 0xFFFFFF, 0.6), 0xFFFFFF },
				from = "ring",
				turn = 40,
				glow = 0.4,
			}),
			kit:Spray(state.foot, {
				sprite = "star",
				rate = 9,
				life = { 0.8, 1.4 },
				speed = { 2.5, 5.5 },
				size = { { 0, 0 }, { 0.2, 0.4 }, { 1, 0 } },
				colour = { c.metal, c.accent },
				from = "up",
				spread = 8,
				gravity = -3,
				turn = 160,
				behind = 0.6,
			}),
		}
		state.crack = kit:Spray(state.body, {
			sprite = "spark",
			n = 5,
			life = { 0.12, 0.3 },
			speed = { 4, 12 },
			size = { { 0, 0.6 }, { 1, 0 } },
			colour = c.glow,
			glow = 1,
			behind = 0.6,
		})
		-- From below and in front: that is what makes the face glow.
		state.light = kit:Light(state.low, { range = 9, strength = 0, colour = mix(c.glow, 0xFFFFFF, 0.35) })
		return state
	end,
	step = function(state, dt)
		local kit = state.kit
		local hero, t, much = kit.hero, kit.time, kit.strength
		local feet, middle = hero:Feet(), hero:Middle()
		-- It opens when it is turned up and closes when it is turned off.
		state.shown += ((if much > 0.04 then 1 else 0) - state.shown) * (1 - math.exp(-dt * 7))
		local shown = state.shown
		local low = CFrame.new(feet.Position)
		local away = CFrame.new(0, -500, 0)
		local beat = 1 + 0.02 * sin(t * 6)
		if shown > 0.02 then
			-- A little larger than it stays, for a moment: it lands.
			local wide = (shown + 0.22 * sin(math.pi * shown)) * beat
			kit:Put(
				state.outer,
				low * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, -t * 0.4, 0),
				state.outerSize * V(wide, 1, wide)
			)
			kit:Put(
				state.inner,
				low * CFrame.new(0, 0.09, 0) * CFrame.Angles(0, t * 0.75, 0),
				state.innerSize * V(wide, 1, wide)
			)
		else
			kit:Put(state.outer, away)
			kit:Put(state.inner, away)
		end
		kit:Put(state.foot, low * CFrame.new(0, 0.5, 0))
		kit:Put(state.body, CFrame.new((feet * CFrame.new(0, 2.2, 0.25)).Position) * feet.Rotation)
		kit:Put(state.back, feet * CFrame.new(0, 3.7, 0))
		kit:Put(state.low, feet * CFrame.new(0, 0.7, -1.7))
		for _, spray in state.sprays do
			spray:Rate(much)
		end
		for _, one in state.comets do
			local row = one.row
			if shown < 0.1 then
				kit:Put(one.part, away)
				continue
			end
			local a = t * row.quick * (0.8 + 0.2 * much) + row.turn
			local place = CFrame.new(middle.Position + V(0, row.high - 2.1, 0))
				* feet.Rotation
				* CFrame.Angles(rad(row.tilt), 0, rad(row.lean))
			local at = place * V(cos(a) * row.far * shown, 0.12 * sin(a * 2), sin(a) * row.far * shown)
			kit:Put(one.part, kit:Facing(at) * CFrame.Angles(0, 0, t * 5), one.size * shown)
		end
		-- Lightning: here and gone.
		state.next -= dt
		for i, one in state.bolts do
			if one.ends > 0 then
				one.ends -= dt
				if one.ends <= 0 then
					kit:Put(one.part, away)
				end
			elseif state.next <= 0 and much > 0.3 then
				state.next = (0.2 + 0.35 * ((t * 7.3) % 1)) / much
				one.ends = 0.09
				local a = (t * 37.7) % 6.28
				local where = middle.Position + V(cos(a) * 1.25, ((t * 3.1) % 1) * 1.8 - 1.7, sin(a) * 1.25)
				kit:Put(
					one.part,
					CFrame.new(where) * CFrame.Angles(a, a * 2.3, i),
					one.size * (0.7 + 0.5 * ((t * 5.7) % 1))
				)
				if kit.own then
					state.crack:Burst(3)
				end
			end
		end
		state.light.Brightness = (0.95 + 0.25 * sin(t * 9) * sin(t * 5.3)) * much * shown
	end,
}
