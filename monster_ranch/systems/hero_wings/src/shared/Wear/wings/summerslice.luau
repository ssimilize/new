--!native
--[[
	Summer Slice: two slices of melon a side, one of them bitten. Green rind, white line, red flesh, seven seeds. Nobody
	knows why they fly.
]]
local Panel = require(script.Parent.Parent.Parent.Build.Panel)

local V = Vector3.new

local SLICES = {
	{ root = V(0.26, 3.0, 0.8), way = V(1.7, 1.15, 0.82), r = 1.24, bite = true },
	{ root = V(0.26, 2.5, 0.78), way = V(1.7, -0.42, 0.72), r = 0.94 },
}
local RIND, STRIPE, PALE, RED, SEED = 0x2FA457, 0x1B7A40, 0xF3FFD9, 0xFF4F62, 0x33141F

return {
	id = "summerslice",
	slot = "wings",
	name = "Summer Slice",
	tier = 2,
	channels = {},
	make = function(w)
		local mix = w.Shape.Colour.mix
		for n, one in SLICES do
			local r = one.r
			local top, bottom = {}, {}
			for i = 0, 8 do
				top[i + 1] = { i / 8 * 2 * r, 0.02 }
				local a = math.pi - i / 8 * math.pi
				bottom[i + 1] = { r + math.cos(a) * r, -math.sin(a) * r }
			end
			top[1], bottom[1] = { 0, 0.01 }, { 0, -0.01 }
			if one.bite then
				-- Two teeth out of the upper edge.
				top = {
					{ 0, 0.01 },
					{ r * 0.7, 0.02 },
					{ r * 1.0, 0.02 },
					{ r * 1.06, -0.2 },
					{ r * 1.22, -0.31 },
					{ r * 1.36, -0.2 },
					{ r * 1.5, -0.3 },
					{ r * 1.66, -0.2 },
					{ r * 1.7, 0.02 },
					{ r * 2, 0.02 },
				}
			end
			Panel.put(w, {
				name = "slice" .. n,
				root = one.root,
				way = one.way,
				top = top,
				bottom = bottom,
				bow = 0.03,
				thick = if w.far then 0.12 else 0.2,
				cells = { if one.bite then 18 else 14, 3 },
				finish = "satin",
				line = 0.034,
				tones = { depth = 0.35, shine = 0 },
				colour = RED,
				paint = function(shape, flat)
					local function far(a: number, b: number): number
						return math.sqrt((a - r) ^ 2 + b * b)
					end
					w.Cut.split(shape, function(x, y, z)
						local a, b = flat(x, y, z)
						return 0.42 * r - far(a, b)
					end, mix(RED, 0xFFFFFF, 0.14))
					for _, step in { { 0.19, PALE }, { 0.115, RIND } } do
						w.Cut.split(shape, function(x, y, z)
							local a, b = flat(x, y, z)
							return far(a, b) - r + step[1]
						end, step[2])
					end
					w.Cut.split(shape, function(x, y, z)
						local a, b = flat(x, y, z)
						local turn = math.atan2(b, a - r) / math.pi * 9 % 1
						return math.min(far(a, b) - r + 0.115, 0.1 - math.abs(turn - 0.5) * 0.4)
					end, STRIPE)
					w.Cut.split(shape, function(x, y, z)
						local a, b = flat(x, y, z)
						-- Seeds in two rows, each a drop that points to the middle.
						local d = far(a, b)
						local best = -1
						for row = 1, 2 do
							local at = r * (if row == 1 then 0.66 else 0.4)
							local count = if row == 1 then 5 else 3
							local turn = math.atan2(-b, a - r) / math.pi * count
							local side = (turn % 1 - 0.5) / count * math.pi * d
							local high = d - at
							local half = 0.05 * (1 + 0.5 * math.clamp(high / 0.1, -1, 1))
							best = math.max(best, 1 - math.sqrt((side / half) ^ 2 + (high / 0.1) ^ 2))
						end
						return best * 0.05
					end, SEED)
				end,
				move = Panel.fly(w, {
					phase = if n == 1 then 0 else 0.5,
					tilt = if n == 1 then 57 else 53,
					spread = 6,
					up = if n == 1 then 2 else -4,
					clap = 32,
					beat = 14,
					slow = 9,
					fold = if n == 1 then 24 else -8,
					seed = n * 0.5,
				}),
			})
		end
	end,
}
