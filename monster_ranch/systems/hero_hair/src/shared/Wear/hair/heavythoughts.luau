--!native
--[[
	Heavy Thoughts: combed flat to a parting, a rope round the brow, and two braids as thick as her arm. At the end of each hangs a ring of
	stone as large as her fist: she trains even with her hair. The rings hang plumb, set off late and take long to come to rest.
	Page: notes/anime_heads.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Braid = require(Build.Braid)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Tone = require(Build.Tone)
local Tube = require(Build.Tube)
local Stone = require(Systems.HeroWear.Build.Stone)

local OWN = 0x5A2F24 -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x140608, 0.7),
		shade = Tone.mix(w, OWN, c.hair, 0x24100E, 0.56),
		deep = Tone.mix(w, OWN, c.hair, 0x200C0C, 0.7),
		glint = Tone.glint(w, OWN, w.Colour.mix(c.hair, 0xD98A5A, 0.5)),
	}, { tipMuch = 0 })
end

-- Where the braids hang, seen from the middle of the head: out behind her ears, then plumb, between her arms and the fire on her back.
local X, Z = 1.4, 0.2
local ROOT, MIDDLE, END, RING = -0.24, -0.92, -1.6, -1.98
local MOST = 28 -- degrees they swing at the most: they weigh too much for more, and beyond that lie her arms and the fire

-- Two pendulums and a stone below them. They hang down along her body, whatever her head does. Slow to set off, slow to come to rest: every piece a little later than the one above it.
local function hang(w: any, side: number): any
	local head, Move = w.M.head, w.Move
	local points = {}
	for i, y in { ROOT, MIDDLE, END + 0.02, RING - 0.4 } do
		points[i] = head + V(X * side, y, Z)
	end
	return w:Chain({
		name = "braid",
		kind = "own",
		side = side,
		above = "neck",
		points = points,
		move = function(i: number, s: any): CFrame
			local own, dt = s.own, s.dt
			if i == 1 then
				-- To where the stone hangs beside her body as she was modelled: that turns and leans without her head.
				local goal = s.body * (points[4] + V(0, -0.4, 0)) - s.warp * points[1]
				local way = s.warp:VectorToObjectSpace(goal).Unit
				local far = math.max(-way.Y, 0.2)
				local turn = math.clamp(s.turn, -200, 200)
				-- Degrees to behind her and away from her.
				own.back = math.deg(math.atan2(way.Z, far))
					+ math.clamp(s.jolt.Z * 0.16, -16, 16)
					+ s.speed * 0.4 * (1 - s.flat)
					+ side * turn * 0.08
				own.out = side * math.deg(math.atan2(way.X, far))
					+ math.clamp(side * s.jolt.X * 0.16, -14, 14)
					+ math.abs(turn) * 0.05
					+ 1.2 * Move.wave(s.time * 0.9, side)
				own.x, own.z = 0, 0
			end
			local quick = 5.4 - 0.7 * i
			local back = Move.spring(own, "back" .. i, math.clamp(own.back, -MOST, MOST), quick, 0.2, dt)
			local out = Move.spring(own, "out" .. i, math.clamp(own.out, -4, MOST), quick, 0.2, dt)
			local much = math.max(1, math.sqrt(back * back + out * out) / MOST)
			back, out = back / much, math.max(out / much, -5)
			local x, z = own.x, own.z
			own.x, own.z = back, out
			return Move.turn(x - back, 0, side * (out - z))
		end,
	})
end

-- Three strands of rope along a tube: a groove every `step` studs.
local function twist(w: any, shape: any, step: number, groove: number)
	if w.far then
		return
	end
	local long = shape.long
	shape.rules = {
		{
			field = function(_, _, _, _, _, _, p, q, h)
				local t = p * long / step - math.atan2(h, q) / (2 * math.pi) * 3
				return 0.011 - math.abs(t - math.floor(t + 0.5)) * step
			end,
			inside = groove,
		},
	}
end

return {
	id = "heavythoughts",
	slot = "hair",
	name = "Heavy Thoughts",
	set = "limitbreaker",
	tier = 3,
	channels = { "hair", "tip", "second", "metal" },
	line = { front = 0.72, side = 0.16, shade = 0.1 },
	cap = { back = -0.72, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local c, head, mix, far = w.colours, w.M.head, w.Colour.mix, w.far
		local lit = Tone.glint(w, OWN, mix(c.hair, 0xD98A5A, 0.5))
		Slick.put(w, hair, {
			lift = 0.13,
			knots = { { 115, 4 }, { 245, 4 } },
			both = true,
			lit = lit,
			step = 11,
			back = 13,
			rows = 7,
			from = { { 74, 10 }, { 100, -14 }, { 124, -34 }, { 150, -38 }, { 172, -30 }, { 176, 10 }, { 176, 40 } },
			partingOf = hair.line,
			parting = function(a, b, _)
				return if b < -0.62 then -0.1 else 0.017 - math.abs(a)
			end,
		})
		local rope = mix(c.second, 0xB98A4E, 0.2)
		local groove = mix(rope, w.ink, 0.72)
		for s = -1, 1, 2 do
			local spine = {
				Mane.on(w, 116 * s, 6, 0.02),
				head + V((X - 0.06) * s, -0.12, Z + 0.1),
				head + V(X * s, -0.5, Z),
				head + V(X * s, -1.1, Z),
				head + V(X * s, END, Z),
			}
			local chain = hang(w, s)
			w:Put(
				Braid.make(w, {
					path = spine,
					wide = { 0.4, 0.56, 0.56, 0.54, 0.5, 0.42 },
					links = 5,
					colour = function(t)
						local u = math.clamp((t - 0.6) / 0.3, 0, 1)
						return mix(c.hair, c.tip, u * u * (3 - 2 * u))
					end,
					shade = hair.shadeOf,
					lit = lit,
					out = V(0.25 * s, 0, 1),
					rings = 3,
				}),
				{
					name = "braid",
					bind = chain,
					home = "neck",
					finish = hair.finish,
					line = 0.028,
					tones = false,
					far = true,
				}
			)
			-- The ring stands upright, its hole looks behind her.
			local at = CFrame.new(head + V(X * s, RING, Z))
				* CFrame.Angles(0, math.rad(9 * s), 0)
				* CFrame.Angles(math.rad(90), 0, 0)
			local ring, drawn = Stone.ring(w, at, {
				r = 0.46,
				high = 0.27,
				thick = 0.2,
				chips = { { 2, 1, 0.045 }, { 7, 1, 0.05 }, { 12, 1, 0.04 } },
				cracks = { 62, -118 },
				tally = 20,
			})
			w:Put(ring, {
				name = "ring",
				bind = w.Hair.pin(chain, 3),
				home = "neck",
				line = 0.034,
				far = true,
				thin = false,
				tones = { drawn = drawn },
			})
			-- Rope holds it: twice round the braid's end and through the hole.
			for k = 0, 1 do
				local y = END + 0.06 - 0.15 * k
				local loop = {}
				for i = 0, 7 do
					local a = i / 7 * 2 * math.pi
					loop[i + 1] = head
						+ V(X * s + 0.21 * math.sin(a), y + 0.02 * math.cos(a), Z + 0.2 * math.cos(a))
				end
				local cord = Tube.make(w, { path = loop, wide = 0.085, sides = 5, rings = 9, colour = rope })
				twist(w, cord, 0.12, groove)
				w:Put(cord, {
					name = "cord",
					bind = w.Hair.pin(chain, 3),
					home = "neck",
					line = 0.024,
					tones = false,
					far = k == 0,
					thin = if far then false else nil,
				})
			end
		end
		-- The rope round her brow; it lies lower behind, over the parting.
		local band = {}
		for i = 0, 20 do
			local turn = 180 + 360 * i / 20
			local y = 0.36 + 0.14 * math.cos(math.rad(turn))
			local r = require(Build.Band).head(w, turn, y) + 0.17
			band[i + 1] = head + V(math.sin(math.rad(turn)) * r, y, -math.cos(math.rad(turn)) * r)
		end
		local cord = Tube.make(w, { path = band, wide = 0.095, sides = 5, rings = 26, colour = rope })
		twist(w, cord, 0.16, groove)
		w:Put(cord, {
			name = "band",
			bind = "neck",
			home = "neck",
			line = 0.026,
			tones = false,
			far = true,
			thin = if far then false else nil,
		})
	end,
	front = function(w, hair)
		start(w, hair)
		-- Two short curtains, combed aside under the rope.
		Fan.put(w, hair, {
			name = "fringe",
			part = { 0, 86 },
			top = 52,
			cuts = { { -80, 0.02 }, { -44, 0.24 }, { 0, 0.62 }, { 44, 0.24 }, { 80, 0.02 } },
			tips = {
				{ -62, -0.4, -4, 0.9 },
				{ -24, 0.22, -9, 1 },
				{ 24, 0.22, 9, 1 },
				{ 62, -0.4, 4, 0.9 },
			},
			lift = 0.16,
			puff = 0.06,
			step = 0.02,
			hug = 0.45,
			close = 0.1,
			across = 6,
			rows = 5,
			lines = 1,
			shade = hair.shadeOf,
			dark = 0.24,
		})
	end,
}
