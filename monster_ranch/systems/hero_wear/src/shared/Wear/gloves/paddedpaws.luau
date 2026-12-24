--!native
-- Padded Paws: her hands are the paws of a very soft monster: three felt claws and a thumb without one.
-- The paw is her whole hand: that of the kit is left out, it would look out between the claws.
local Egg = require(script.Parent.Parent.Parent.Build.Egg)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local V = Vector3.new

local INK = 0.036

return {
	id = "paddedpaws",
	slot = "gloves",
	name = "Padded Paws",
	set = "tinyterror",
	tier = 2,
	channels = { "main", "second" },
	make = function(w, look)
		local c = w.colours
		local rows = {
			{ -1.5, 0.08, 0.14, 0.14, 0.02 },
			{ -1.47, 0.17, 0.24, 0.24, 0.02 },
			{ -1.39, 0.235, 0.325, 0.325, 0.02 },
			{ -1.28, 0.26, 0.35, 0.35, 0.02 },
			{ -1.08, 0.22, 0.28, 0.28, 0 },
			{ -1.0, 0.17, 0.21, 0.21, 0 },
		}
		local paw = w.Loft.make(rows, {
			sides = if w.far then 6 else 12,
			top = false,
			crisp = 100,
			colour = c.main,
		})
		local options = { on = "arm", bind = "limb", line = INK }
		local function put(name: string, shape: any, drawn: any)
			local more = table.clone(options) :: any
			more.name, more.thin = name, false
			more.tones = { tint = Lay.tone, drawn = Lay.own(w, "arm", drawn) }
			w:Put(shape, more)
		end
		put("paw", paw, function(x, y, _)
			return math.max(-1.36 - y, -x - 0.12, y + 1.17)
		end)
		put(
			"thumb",
			Egg.make(w, {
				{
					at = V(-0.08, -1.31, -0.29),
					r = { 0.115, 0.17, 0.12 },
					turn = CFrame.Angles(math.rad(-14), 0, math.rad(-12)),
				},
			}, { colour = c.main, sides = if w.far then 4 else 8, rings = if w.far then 2 else 4 }),
			function(x, y, _)
				return math.max(-1.4 - y, -x - 0.14)
			end
		)
		local tilt = math.rad(12)
		put(
			"claws",
			Egg.make(w, {
				{
					at = V(0.17, -1.42, 0.2),
					r = { 0.095, 0.165, 0.11 },
					turn = CFrame.Angles(math.rad(-10), 0, tilt),
					top = 0.85,
				},
				{
					at = V(0.23, -1.43, -0.03),
					r = { 0.105, 0.185, 0.13 },
					turn = CFrame.Angles(0, 0, tilt),
					top = 0.85,
				},
				{
					at = V(0.16, -1.42, -0.25),
					r = { 0.095, 0.165, 0.11 },
					turn = CFrame.Angles(math.rad(10), 0, tilt),
					top = 0.85,
				},
			}, { colour = c.second, sides = if w.far then 4 else 8, rings = if w.far then 2 else 4 }),
			function(x, y, _)
				return math.max(-1.51 - y, 0.13 - x)
			end
		)
		w:Cover(
			w.Field.pair(
				w.Field.put(
					w.Field.column(
						{ { -1.7, 0.36, 0.45, 0.45, 0.05 }, { -0.95, 0.3, 0.36, 0.36, 0.02 } },
						0.02
					),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		look.body = look.body or {}
		look.body.gloves = true -- last: a pair that failed leaves her hands
	end,
}
