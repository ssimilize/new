--!native
--[[
	Whirligrin: a pinwheel that grins. It turns with the wind she makes, at a run one no longer sees the vanes.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "pinwheel",
	slot = "hand",
	name = "Whirligrin",
	tier = 2,
	sound = "spin",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held = Held.new(w, {
			bones = { { at = V(0, 1.12, -0.13) }, { at = V(0, 1.12, -0.2) } },
			move = function(i, s)
				local own = s.own
				if i == 2 then
					return Move.turn(0, 0, 7 * math.sin(s.time * 2.3))
				end
				own.fast = (own.fast or 0)
					+ (70 + math.min(s.speed, 30) * 46 + 2600 * Held.swell(s, 1.4) - (own.fast or 0))
						* math.min(1, s.dt * 2.2)
				own.angle = ((own.angle or 0) + own.fast * s.dt) % 360
				return Move.turn(0, 0, own.angle)
			end,
		})
		held:Rod(0xFFF7EA, -0.6, 1.2, 0.05, { stripe = c.accent, pitch = 0.34, wide = 0.42 })
		local VANES = 6
		for n = 0, VANES - 1 do
			local colour = if n % 2 == 0 then c.accent else c.second
			local vane = Shape.slab(
				Shape.Outline.smooth({
					{ 0.02, -0.03 },
					{ 0.36, -0.06 },
					{ 0.66, 0.06 },
					{ 0.6, 0.3 },
					{ 0.34, 0.32 },
					{ 0.1, 0.12 },
				}, if far then 1 else 3),
				0.028,
				{ colour = colour }
			)
			-- Folded over: its broad edge comes forward.
			vane:Warp(function(x, y, z)
				return x, y, z - 0.42 * math.max(0, y) * math.min(1, x * 2)
			end)
			Cut.split(vane, function(x, y)
				return y - 0.15 - 0.05 * x
			end, mix(colour, 0xFFFFFF, 0.45))
			local place = CFrame.new(0, 1.12, -0.13) * CFrame.Angles(0, 0, math.rad(n * 360 / VANES))
			held:Put(vane, { name = "vane", at = place, finish = "matt", far = true, line = 0.024 }, 2)
		end
		local nose = Shape.ball(V(0.36, 0.36, 0.2), if far then 2 else 5, 2)
		nose:Paint(c.metal or 0xFFD34D)
		Held.face(w, nose, {
			at = Vector2.new(0, 0.01),
			size = 0.17,
			eyes = "happy",
			mouth = "grin",
			cheeks = false,
			wide = 0.42,
		})
		held:Put(nose, { name = "nose", at = CFrame.new(0, 1.12, -0.2), finish = "satin", line = 0.024 }, 3)
	end,
}
