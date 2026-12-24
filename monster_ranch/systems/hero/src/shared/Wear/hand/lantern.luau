--!native
--[[
	Lampling: a paper lamp that is asleep and glows in its dreams. It hangs from a crook and swings whenever she stops.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "lantern",
	slot = "hand",
	name = "Lampling",
	tier = 2,
	sound = "bell",
	channels = { "glow", "accent" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local mix, far = Shape.Colour.mix, w.far

		local held, level
		held = Held.new(w, {
			bones = { { at = V(0.52, 1.36, 0) }, { at = V(0.52, 0.62, 0), from = 2 } },
			move = function(i, s)
				if i == 1 then
					return level(s)
				end
				return Move.turn(
					8 * Move.wave(s.time * 1.7, 3),
					Held.round(s, 1.5, 2),
					9 * Move.wave(s.time * 1.9, 1)
				)
			end,
		})
		level = function(s)
			return held:Level(s, 7, 0.1, 46) * Move.turn(0, 0, 2.5 * math.sin(s.time * 1.6))
		end
		held:Rod(0x8E5A3A, 0, 1, { 0.058, 0.066, 0.06, 0.05, 0.036 }, {
			points = {
				V(0, -0.75, 0),
				V(0.02, 0, 0),
				V(-0.02, 0.8, 0),
				V(0.06, 1.42, 0),
				V(0.36, 1.62, 0),
				V(0.55, 1.46, 0),
				V(0.52, 1.36, 0),
			},
			smooth = 3,
			name = "crook",
		})
		held:Put(
			Shape.tube(
				{ V(0.52, 1.37, 0), V(0.52, 1.2, 0) },
				0.02,
				{ sides = 5, smooth = 1, colour = c.metal or 0xF2B63C }
			),
			{ name = "cord", finish = "matt", line = 0.014 },
			2
		)
		local paper = mix(c.glow, 0xFFF6DC, 0.45)
		local lamp = Shape.lathe({
			{ 0.13, 0.62 },
			{ 0.3, 0.7 },
			{ 0.4, 0.9 },
			{ 0.3, 1.1 },
			{ 0.13, 1.18 },
		}, { sides = if far then 9 else 20, smooth = if far then 1 else 4, colour = paper })
		Cut.split(lamp, function(_, y)
			return math.abs(((y - 0.62) / 0.14) % 1 - 0.5) * 0.14 - 0.059
		end, mix(paper, c.glow, 0.7))
		lamp:Move(0.52, 0, 0)
		Held.face(
			w,
			lamp,
			{ at = Vector2.new(0.52, 0.9), size = 0.36, eyes = "sleep", mouth = "smile", front = -0.05 }
		)
		held:Put(lamp, { name = "lamp", finish = "shine", far = true, tones = false, line = 0.028 }, 2)
		for _, y in { 0.6, 1.19 } do
			held:Put(
				Shape.lathe(
					{ { 0, y - 0.045 }, { 0.17, y - 0.04 }, { 0.17, y + 0.04 }, { 0, y + 0.045 } },
					{ sides = if far then 7 else 14, colour = c.accent }
				):Move(0.52, 0, 0),
				{ name = "ring", finish = "matt", line = 0.022 },
				2
			)
		end
		held:Put(
			Shape.lathe(
				{ { 0.02, 0.58 }, { 0.055, 0.5 }, { 0.085, 0.24 }, { 0, 0.22 } },
				{ sides = 8, smooth = 2, colour = c.accent }
			):Move(0.52, 0, 0),
			{ name = "tassel", finish = "matt", line = 0.022 },
			3
		)
		held:Spot("wick", V(0.52, 0.9, 0), 2)
	end,
}
