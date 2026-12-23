--!native
--[[
	Starstorm, the awakening of the storm fighter: a night full of stars closes around her, she opens eyes of light, the stars
	come down into her, and in one white frame she is born: hair of white gold, a crown of stars, wings of light, with beams
	and rings of light behind her and her name below. Only when she stands there calmly does the day come back. The
	night is a painted room around her, not a dark world: she stands in full light the whole time.

	rows: seconds, what happens. `s` is the show: s.hero, s.stage, s.kit (Core/Hero/Kit), s.aura, s:Camera(name).
]]
local V = Vector3.new
local sin, cos, rad = math.sin, math.cos, math.rad
local FAR = 13 -- the night is so wide; every camera of the show stands inside
local BORN, DAY = 4.4, 6.5 -- the white frame; when the night is gone

return {
	id = "starstorm",
	slot = "awakening",
	name = "STARSTORM",
	set = "stormstar",
	tier = 5,
	channels = { "glow" },
	aura = "aura/starstorm",
	budget = { particles = 150, parts = 30, lights = 1 },
	seconds = 7.6,
	-- What she wears from the white second on.
	awake = function(look, mix)
		local new = table.clone(look)
		local c = table.clone(look.colours)
		-- Starlight: ice white that runs out into the glow of her storm, with a dark violet line. No gold: that is somebody else's.
		c.hair, c.tip = mix(c.glow, 0xFFFFFF, 0.86), mix(c.glow, 0x3A7BFF, 0.3)
		c.main = mix(c.main, 0xFFFFFF, 0.6)
		c.ink = mix(mix(c.accent, 0x2A1580, 0.8), 0x100A30, 0.35)
		new.colours, new.awake = c, true
		new.face = table.clone(look.face or {})
		new.face.brow = mix(c.glow, 0x3A2F9B, 0.7)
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
		-- What stands behind her when she is born: beams, and two rings of light that turn against each other. Darker than she
		-- is, all of it: the brightest thing in the picture is her.
		if kit.own then
			local deep = mix(mix(c.accent, 0x5A2BE8, 0.72), 0x120A38, 0.42)
			state.beams = kit:Mesh("awake.beams", function(w)
				local shape = w.Shape.new()
				local owner = shape:Part("ball")
				local function at(degrees: number, r: number, z: number): Vector3
					return V(sin(rad(degrees)) * r, cos(rad(degrees)) * r, z)
				end
				local function face(points: { Vector3 }, tones: { number })
					for k = 3, #points do
						local n = #shape.c
						local p, q, o = points[1], points[k - 1], points[k]
						shape:Triangle(
							shape:Vertex(p.X, p.Y, p.Z),
							shape:Vertex(q.X, q.Y, q.Z),
							shape:Vertex(o.X, o.Y, o.Z),
							tones[1],
							-1,
							owner
						)
						shape.c[n + 1], shape.c[n + 2], shape.c[n + 3] = tones[1], tones[k - 1], tones[k]
					end
				end
				for i = 0, 21 do
					local middle = i * 360 / 22 + (i * 7 % 5) * 1.5
					local wide = 2.6 + (i * 5 % 4) * 1.5
					local far = 9 + (i * 3 % 4) * 1.4
					local near = mix(if i % 3 == 0 then c.glow else c.accent, 0x5A2BE8, 0.35)
					face(
						{ at(middle, 0.4, 0), at(middle - wide, far, 0), at(middle + wide, far, 0) },
						{ near, deep, deep }
					)
				end
				w:Put(shape, { finish = "night", bind = "root", thin = false })
			end)
			local function ring(key: string, make: (any, any, (number, number, number) -> Vector3) -> ())
				return kit:Mesh(key, function(w)
					local shape = w.Shape.new()
					make(w, shape, function(degrees, r, z)
						return V(sin(rad(degrees)) * r, cos(rad(degrees)) * r, z)
					end)
					w:Put(shape, { finish = "night", bind = "root", thin = false })
				end)
			end
			local function band(shape: any, at: any, r: number, wide: number, tone: number, z: number)
				local owner = shape:Part("ball")
				for i = 0, 47 do
					local a, b = i * 7.5, (i + 1) * 7.5
					local p, q = at(a, r, z), at(b, r, z)
					local o, u = at(b, r + wide, z), at(a, r + wide, z)
					local one, two = shape:Vertex(p.X, p.Y, p.Z), shape:Vertex(q.X, q.Y, q.Z)
					local three, four = shape:Vertex(o.X, o.Y, o.Z), shape:Vertex(u.X, u.Y, u.Z)
					shape:Triangle(one, three, two, tone, -1, owner)
					shape:Triangle(one, four, three, tone, -1, owner)
				end
			end
			local function star(
				shape: any,
				at: any,
				turn: number,
				r: number,
				size: number,
				tone: number,
				z: number
			)
				local owner = shape:Part("ball")
				local middle = at(turn, r, z)
				local points = {}
				for k = 0, 7 do
					local p = middle
						+ at(
							turn + k * 45,
							if k % 2 == 1 then size * 0.26 elseif k % 4 == 0 then size * 1.4 else size,
							0
						)
					points[k] = shape:Vertex(p.X, p.Y, p.Z)
				end
				local own = shape:Vertex(middle.X, middle.Y, middle.Z)
				for k = 0, 7 do
					shape:Triangle(own, points[k], points[(k + 1) % 8], tone, -1, owner)
				end
			end
			state.inner = ring("awake.inner", function(_, shape, at)
				band(shape, at, 3.5, 0.13, mix(c.metal, 0xFFFFFF, 0.2), 0)
				band(shape, at, 3.78, 0.05, c.glow, 0)
				for i = 0, 7 do
					star(
						shape,
						at,
						i * 45,
						3.62,
						if i % 2 == 0 then 0.42 else 0.24,
						mix(c.metal, 0xFFFFFF, 0.45),
						-0.05
					)
				end
			end)
			state.outer = ring("awake.outer", function(_, shape, at)
				band(shape, at, 5, 0.06, mix(c.glow, 0x5A2BE8, 0.25), 0)
				band(shape, at, 5.5, 0.1, mix(c.accent, 0x5A2BE8, 0.3), 0)
				for i = 0, 23 do
					local turn = i * 15
					star(
						shape,
						at,
						turn,
						5.29,
						if i % 6 == 0 then 0.5 else 0.13,
						if i % 6 == 0 then 0xFFFFFF else c.glow,
						-0.05
					)
				end
			end)
		end
		state.into:Rate(0)
		state.body.Size = V(17, 17, 17)
		-- A mesh stands where its middle is; the night turns around her.
		state.nightAt = CFrame.new(0, FAR / 2, 0)
		return state
	end,
	-- Stars far outside, spiralling into her from 1.9 s on; gone at 4.4. The night stays until she stands there, awake.
	step = function(state)
		local kit = state.kit
		local t = kit.time
		local middle = kit.hero:Middle().Position
		kit:Put(state.body, CFrame.new(middle))
		local feet = kit.hero:Feet()
		local night = state.night
		if night then
			local there = math.clamp(t / 0.3, 0, 1) * math.clamp((DAY - t) / 0.35, 0, 1)
			night.Transparency = 1 - there
			kit:Put(
				night,
				if there > 0
					then CFrame.new(feet.Position) * CFrame.Angles(0, t * 0.16, 0) * state.nightAt
					else CFrame.new(0, -500, 0)
			)
		end
		if state.beams and state.outer then
			local own = t - BORN
			for i, part in { state.beams, state.inner, state.outer } do
				state[part] = state[part] or part.Size
				local late = own - (i - 1) * 0.07
				local gone = math.clamp((DAY - t) / 0.3, 0, 1)
				if late <= 0 or gone <= 0 then
					kit:Put(part, CFrame.new(0, -500, 0))
				else
					-- Out with a jump, then breathing slowly wider; at dawn they run out to all sides.
					local grown = (1 - math.exp(-late * 11)) * (1 + 0.12 * math.exp(-late * 5)) + 0.025 * late
					local open = grown * (1 + (1 - gone) * 1.4)
					local facing = kit:Facing(middle)
					local place = facing * CFrame.new(0, 0, 3.4 - i * 0.2)
					local turn = ({ 0.09, -0.35, 0.22 })[i] * t
					part.Transparency = 1 - gone
					kit:Put(part, place * CFrame.Angles(0, 0, turn), state[part] * open)
				end
			end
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
					one.size * (0.3 + 0.9 * math.min(1, own * 4) * (1 - own * 0.45)) * (1 - 0.55 * front)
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
			BORN,
			function(s)
				s:Awake()
				s.hero:Pose("power")
				s:Flash(0xFFFFFF, 0.1, 1)
				s:Camera("peak")
				s:Shake(0.9)
				s:Sound("legendary")
				s:Sound("thunder")
				s:Rim(0, 0.2)
				s:Lift(0.7, 0.3)
				s.state.out:Burst(60)
				s:Aura(0.2)
			end,
		},
		{
			4.85,
			function(s)
				s:Title(1.7)
				s:Lift(0.35, 1)
			end,
		},
		{
			DAY - 0.3,
			function(s)
				s:Dark(0, 0.3)
			end,
		},
		{
			DAY,
			function(s)
				s.hero:Face("determined")
				s.hero:Pose("star")
				s:Camera(nil)
				s:Aura(0.7)
			end,
		},
	},
}
