--!native
-- Large soft headphones with cat ears that glow, a sleeping face on each side.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Ear = require(Build.Ear)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

local ACTS = {
	{
		"hat",
		V(0, -0.1, 0.02),
		Act.loose({
			much = 0.5,
			at_rest = function(s)
				-- They purr: a tremble that comes and goes, all the time when she is stroked.
				local much = Act.keys(s.time % 7, { { 1, 0 }, { 1.4, 1 }, { 3.6, 1 }, { 4, 0 } })
				local loved = Act.felt(s, "pet", "love", "kiss", "gift")
				if loved and loved < 2.4 then
					much = 1.6
				end
				return CFrame.new(
					0.011 * much * math.sin(s.time * 71),
					0.007 * much * math.sin(s.time * 63 + 1),
					0
				)
			end,
		}),
	},
}

return {
	id = "purrphones",
	slot = "hat",
	name = "Purr Phones",
	set = "streamcat",
	tier = 3,
	channels = { "main", "second", "accent" },
	live = require(Live.Beat)({ every = 1.5, colour = "accent", big = 1.15, sleepy = true }),
	make = function(w)
		Painted(w)
		Act.new(w, ACTS)
		local c, head = w.colours, w.M.head
		-- Hair makes room for the pads and lies under the band.
		Press(w, function(a, b, z)
			local side = math.abs(a)
			if side > 1.06 and (b + 0.16) ^ 2 + (z - 0.04) ^ 2 < 0.27 then
				return side - 1.06
			end
			local off = math.max(math.abs(z - 0.02) - 0.2, 0)
			return if b > 0 and off < 0.12 then math.sqrt(a * a + b * b) - 1.26 - off * 3 else -1
		end)
		local shade = w.Colour.mix(c.main, c.second, 0.3)
		local arch = {}
		for i = 0, 8 do
			local a = math.pi * i / 8
			arch[i + 1] = head + V(math.cos(a) * 1.36, math.sin(a) * 1.46 - 0.12, 0.02)
		end
		local band = Tube.make(
			w,
			{ path = arch, wide = 0.1, flat = 1.9, sides = 8, rings = 18, colour = c.main, up = V(0, 0, 1) }
		)
		w.Cut.split(band, function(x, y)
			local a, b = x - head.X, y - head.Y + 0.12
			return 0.018 - math.abs(math.sqrt((a / 1.36) ^ 2 + (b / 1.46) ^ 2) - 0.985) * 1.4
		end, shade)
		w:Put(
			band,
			{ name = "band", bind = "neck", home = "neck", finish = "matt", line = 0.028, far = true }
		)
		-- A pad: a thick cushion, a dark plate with a sleeping face.
		local pad = Small.disc(w, {
			{ 0.24, 0.3 },
			{ 0.2, 0.42 },
			{ 0.06, 0.47 },
			{ -0.08, 0.45 },
			{ -0.15, 0.38 },
			{ -0.16, 0.34 },
			{ -0.22, 0.3 },
			{ -0.24, 0.2 },
			{ -0.245, 0 },
		}, function(piece)
			return if piece >= 5 then c.second else c.main
		end, 20)
		w.Cut.split(pad, function(x, y, z)
			if z > -0.1 then
				return -0.2
			end
			local best = -1
			for s = -1, 1, 2 do
				-- An eye that is closed: a bow open to above.
				local a, b = x - s * 0.135, y - 0.04
				local far = math.abs(math.sqrt(a * a + b * b) - 0.075)
				best = math.max(best, math.min(0.021 - far, 0.03 - b))
			end
			return best
		end, c.accent)
		for side = -1, 1, 2 do
			local place = Small.at(w, V(1.34 * side, -0.16, 0.04), CFrame.Angles(0, math.rad(-90 * side), 0))
			place.name, place.finish, place.line, place.far = "pad", "matt", 0.03, true
			w:Put(pad, place)
		end
		for side = 1, -1, -2 do
			w:Spot("pad", "neck", head + V(1.6 * side, -0.16, 0.04))
		end
		Ear.put(w, {
			at = { 0.76, 1.04, 0 },
			high = 1,
			wide = 0.98,
			outline = Ear.CAT,
			lean = 17,
			back = 2,
			look = 10,
			colour = c.main,
			inner = c.accent,
			inset = 0.74,
			core = { w.Colour.mix(c.accent, 0xFFFFFF, 0.55), 0.56 },
			tuft = 0,
			deep = 0.08,
			rings = 3,
			stiff = 0.97,
		})
	end,
}
