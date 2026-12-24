--!native
-- Half Asleep: one white glove, on the right hand only, much too large and half pulled off: its fingers hang down empty, its cuff
-- stands open around the middle of her hand. A plum star is sewn on its back.
-- All places come from the shape sketch (build/tailor/nightschool/SKETCH.md).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
local V = Vector3.new

local INK = 0.034

return {
	id = "halfasleep",
	slot = "gloves",
	name = "Half Asleep",
	set = "nightschool",
	tier = 2,
	channels = { "metal", "second" },
	make = function(w)
		local Cut, Loft, mix = w.Cut, w.Loft, w.Colour.mix
		local abs, max = math.abs, math.max
		local c = w.colours
		local white = mix(c.metal, 0xFFFFFF, 0.93)
		-- (Pulled off so far: below the cuff of a sleeve one sees her own hand first.)
		local W = -w.M.upper - w.M.fore - 0.1
		-- Turned as her hand hangs: between the open one and the one at rest.
		local AT = CFrame.Angles(0, math.rad(34), 0)
		local back = AT:Inverse()
		local glove = Loft.make({
			{ W - 0.61, 0.07, 0.12, 0.13 },
			{ W - 0.56, 0.14, 0.215, 0.235 },
			{ W - 0.44, 0.19, 0.262, 0.272 },
			{ W - 0.3, 0.205, 0.262, 0.262 },
			{ W - 0.2, 0.2, 0.245, 0.24 },
			{ W - 0.1, 0.235, 0.285, 0.28 },
			{ W - 0.045, 0.275, 0.33, 0.325 },
			{ W - 0.05, 0.25, 0.305, 0.3 },
			{ W - 0.19, 0.175, 0.21, 0.205 },
		}, {
			sides = if w.far then 9 else 18,
			top = false,
			crisp = 70,
			colour = { white, white, white, white, white, white, white, Lay.tone(Lay.tone(white)) },
		})
		if not w.far then
			-- A stitched hem, the seam of the thumb, the star on its back.
			Cut.split(glove, function(x, y, z, a, _, k)
				if a and k and a * x + k * z < 0 then
					return -0.3
				end
				return 0.0075 - abs(y - W + 0.105)
			end, mix(white, w.ink, 0.55))
			local star = Cut.poly(Cut.star(0.088, 0.46, 5, 8))
			Lay.on(w, glove, function(x, y, z)
				return if x < 0 then -0.3 else star(-z - 0.02, y - W + 0.36)
			end, c.second, 0.016)
		end
		local shade = Lay.own(w, "arm", function(x, y, z)
			local p = back * V(x, y, z)
			return max(-p.X - 0.09, W - 0.5 - y + 0.25 * p.X, 0.03 - abs(y - W + 0.21) - 0.1 * max(p.X, 0))
		end)
		local how = {
			name = "glove",
			on = "arm",
			side = 1,
			at = AT,
			bind = "limb",
			line = INK,
			thin = false,
			far = true,
			tones = { tint = Lay.tone, drawn = shade },
		}
		w:Put(glove, how)
		if w.far then
			return
		end
		-- Five empty fingers: each bends another way.
		local FINGERS = {
			{ V(0.0, W - 0.48, -0.185), V(0.03, W - 0.65, -0.235), V(0.075, W - 0.77, -0.215), 0.135 },
			{ V(0.0, W - 0.52, -0.065), V(0.015, W - 0.72, -0.08), V(-0.035, W - 0.87, -0.12), 0.14 },
			{ V(0.0, W - 0.52, 0.065), V(0.015, W - 0.71, 0.08), V(0.07, W - 0.84, 0.115), 0.14 },
			{ V(0.0, W - 0.48, 0.185), V(0.01, W - 0.63, 0.24), V(-0.03, W - 0.74, 0.245), 0.13 },
			{ V(0.0, W - 0.24, -0.2), V(0.01, W - 0.35, -0.37), V(0.03, W - 0.55, -0.42), 0.17 },
		}
		local fingers = w.Shape.new()
		for n, f in FINGERS do
			local wide = f[4] / 2
			fingers:Add((Sweep.make({
				path = { f[1], f[2], f[3] },
				wide = { wide, wide * 0.98, wide * 1.06, wide * 0.9 },
				sides = 7,
				rings = if n == 5 then 7 else 6,
				ends = { 0, 1 },
				colour = white,
			})), CFrame.identity)
		end
		fingers:Touch()
		local soft = table.clone(how) :: any
		soft.name = "finger"
		soft.tones = {
			tint = Lay.tone,
			drawn = Lay.own(w, "arm", function(x, y, z)
				local p = back * V(x, y, z)
				return max(-p.X - 0.015, W - 0.78 - y + 0.3 * p.X)
			end),
		}
		w:Put(fingers, soft)
	end,
}
