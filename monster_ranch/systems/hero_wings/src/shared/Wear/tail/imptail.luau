--!native
--[[
	Little Trouble: a thin tail with a heart at its end that points the wrong way round. It writes in the air what she would
	never say.
]]
local Build = script.Parent.Parent.Parent.Build
local Puff = require(Build.Puff)
local Tail = require(Build.Tail)

local V = Vector3.new

return {
	id = "imptail",
	slot = "tail",
	name = "Little Trouble",
	tier = 2,
	channels = { "main", "accent" },
	make = function(w)
		local c = w.colours
		local END = V(-0.98, 2.2, 1.92)
		local _, bind = Tail.put(w, {
			path = {
				V(0, 1.98, 0.46),
				V(0.1, 1.45, 0.95),
				V(-0.06, 1.05, 1.36),
				V(-0.55, 0.98, 1.64),
				V(-0.96, 1.4, 1.84),
				END,
			},
			bones = { 1, 3, 4, 5 },
			wide = { 0.105, 0.085, 0.078, 0.07, 0.066, 0.064 },
			colour = function(t)
				return w.Shape.Colour.mix(c.main, c.accent, w.Bind.soft(0.35, 0.95, t))
			end,
			sides = 8,
			rings = 20,
			finish = "satin",
			fly = { tilt = 34, dive = 52, wag = 1.7, slow = 1.35, stroke = 12, late = 0.75 },
		})
		-- The heart: its notch sits on the tail, its point looks out.
		local line = {}
		for n, p in w.Shape.Outline.heart(if w.far then 0.42 else 0.38) do
			line[n] = { p[1], p[2] }
		end
		w:Put(
			Puff.at(
				Puff.make({
					line = line,
					deep = 0.22,
					rim = 0.3,
					steps = if w.far then {} else { 0.7 },
					colour = c.accent,
				}),
				CFrame.fromMatrix(END + V(-0.03, 0.24, 0.02), V(-1, 0, -0.12).Unit, V(0.1, -1, 0).Unit)
			),
			{ name = "heart", finish = "satin", bind = bind, far = true, thin = if w.far then false else nil }
		)
	end,
}
