--!native
--[[
	Starstorm: three comets circle her on tilted ways, small lightning jumps between them, a ring of stars turns under her
	feet and flames of light lick up. Everything is drawn in shapes, so it is as crisp as she is.
]]
local V = Vector3.new
local sin, cos, rad = math.sin, math.cos, math.rad

-- Tilted so that they pass low in front of her and high behind: never across the face.
local COMETS = {
	{ far = 1.95, high = 2.5, tilt = -24, lean = 14, quick = 2.9, turn = 0, colour = "glow" },
	{ far = 2.2, high = 2.2, tilt = -20, lean = -26, quick = -2.4, turn = 2, colour = "accent" },
	{ far = 1.75, high = 1.4, tilt = -8, lean = 6, quick = 3.5, turn = 4, colour = "metal" },
}

return {
	id = "starstorm",
	slot = "aura",
	name = "Starstorm",
	set = "stormstar",
	tier = 4,
	channels = { "glow", "accent", "metal" },
	budget = { particles = 60, parts = 18, lights = 1 },
	start = function(kit)
		local c = kit.colours
		local state: any = { comets = {}, flames = {}, bolts = {}, next = 0.2 }
		-- Under her feet: a ring, and a second one with stars that turns against it.
		state.ring = kit:Mesh("starstorm.ring", function(w)
			w:Put(
				w.Loft.hoop(1.66, 0.12, 0.05, { sides = 40, colour = c.glow }),
				{ finish = "glow", bind = "root" }
			)
			local points = {}
			for i = 0, 10 do
				local a, r = rad(i * 36), if i % 2 == 0 then 1.55 else 0.86
				points[i + 1] = V(sin(a) * r, 0, -cos(a) * r)
			end
			for i = 1, 10 do
				w:Put(
					w.Lock.zig(
						{ points[i], points[i]:Lerp(points[i + 1], 0.5), points[i + 1] },
						0.085,
						c.glow
					),
					{ finish = "glow", bind = "root" }
				)
			end
		end)
		state.stars = kit:Mesh("starstorm.stars", function(w)
			for i = 0, 7 do
				local a = rad(i * 45)
				local star = w.Loft.star(if i % 2 == 0 then 0.24 else 0.15, 0.48, 0.06, c.metal)
				w:Put(
					w.Shape
						.new()
						:Add(star, CFrame.new(sin(a) * 2.05, 0, -cos(a) * 2.05) * CFrame.Angles(0, -a, 0)),
					{ finish = "glow", bind = "root" }
				)
			end
			w:Put(
				w.Loft.hoop(2.36, 0.06, 0.05, { sides = 44, colour = c.metal }),
				{ finish = "glow", bind = "root" }
			)
		end)
		state.ringSize, state.starSize = state.ring.Size, state.stars.Size
		for i, row in COMETS do
			local part = kit:Mesh("starstorm.comet" .. i, function(w)
				local star = w.Loft.star(0.2, 0.5, 0.12, c[row.colour])
				w:Put(
					w.Shape.new():Add(star, CFrame.Angles(rad(90), 0, 0)),
					{ finish = "glow", bind = "root" }
				)
			end)
			kit:Trail(part, { width = 0.3, life = 0.5, colour = c[row.colour], tip = c.accent })
			state.comets[i] = { part = part, row = row }
		end
		-- Tongues of light around her: one form, eight times, each with its own breath.
		for i = 1, if kit.own then 10 else 4 do
			local part = kit:Mesh("starstorm.flame", function(w)
				local flame = w.Lock.make({
					path = { V(0, 0, 0), V(0.1, 0.55, 0), V(-0.06, 1.15, 0), V(0.05, 1.8, 0) },
					wide = { 0.2, 0.62, 0.42, 0 },
					thick = 0.3,
					out = V(0, 0, 1),
					flat = true,
					rings = 7,
					colour = function(t)
						return w.Shape.Colour.mix(
							w.Shape.Colour.mix(c.glow, 0x2348FF, 0.4),
							c.accent,
							math.clamp(t * 1.3 - 0.2, 0, 1)
						)
					end,
				})
				w:Put(flame, { finish = "flame", bind = "root" })
			end)
			state.flames[i] =
				{ part = part, size = part.Size, turn = i * 36 + (i % 2) * 14, late = (i * 0.37) % 1 }
		end
		for i = 1, if kit.own then 4 else 2 do
			local part = kit:Mesh("starstorm.bolt" .. i, function(w)
				local points, at = {}, 0
				for k = 0, 6 do
					at = ((k * 7 + i * 3) % 5 - 2) * 0.13
					points[k + 1] = V(at, k * 0.2 - 0.6, ((k * 5 + i) % 3 - 1) * 0.09)
				end
				w:Put(w.Lock.zig(points, 0.12, c.glow), { finish = "glow", bind = "root" })
			end)
			state.bolts[i] = { part = part, size = part.Size, ends = 0 }
		end
		state.foot, state.body = kit:Point(), kit:Point()
		state.foot.Size = V(3.4, 0.2, 3.4)
		state.rise = kit:Spray(state.foot, {
			sprite = "star",
			rate = 13,
			life = { 0.8, 1.5 },
			speed = { 2.5, 5.5 },
			size = { { 0, 0 }, { 0.2, 0.42 }, { 1, 0 } },
			colour = { c.glow, c.accent },
			from = "up",
			spread = 8,
			gravity = -3,
			turn = 160,
		})
		state.dust = kit:Spray(state.foot, {
			sprite = "spark",
			rate = 16,
			life = { 0.5, 1 },
			speed = { 3, 8 },
			size = { { 0, 0.5 }, { 1, 0 } },
			colour = 0xFFFFFF,
			from = "up",
			spread = 5,
			gravity = -4,
			glow = 1,
		})
		state.crack = kit:Spray(state.body, {
			sprite = "spark",
			n = 6,
			life = { 0.12, 0.3 },
			speed = { 4, 12 },
			size = { { 0, 0.7 }, { 1, 0 } },
			colour = c.glow,
			glow = 1,
		})
		state.light = kit:Light(state.body, { range = 9, strength = 0.9, colour = c.glow })
		return state
	end,
	step = function(state, dt)
		local kit = state.kit
		local hero, t, much = kit.hero, kit.time, kit.strength
		local feet, middle = hero:Feet(), hero:Middle()
		local grown = 1 - math.exp(-t * 5)
		local low = CFrame.new(feet.Position + V(0, 0.07, 0))
		local beat = 1 + 0.035 * sin(t * 6)
		kit:Put(
			state.ring,
			low * CFrame.Angles(0, t * 0.7, 0),
			state.ringSize * V(grown * beat, 1, grown * beat)
		)
		kit:Put(
			state.stars,
			low * CFrame.new(0, 0.05, 0) * CFrame.Angles(0, -t * 0.45, 0),
			state.starSize * V(grown, 1, grown)
		)
		kit:Put(state.foot, low * CFrame.new(0, 0.1, 0))
		kit:Put(state.body, middle)
		for _, one in state.comets do
			local row = one.row
			local a = t * row.quick * (0.8 + 0.2 * much) + row.turn
			local place = CFrame.new(middle.Position + V(0, row.high - 2.1, 0))
				* CFrame.Angles(rad(row.tilt), 0, rad(row.lean))
			kit:Put(
				one.part,
				place
					* CFrame.new(cos(a) * row.far * grown, 0.18 * sin(a * 2), sin(a) * row.far * grown)
					* CFrame.Angles(0, -a, t * 7)
			)
		end
		-- Each tongue is born at the ground, licks up, comes loose and is gone; then the next one a little further round.
		for i, one in state.flames do
			local run = t * (0.95 + 0.12 * (i % 4)) + one.late
			local u = run % 1
			local tall = (math.sin(math.pi * math.min(1, u * 1.15)) ^ 0.7 + 0.03)
				* (0.5 + 0.55 * much)
				* grown
			local size = one.size * V(0.55 + 0.6 * (1 - u), tall, 0.8)
			local around = CFrame.Angles(0, rad(one.turn) + math.floor(run) * 0.9 + u * 0.35, 0)
			local rise = u * u * 1.5 * (0.6 + 0.4 * much)
			kit:Put(
				one.part,
				low
					* around
					* CFrame.new(0, size.Y / 2 - 0.05 + rise, -1.45 + 0.25 * u)
					* CFrame.Angles(rad(8), 0, rad(8 * sin(t * 5 + one.late * 6))),
				size
			)
		end
		-- Lightning: here and gone.
		state.next -= dt
		for i, one in state.bolts do
			if one.ends > 0 then
				one.ends -= dt
				if one.ends <= 0 then
					kit:Put(one.part, CFrame.new(0, -500, 0))
				end
			elseif state.next <= 0 then
				state.next = (0.16 + 0.3 * ((t * 7.3) % 1)) / math.max(0.4, much)
				one.ends = 0.09
				local a = (t * 37.7) % 6.28
				local where =
					CFrame.new(middle.Position + V(cos(a) * 1.15, ((t * 3.1) % 1) * 2.6 - 1.2, sin(a) * 1.15))
				kit:Put(
					one.part,
					where * CFrame.Angles(a, a * 2.3, i),
					one.size * (0.8 + 0.6 * ((t * 5.7) % 1))
				)
				if kit.own then
					state.crack:Burst(3)
				end
			end
		end
		state.light.Brightness = (0.7 + 0.35 * sin(t * 9) * sin(t * 5.3)) * much
	end,
}
