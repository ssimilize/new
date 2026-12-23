--!native
--[[
	Skimmer: a dragonfly's four long wings of thin glass with a net of veins and a dark spot at each tip. They hum: at rest
	they shiver now and then, in the flight front and back pair beat against each other, quickly.
]]
local Panel = require(script.Parent.Parent.Parent.Build.Panel)

local V = Vector3.new
local abs = math.abs

local WINGS = {
	{ root = V(0.2, 2.92, 0.78), way = V(1.9, 0.72, 0.72), long = 1, late = 0 },
	{ root = V(0.2, 2.62, 0.76), way = V(1.9, -0.36, 0.66), long = 0.9, late = math.pi * 0.8 },
}

return {
	id = "skimmer",
	slot = "wings",
	name = "Skimmer",
	tier = 3,
	channels = { "glow", "accent", "main" },
	make = function(w)
		local c, mix, soft = w.colours, w.Shape.Colour.mix, w.Bind.soft
		local vein = mix(w.Cut.shade(c.main, 1), 0x1E1C3A, 0.6)
		local thread = mix(vein, mix(c.glow, c.accent, 0.5), 0.5)
		for n, one in WINGS do
			local L = 3.05 * one.long
			local fly = Panel.fly(w, {
				phase = one.late,
				tilt = if n == 1 then 57 else 53,
				spread = 8,
				up = if n == 1 then 2 else -3,
				clap = 16,
				beat = 15,
				slow = 5,
				fold = if n == 1 then 26 else -4,
				seed = n,
			})
			Panel.put(w, {
				name = "skim" .. n,
				root = one.root,
				way = one.way,
				top = { { 0, 0.02 }, { L * 0.3, 0.16 }, { L * 0.62, 0.24 }, { L * 0.88, 0.2 }, { L, 0.02 } },
				bottom = {
					{ 0, -0.02 },
					{ L * 0.2, -0.2 },
					{ L * 0.45, -0.36 },
					{ L * 0.75, -0.4 },
					{ L * 0.93, -0.24 },
					{ L, 0.02 },
				},
				bow = 0.08,
				thick = 0.04,
				cells = { 12, 3 },
				finish = "shine",
				line = 0.03,
				tones = { depth = 0.2, level = 0 },
				-- Thin glass: every part of it throws back another colour.
				colour = function(a, b)
					local t = 0.5 + 0.5 * math.sin(a * 2.6 + b * 4)
					return mix(
						mix(mix(c.glow, c.accent, 0.55 * t), 0xFFFFFF, 0.52),
						c.glow,
						0.35 * soft(0.5, 1, a / L)
					)
				end,
				paint = function(shape, flat, rim)
					w.Cut.split(shape, function(x, y, z)
						local a, b = flat(x, y, z)
						-- The net: cells that lean, finer towards the hem.
						local row = b * 5.5 + 0.5
						local side = a * 2.7 + (row // 1) * 0.5 + b * 1.2
						return 0.011 - math.min(abs(side % 1 - 0.5) / 2.7, abs(row % 1 - 0.5) / 5.5)
					end, thread)
					w.Cut.split(shape, function(x, y, z)
						local a, b = flat(x, y, z)
						local spine = 0.026 - abs(b - 0.1 * a / L * 1.4)
						return math.max(spine, 0.04 - rim(a, b))
					end, vein)
					w.Cut.split(shape, function(x, y, z)
						local a, b = flat(x, y, z)
						return math.min(0.24 - abs(a - L * 0.83), 0.1 - abs(b - 0.13))
					end, c.accent)
				end,
				move = function(i, s)
					-- They hum: a small quick shiver on everything.
					local rest = (s.time + n) % 6
					local hum = math.sin(s.time * 47 + n * 2)
						* (1.6 * s.flat + (if rest < 0.7 then 3 * (0.7 - rest) else 0) * (1 - s.flat))
					return fly(i, s) * w.Move.turn(0, hum, 0)
				end,
			})
		end
	end,
}
