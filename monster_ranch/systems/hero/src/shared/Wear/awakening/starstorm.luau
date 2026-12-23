--!native
--[[
	Starstorm, the awakening of the storm fighter: a night full of stars closes around her, she opens eyes of light, the stars
	come down into her, and she breaks out into the day with hair of pale gold, a crown of stars and wings of light. The
	night is a painted room around her, not a dark world: she stands in full light the whole time.

	rows: seconds, what happens. `s` is the show: s.hero, s.stage, s.kit (Core/Hero/Kit), s.aura, s:Camera(name).
]]
local V = Vector3.new
local sin, cos, rad = math.sin, math.cos, math.rad
local FAR = 13 -- the night is so wide; every camera of the show stands inside

return {
	id = "starstorm",
	slot = "awakening",
	name = "STARSTORM",
	set = "stormstar",
	tier = 5,
	channels = { "glow" },
	aura = "aura/starstorm",
	budget = { particles = 150, parts = 30, lights = 1 },
	seconds = 7.4,
	-- What she wears from the white second on.
	awake = function(look, mix)
		local new = table.clone(look)
		local c = table.clone(look.colours)
		-- Warm against every sky: pale gold that burns out in the accent, with a dark violet line.
		c.hair, c.tip = mix(c.metal, 0xFFFFFF, 0.12), mix(c.accent, c.metal, 0.12)
		c.main = mix(c.main, 0xFFFFFF, 0.6)
		c.ink = mix(mix(c.accent, 0x2A1580, 0.8), 0x100A30, 0.35)
		new.colours, new.awake = c, true
		new.face = table.clone(look.face or {})
		new.face.brow = mix(c.metal, 0x7A3A20, 0.55)
		new.pieces = table.clone(look.pieces)
		table.insert(new.pieces, "halo/starcrown")
		return new
	end,
	start = function(kit)
		local c = kit.colours
		local mix = kit.mix
		local state: any = { stars = {} }
		-- The night: a dome one sees only from inside, with a floor, rays that stand on the horizon and stars.
		if kit.own then
			state.night = kit:Mesh("awake.night", function(w)
				local shape = w.Shape.new()
				local owner = shape:Part("ball")
				local rim = mix(mix(c.accent, 0x6A2BE8, 0.6), 0x120A38, 0.3)
				local RISE = {
					{ 0, rim },
					{ 7, rim },
					{ 18, mix(rim, 0x1A0F55, 0.55) },
					{ 38, 0x170E4C },
					{ 66, 0x0E0934 },
					{ 90, 0x0A0628 },
				}
				local function on(turn: number, up: number, far: number): Vector3
					local a, e = rad(turn), rad(up)
					return V(sin(a) * cos(e), sin(e), -cos(a) * cos(e)) * far
				end
				local function face(
					p: Vector3,
					q: Vector3,
					o: Vector3,
					one: number,
					two: number,
					three: number
				)
					local n = #shape.c
					shape:Triangle(
						shape:Vertex(p.X, p.Y, p.Z),
						shape:Vertex(q.X, q.Y, q.Z),
						shape:Vertex(o.X, o.Y, o.Z),
						one,
						-1,
						owner
					)
					shape.c[n + 1], shape.c[n + 2], shape.c[n + 3] = one, two, three
				end
				for i = 0, 27 do
					local a, b = i * 360 / 28, (i + 1) * 360 / 28
					for k = 1, #RISE - 1 do
						local low, high = RISE[k], RISE[k + 1]
						local p, q = on(a, low[1], FAR), on(b, low[1], FAR)
						local o, u = on(b, high[1], FAR), on(a, high[1], FAR)
						face(p, q, o, low[2], low[2], high[2])
						if k < #RISE - 1 then
							face(p, o, u, low[2], high[2], high[2])
						end
					end
					-- The floor: a pool of light under her that runs out into the horizon.
					local FLOOR = {
						{ 0, mix(rim, 0xFFFFFF, 0.16) },
						{ 3.4, mix(rim, 0x2A1A80, 0.35) },
						{ 7.5, 0x1B1156 },
						{ FAR, rim },
					}
					for k = 1, #FLOOR - 1 do
						local low, high = FLOOR[k], FLOOR[k + 1]
						local up = V(0, 0.03, 0)
						local p, q = on(a, 0, low[1]) + up, on(b, 0, low[1]) + up
						local o, u = on(b, 0, high[1]) + up, on(a, 0, high[1]) + up
						face(u, p, o, high[2], low[2], high[2])
						if k > 1 then
							face(o, p, q, high[2], low[2], low[2])
						end
					end
				end
				-- Rays: tall blades of light on the horizon, every one its own height.
				for i = 0, 23 do
					local a = i * 15 + (i * 7 % 5) * 1.6
					local wide, tall = 1.1 + (i * 5 % 4) * 0.9, 26 + (i * 11 % 7) * 6
					local lit = mix(rim, if i % 3 == 0 then c.glow else c.accent, 0.34)
					face(
						on(a - wide, 1, FAR - 0.3),
						on(a + wide, 1, FAR - 0.3),
						on(a, tall, FAR - 0.3),
						lit,
						lit,
						0x1A1050
					)
				end
				-- Stars with four points, each one a little turned.
				for i = 1, 64 do
					local turn, up = (i * 137.5) % 360, 14 + ((i * 53) % 71)
					local middle = on(turn, up, FAR - 0.5)
					local out = middle.Unit
					local side = out:Cross(Vector3.yAxis).Unit
					local tall = side:Cross(out)
					local size = 0.1 + 0.26 * ((i * 29 % 17) / 17) ^ 2
					local tone = ({ 0xFFFFFF, mix(c.glow, 0xFFFFFF, 0.4), mix(c.metal, 0xFFFFFF, 0.3) })[i % 3 + 1]
					local points = {}
					for k = 0, 7 do
						local r = if k % 2 == 0 then size * (if k % 4 == 0 then 1.5 else 1) else size * 0.24
						points[k] = middle + side * (sin(rad(k * 45)) * r) + tall * (cos(rad(k * 45)) * r)
					end
					for k = 0, 7 do
						face(middle, points[(k + 1) % 8], points[k], tone, tone, tone)
					end
				end
				shape:Touch()
				w:Put(shape, { finish = "night", bind = "root", thin = false })
			end)
			state.night.Transparency = 1
		end
		for i = 1, 14 do
			local part = kit:Mesh("awake.star" .. i % 3, function(w)
				local star = w.Loft.star(
					({ 0.34, 0.24, 0.42 })[i % 3 + 1],
					0.48,
					0.16,
					({ c.glow, c.metal, c.accent })[i % 3 + 1]
				)
				w:Put(
					w.Shape.new():Add(star, CFrame.Angles(rad(90), 0, 0)),
					{ finish = "glow", bind = "root" }
				)
			end)
			if i % 2 == 0 then
				kit:Trail(part, { width = 0.34, life = 0.45, colour = c.glow, tip = c.accent })
			end
			state.stars[i] = {
				part = part,
				size = part.Size,
				turn = i * 2.4,
				late = (i % 7) * 0.13,
				high = ((i * 5) % 9) * 0.55,
			}
		end
		state.body = kit:Point()
		state.into = kit:Spray(state.body, {
			sprite = "streak",
			rate = 40,
			life = { 0.45, 0.6 },
			speed = { 13, 17 },
			size = { { 0, 0.4 }, { 1, 1.7 } },
			see = { { 0, 1 }, { 0.6, 0.1 }, { 1, 0.6 } },
			colour = { c.glow, 0xFFFFFF },
			from = "in",
			aim = true,
			glow = 1,
			behind = 2.4,
		})
		state.out = kit:Spray(state.body, {
			sprite = "star",
			n = 60,
			life = { 0.8, 1.8 },
			speed = { 16, 40 },
			size = { { 0, 0 }, { 0.15, 1.2 }, { 1, 0 } },
			colour = { 0xFFFFFF, c.accent },
			from = "ball",
			drag = 2.6,
			turn = 220,
			behind = 1.5,
		})
		-- Rays of light behind her in the second she is born.
		state.rays = kit:Spray(state.body, {
			picture = kit:Picture("starstorm.rays", {
				side = 128,
				draw = function(b, B)
					for i = 0, 17 do
						local a, wide = rad(i * 20 + (i * 7 % 5) * 2), rad(3 + (i * 5 % 4) * 1.6)
						local far = 0.8 + 0.2 * (i * 3 % 4) / 3
						b:Fill({
							sin(a) * 0.05,
							cos(a) * 0.05,
							sin(a - wide) * far,
							cos(a - wide) * far,
							sin(a + wide) * far,
							cos(a + wide) * far,
						}, 0xFFFFFF)
					end
					_ = B
				end,
				tone = mix(c.metal, 0xFFFFFF, 0.55),
				soft = function(u, v, much)
					local r = math.sqrt(u * u + v * v)
					local glow = 0.7 * math.clamp(1 - r / 0.5, 0, 1) ^ 2
					return math.max(much * math.clamp((1 - r) / 0.7, 0, 1), glow)
				end,
			}),
			n = 1,
			life = { 2.2, 2.2 },
			size = { { 0, 8 }, { 0.1, 22 }, { 1, 30 } },
			see = { { 0, 0 }, { 0.6, 0.25 }, { 1, 1 } },
			colour = 0xFFFFFF,
			turn = 14,
			glow = 0.4,
			behind = 3,
		})
		state.into:Rate(0)
		state.body.Size = V(17, 17, 17)
		-- A mesh stands where its middle is; the night turns around her.
		state.nightAt = CFrame.new(0, FAR / 2, 0)
		return state
	end,
	-- Stars far outside, spiralling into her from 1.9 s on; gone at 4.4.
	step = function(state)
		local kit = state.kit
		local t = kit.time
		local middle = kit.hero:Middle().Position
		kit:Put(state.body, CFrame.new(middle))
		local feet = kit.hero:Feet()
		local night = state.night
		if night then
			local there = if t < 4.4 then math.clamp(t / 0.3, 0, 1) else 0
			night.Transparency = 1 - there
			kit:Put(
				night,
				if there > 0
					then CFrame.new(feet.Position) * CFrame.Angles(0, t * 0.16, 0) * state.nightAt
					else CFrame.new(0, -500, 0)
			)
		end
		local ahead = feet.LookVector
		for _, one in state.stars do
			local own = math.clamp((t - 1.7 - one.late) / 2.5, 0, 1)
			if own <= 0 or own >= 1 then
				kit:Put(one.part, CFrame.new(0, -500, 0))
			else
				local far = 7 * (1 - own) ^ 1.5 + 0.3
				local a = one.turn + own * own * 11
				local way = V(cos(a), 0, sin(a))
				-- In front of her they pass low: nothing crosses the face.
				local front = math.clamp(way:Dot(ahead) * 2 + 0.3, 0, 1)
				local high = ((one.high + 0.6) * (1 - own) - 0.6) * (1 - front) - 1.5 * front
				kit:Put(
					one.part,
					kit:Facing(middle + way * far + V(0, high, 0)) * CFrame.Angles(0, 0, t * 5),
					one.size * (0.3 + 0.9 * math.min(1, own * 4) * (1 - own * 0.45))
				)
			end
		end
	end,
	rows = {
		{
			0,
			function(s)
				s.hero:Pose("gather")
				s:Dark(1, 0.4)
				s:Camera("eyes")
				s:Sound("breath")
				s:Duck(0.12, 4.4)
			end,
		},
		{
			0.75,
			function(s)
				s.hero:Face("power")
				s:Sound("charge")
				s:Burst("sparks", (s.hero:Head() * CFrame.new(0, 0, -1.2)).Position, 0.5)
			end,
		},
		{
			1.15,
			function(s)
				s:Camera("low")
				s:Aura(0.5)
				s:Rim(0.5, 0.6)
			end,
		},
		{
			1.8,
			function(s)
				s.state.into:Rate(1)
				s:Sound("whoosh")
			end,
		},
		{
			2.9,
			function(s)
				s.hero:Pose("power")
				s:Lift(1, 0.9)
				s:Rim(1, 0.5)
				s:Aura(1.1)
				s:Camera("rise")
				s:Shake(0.25)
			end,
		},
		{
			3.7,
			function(s)
				s.state.into:Rate(0)
				s.hero:Pose("gather")
				s:Slow(0.4, 0.5)
			end,
		},
		{
			4.4,
			function(s)
				s:Awake()
				s.hero:Pose("power")
				s:Flash(0xFFFFFF, 0.1, 0.85)
				s:Dark(0, 0.2)
				s:Camera("wide")
				s:Shake(0.9)
				s:Sound("legendary")
				s:Sound("thunder")
				s.state.rays:Burst(1)
				s.state.out:Burst(60)
				s:Aura(1.5)
			end,
		},
		{
			4.95,
			function(s)
				s:Title()
				s:Rim(0, 0.8)
				s:Lift(0.3, 1)
			end,
		},
		{
			6.3,
			function(s)
				s.hero:Face("determined")
				s.hero:Pose("star")
				s:Camera(nil)
				s:Aura(0.7)
			end,
		},
	},
}
