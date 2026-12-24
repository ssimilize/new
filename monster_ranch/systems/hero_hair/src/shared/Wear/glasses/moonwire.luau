--!native
-- Very round, very thin: a scholar's glasses with a chain, and a small moon on each side of it.
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Band = require(Build.Band)
local Painted = require(Build.Painted)
local Small = require(Build.Small)
local Specs = require(Build.Specs)
local Tube = require(Build.Tube)

local ACTS = { { "hat", Vector3.new(0, -0.1, -1.1), Act.nose() } }

return {
	id = "moonwire",
	slot = "glasses",
	name = "Moon Wire",
	tier = 2,
	channels = { "metal" },
	live = require(Live.Glint)({ spot = "lens", every = 4.6, size = 0.72, run = true, colour = "metal" }),
	make = function(w)
		Painted(w)
		Act.new(w, ACTS)
		for _, one in
			{
				{ -0.86, 0.1, -1.24 },
				{ -0.4, 0.26, -1.42 },
				{ 0, 0.02, -1.44 },
				{ 0.44, 0.26, -1.42 },
				{ 0.9, 0.1, -1.22 },
			}
		do
			w:Spot("lens", "neck", w.M.head + Vector3.new(one[1], one[2], one[3]))
		end
		local mix = w.Colour.mix
		local gold = w.colours.metal
		local shade = mix(gold, 0xB8640C, 0.55)
		Specs.make(w, {
			outline = Specs.round(0.44, 0.44, 23),
			at = { 0.48, -0.17 },
			wide = 0.036,
			deep = 0.05,
			lift = 0.13,
			bend = 0.45,
			frame = gold,
			side = shade,
			line = 0.016,
			glass = 0xE8F6FF,
			clear = true,
			glints = { { -0.25, 0.035 }, { -0.16, 0.012 } },
			bridge = { v = 0.08, wide = 0.028, rise = 0.05 },
			arms = { v = 0.08, wide = 0.026, colour = gold },
		})
		if w.far then
			return
		end
		local moon = {}
		for i = 0, 7 do
			local a = math.rad(40 + i * 280 / 7)
			moon[i + 1] = { math.cos(a) * 0.085, math.sin(a) * 0.085 }
		end
		for i = 0, 4 do
			local a = math.rad(320 - i * 280 / 5)
			table.insert(moon, { math.cos(a) * 0.058 + 0.04, math.sin(a) * 0.058 })
		end
		for hand = 1, -1, -2 do
			local function spot(turn: number, high: number, off: number): Vector3
				local a = math.rad(turn * hand)
				local far = Band.head(w, turn * hand, math.max(high, -0.7)) + off
				return Vector3.new(math.sin(a) * far, high, -math.cos(a) * far)
			end
			local head = w.M.head
			local low = spot(74, -0.62, 0.2)
			w:Put((Tube.make(w, {
				path = {
					head + spot(58, -0.09, 0.12),
					head + spot(62, -0.36, 0.18),
					head + low,
					head + spot(100, -0.62, 0.16),
					head + spot(124, -0.36, 0.1),
				},
				wide = 0.014,
				sides = 3,
				rings = 9,
				colour = gold,
			})), {
				name = "chain",
				bind = "neck",
				home = "neck",
				finish = "matt",
				tones = false,
				line = false,
				far = false,
			})
			local place =
				Small.at(w, low + Vector3.new(0, -0.09, 0), CFrame.Angles(0, math.rad(-52 * hand), 0))
			place.name, place.finish, place.tones, place.line, place.far = "moon", "matt", false, false, false
			w:Put(
				Small.slab(w, moon, {
					thick = 0.05,
					rim = 0.2,
					side = shade,
					border = gold,
					face = gold,
					middle = { -0.045, 0 },
				}),
				place
			)
		end
	end,
}
