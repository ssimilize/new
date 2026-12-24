--!native
--[[
	Say Cheese: a camera with one large eye. It blinks at the wrong moment, like everybody.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "camera",
	slot = "hand",
	name = "Say Cheese",
	tier = 3,
	sound = "click",
	channels = { "accent", "second", "glow" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			lean = 6,
			bones = {
				{ at = V(0, 0.36, 0) },
				{ at = V(0, 0.66, -0.2), from = 2 },
				{ at = V(0, 0.8, 0), from = 2 },
				{ at = V(0.28, 0.98, 0), from = 2 },
			},
			move = function(i, s)
				local t = s.time
				local click = Held.swell(s, 1.6)
				if i == 1 then
					local x = Move.spring(s.own, "x", math.clamp(s.jolt.Z * 0.08, -12, 12), 13, 0.2, s.dt)
					return Move.turn(x - 7 * click, 8 * math.sin(t * 0.7), 4 * math.sin(t * 1.1))
				elseif i == 2 then
					-- The eye goes in and out until it is sharp.
					local near = math.sin(t * 0.9) + math.sin(t * 2.3) * 0.5
					return CFrame.new(0, 0, -0.03 * near - 0.12 * click) * Move.turn(0, 0, 40 * near)
				elseif i == 3 then
					return CFrame.new(0, 0.5 * click, 0) * Move.turn(0, 0, 10 * click * math.sin(t * 9))
				end
				return CFrame.new(0, 0.05 * click, 0) * Move.turn(0, 60 * click, 0)
			end,
		})
		held:Rod(0x4A4366, -0.42, 0.4, 0.075, { name = "grip", sides = 10 })
		local body =
			Shape.box(V(0.88, 0.56, 0.38), { round = 0.12, steps = if far then 1 else 3, colour = c.accent })
		Cut.split(body, function(x, y)
			return y - 0.13 - 0.0 * x
		end, 0xF6F2EA)
		Cut.split(body, function(_, y)
			return 0.016 - math.abs(y - 0.13)
		end, w.ink)
		Cut.split(body, function(x, y, z)
			return if z > 0 then -1 else 0.055 - math.sqrt((x + 0.31) ^ 2 + (y - 0.2) ^ 2)
		end, 0xFF5F6B)
		Cut.split(body, function(x, y, z)
			-- A smile below its eye.
			return if z > 0
				then -1
				else math.min(
					0.018 - math.abs(y + 0.2 - 0.9 * (x - 0.31) ^ 2 * 4),
					0.075 - math.abs(x - 0.31)
				)
		end, w.ink)
		held:Put(
			body,
			{ name = "body", finish = "satin", far = true, line = 0.032, at = CFrame.new(0, 0.66, 0) },
			2
		)
		local ring = Shape.lathe({
			{ 0, -0.12 },
			{ 0.26, -0.12 },
			{ 0.27, 0.1 },
			{ 0.23, 0.17 },
			{ 0.2, 0.17 },
			{ 0.17, 0.12 },
			{ 0, 0.15 },
		}, { sides = if far then 9 else 22, smooth = if far then 1 else 2, colour = 0x4A4366 })
		-- Its axis goes up here and ahead in her hand: up is what one looks at.
		Cut.split(ring, function(x, y, z)
			return if y < 0.1 then -1 else 0.185 - math.sqrt(x * x + z * z)
		end, 0xFFFFFF)
		Cut.split(ring, function(x, y, z)
			return if y < 0.1 then -1 else 0.125 - math.sqrt(x * x + z * z)
		end, mix(c.second, 0x4DB8FF, 0.35))
		Cut.split(ring, function(x, y, z)
			return if y < 0.1 then -1 else 0.07 - math.sqrt(x * x + z * z)
		end, w.ink)
		Cut.split(ring, function(x, y, z)
			return if y < 0.1 then -1 else 0.034 - math.sqrt((x + 0.05) ^ 2 + (z + 0.06) ^ 2)
		end, 0xFFFFFF)
		held:Put(ring, {
			name = "lens",
			finish = "satin",
			far = true,
			line = 0.026,
			at = CFrame.new(0, 0.66, -0.2) * CFrame.Angles(math.rad(-90), 0, 0),
		}, 3)
		-- The picture that comes out on top: herself, from far.
		local paper = Shape.box(V(0.44, 0.44, 0.03), { round = 0.01, steps = 1, colour = 0xFFFFFF })
		Cut.split(paper, function(x, y)
			return 0.17 - math.max(math.abs(x), math.abs(y - 0.03))
		end, 0x9ADCFF)
		Cut.split(paper, function(x, y)
			return math.max(
				0.075 - math.sqrt(x * x + (y - 0.04) ^ 2),
				math.min(0.12 - math.sqrt(x * x * 0.7 + (y + 0.14) ^ 2), y + 0.14)
			)
		end, c.accent)
		held:Put(paper, { name = "picture", finish = "matt", line = 0.016, at = CFrame.new(0, 0.67, 0) }, 4)
		held:Put(
			Shape.box(V(0.24, 0.16, 0.2), { round = 0.045, steps = if far then 1 else 2, colour = 0x4A4366 }),
			{ name = "flash", finish = "satin", far = true, line = 0.022, at = CFrame.new(0.28, 1.0, 0) },
			5
		)
		held:Put(
			Shape.slab(
				Shape.Outline.star(4, 0.085, 0.035, 0.2),
				0.04,
				{ colour = mix(c.glow, 0xFFFFFF, 0.6) }
			),
			{ name = "light", finish = "glow", line = false, at = CFrame.new(0.28, 1.0, -0.12) },
			5
		)
		held:Spot("flash", V(0.28, 1.0, -0.2), 5)
	end,
}
