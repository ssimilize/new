--!native
--[[
	Bubble Trouble: a wand with ears. Bubbles leave the film one after the other, wobble up and burst at the top.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "bubblewand",
	slot = "hand",
	name = "Bubble Trouble",
	tier = 2,
	sound = "bubble",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move = w.colours, w.Shape, w.Move
		local mix, far = Shape.Colour.mix, w.far

		local MANY = if far then 3 else 6
		local SIZES = { 0.17, 0.1, 0.13, 0.2, 0.09, 0.14 }
		local bones = { { at = V(0, 0.55, 0) } }
		for i = 1, MANY do
			bones[i + 1] = { at = V(0, 1.02, 0) }
		end
		local held = Held.new(w, {
			bones = bones,
			move = function(i, s)
				if i == 1 then
					local nod =
						Move.spring(s.own, "nod", math.clamp(s.jolt.Y * 0.06, -10, 10), 16, 0.16, s.dt)
					return Move.turn(nod - 14 * Held.swell(s, 0.7), 0, 0)
				end
				local n = i - 1
				local t = (s.time * (0.2 + 0.03 * (n % 3)) + n / MANY) % 1
				local rise = t * (2 - t)
				local puff = Held.swell(s, 1.5) -- she blows: all of them at once, and far
				local side = math.sin(s.time * 1.9 + n * 2.1) * (0.34 + 0.5 * puff) * t
				-- What she leaves behind stays behind.
				local late = math.min(s.speed, 24) * 0.05 * t
				return CFrame.new(
					side + 0.16 * math.sin(n * 3),
					rise * 1.75,
					-0.5 * math.sin(t * 3) + late - 1.5 * puff * t
				)
			end,
		})
		held:Rod(c.accent, -0.5, 0.62, 0.062, { stripe = mix(c.accent, 0xFFFFFF, 0.62), pitch = 0.26 })
		-- The loop: a round head with two ears.
		local loop = {}
		for i = 0, 23 do
			local a = i / 24 * 2 * math.pi
			local up = math.sin(a)
			local ear = math.exp(-((math.abs(math.cos(a)) - 0.56) / 0.13) ^ 2) * (if up > 0 then 0.2 else 0)
			loop[i + 1] = V(math.cos(a) * (0.4 + ear * 0.5), 1.02 + up * (0.4 + ear), 0)
		end
		held:Put(
			Shape.tube(
				loop,
				0.05,
				{ closed = true, smooth = 1, sides = if far then 5 else 8, colour = c.accent }
			),
			{ name = "loop", finish = "matt", line = 0.022, far = true },
			2
		)
		local film =
			Shape.slab(Shape.Outline.circle(0.4, if far then 10 else 22), 0.02, { colour = 0xD8F4FF })
		film:Paint(function(x, y)
			local t = (math.atan2(y, x) / math.pi + 1) * 1.5 + y * 2
			local a = t % 3
			return if a < 1
				then mix(0xBDEBFF, 0xF6C6FF, a)
				elseif a < 2 then mix(0xF6C6FF, 0xFFF3B8, a - 1)
				else mix(0xFFF3B8, 0xBDEBFF, a - 2)
		end)
		film:Move(0, 1.02, 0)
		held:Put(film, { name = "film", finish = "clear", line = false }, 2)
		for n = 1, MANY do
			local r = SIZES[n]
			local bubble = Shape.ball(r * 2, if far then 2 else 3, 2)
			bubble:Paint(function(x, y)
				return mix(
					mix(0xBFEFFF, 0xFFC9F4, math.clamp(0.5 + x / r * 0.6, 0, 1)),
					0xFFFFFF,
					math.clamp(y / r, 0, 0.5)
				)
			end)
			bubble:Move(0, 1.02, 0)
			held:Put(bubble, { name = "bubble", finish = "clear", line = false }, n + 2)
			if not far then
				local shine = Shape.ball(V(r * 0.5, r * 0.34, r * 0.2), 1, 2)
				shine:Turn(0, 0, 34):Move(-r * 0.42, 1.02 + r * 0.45, -r * 0.8)
				shine:Paint(0xFFFFFF)
				held:Put(shine, { name = "gleam", finish = "night", line = false }, n + 2)
			end
		end
	end,
}
