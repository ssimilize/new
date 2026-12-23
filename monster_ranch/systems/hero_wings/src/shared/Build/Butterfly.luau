--!native
--[[
	Butterfly: the four wings of one, drawn on flat ground (Panel); a pattern is a short list of rules.

		Butterfly.put(w, {
			name      "monarch"
			colour    a number or fn(a, b, which) -> number: the ground; which = 1 fore wing, 2 hind wing
			marks     { { fn(a, b, rim, which) -> number (inside > 0), colour } ... }: painted one over the other; `rim` = studs to
			          the edge; the wings are 2.6 and 2.05 long, `a` runs from the root to the tip, `b` upwards
			tails     true: the hind wings end in a tail like those of a swallow
			size      1.16: how large; the rules reckon as if it were 1
			finish "shine", line 0.03, clap 40, beat 11, slow 15
		})
		Butterfly.veins(a, b, which, wide?) -> number      the ribs of its wings, > 0 on them
]]
local Panel = require(script.Parent.Panel)

local V = Vector3.new
local abs = math.abs

type Any = any

local Butterfly = {}

local WINGS = {
	{
		root = V(0.22, 2.86, 0.82),
		way = V(1.75, 1.18, 0.82),
		top = { { 0, 0.01 }, { 0.7, 0.3 }, { 1.5, 0.45 }, { 2.2, 0.4 }, { 2.6, 0.08 } },
		bottom = {
			{ 0, -0.01 },
			{ 0.5, -0.34 },
			{ 1.1, -0.82 },
			{ 1.75, -0.98 },
			{ 2.3, -0.68 },
			{ 2.6, 0.08 },
		},
	},
	{
		root = V(0.22, 2.56, 0.78),
		way = V(1.6, -0.86, 0.7),
		top = { { 0, 0.01 }, { 0.45, 0.42 }, { 1.05, 0.68 }, { 1.65, 0.56 }, { 2.05, 0.04 } },
		bottom = { { 0, -0.01 }, { 0.45, -0.3 }, { 1.0, -0.56 }, { 1.6, -0.48 }, { 2.05, 0.04 } },
	},
}
local TAIL = {
	top = {
		{ 0, 0.01 },
		{ 0.45, 0.42 },
		{ 1.05, 0.68 },
		{ 1.62, 0.5 },
		{ 1.86, 0.02 },
		{ 2.2, -0.36 },
		{ 2.52, -0.62 },
	},
	bottom = {
		{ 0, -0.01 },
		{ 0.45, -0.3 },
		{ 1.0, -0.56 },
		{ 1.5, -0.55 },
		{ 1.86, -0.44 },
		{ 2.2, -0.62 },
		{ 2.52, -0.62 },
	},
}
local RIBS = { { 6, -9, -24, -38 }, { 36, 19, 2, -15 } }
local slopes: any = { {}, {} }
for which, list in RIBS do
	for n, degrees in list do
		slopes[which][n] = { math.cos(math.rad(degrees)), math.sin(math.rad(degrees)) }
	end
end

function Butterfly.veins(a: number, b: number, which: number, wide: number?): number
	local best = 9
	for _, s in slopes[which] do
		best = math.min(best, abs(a * s[2] - b * s[1]))
	end
	return (wide or 0.022) - best
end

local function large(line: any, size: number): any
	local list = {}
	for n, p in line do
		list[n] = { p[1] * size, p[2] * size }
	end
	return list
end

function Butterfly.put(w: Any, o: Any)
	local colour = o.colour
	for which, one in WINGS do
		local form = if which == 2 and o.tails then TAIL else one
		Panel.put(w, {
			name = o.name .. which,
			root = one.root,
			way = one.way,
			top = large(form.top, o.size or 1.16),
			bottom = large(form.bottom, o.size or 1.16),
			bow = 0.13,
			thick = 0.055,
			cells = { 12, 4 },
			finish = o.finish or "shine",
			line = o.line or 0.032,
			tones = o.tones or { depth = 0.45 },
			colour = if type(colour) == "function"
				then function(a, b)
					return colour(a / (o.size or 1.16), b / (o.size or 1.16), which)
				end
				else colour,
			paint = function(shape, flat, rim)
				for _, mark in o.marks do
					local rule = mark[1]
					w.Cut.split(shape, function(x, y, z)
						local a, b = flat(x, y, z)
						local size = o.size or 1.16
						return rule(a / size, b / size, rim(a, b) / size, which) * size
					end, mark[2])
				end
			end,
			move = Panel.fly(w, {
				phase = if which == 1 then 0 else 0.45,
				tilt = if which == 1 then 56 else 52,
				spread = 10,
				up = if which == 1 then 3 else -4,
				clap = o.clap or 40,
				beat = o.beat or 11,
				slow = o.slow or 15,
				fold = if which == 1 then 24 else -8,
				seed = which * 0.4,
			}),
		})
	end
end

return Butterfly
