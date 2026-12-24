--!native
-- Goggles for flying into the wind: brass rings, leather that keeps the draught out, a strap around all the hair.
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Band = require(Build.Band)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Ride = require(Build.Ride)
local Small = require(Build.Small)
local Specs = require(Build.Specs)

local ACTS = { { "hat", Vector3.new(0, -0.1, -1.1), Act.nose() } }

return {
	id = "skygoggles",
	slot = "glasses",
	name = "Tailwind Goggles",
	tier = 3,
	channels = { "metal", "second" },
	live = require(Live.Glint)({ spot = "lens", every = 5, size = 0.9, run = true, colour = "metal" }),
	make = function(w)
		Painted(w)
		Act.new(w, ACTS)
		for _, one in
			{
				{ -0.84, 0.12, -1.34 },
				{ -0.4, 0.32, -1.5 },
				{ 0, 0.05, -1.5 },
				{ 0.44, 0.32, -1.5 },
				{ 0.88, 0.12, -1.32 },
			}
		do
			w:Spot("lens", "neck", w.M.head + Vector3.new(one[1], one[2], one[3]))
		end
		local mix = w.Colour.mix
		local brass = w.colours.metal
		local leather = 0x7A4426
		local dark = 0x4A2618
		local at = { 0.46, -0.14 }
		-- The padding first, soft and broad.
		Specs.make(w, {
			outline = Specs.round(0.4, 0.4, 18),
			at = at,
			wide = 0.13,
			deep = 0.2,
			lift = 0.08,
			frame = leather,
			side = dark,
			inside = false,
			bridge = { v = 0, wide = 0.1, rise = 0.02, u = -0.42, colour = leather },
			arms = false,
		})
		Specs.make(w, {
			outline = Specs.round(0.36, 0.36, 19),
			at = at,
			wide = 0.085,
			deep = 0.18,
			lift = 0.2,
			frame = brass,
			side = mix(brass, 0x9A4E08, 0.55),
			gloss = { 100, 160 },
			glossy = 0xFFF6C8,
			screws = 4,
			glass = mix(brass, 0xFFD070, 0.5),
			clear = true,
			glints = { { -0.22, 0.035 }, { -0.14, 0.012 } },
			glint = 0xFFF8E0,
			bridge = false,
			arms = false,
		})
		-- The strap: over the hair, pulled a little tight.
		local FAR = 1.36
		local function height(turn: number): number
			return -0.1 + 0.16 * math.clamp((math.abs(turn) - 50) / 90, 0, 1)
		end
		Press(w, function(a, b, c)
			local turn = math.deg(math.atan2(a, -c))
			local off = math.abs(b - height(turn))
			if off > 0.42 or math.abs(turn) < 48 then
				return -1
			end
			return math.sqrt(a * a + c * c) - FAR + 0.04 - 0.3 * (off / 0.42) ^ 2
		end, true)
		Ride(w, function(top)
			local radius = {}
			for i = 0, 26 do
				local turn = 50 + i * 10
				local a, h = math.rad(turn), height(if turn > 180 then 360 - turn else turn)
				local way = Vector3.new(math.sin(a), h, -math.cos(a))
				radius[i] = top(way, 0.95, 1.95) / way.Magnitude
			end
			local function far(turn: number): number
				local t = math.clamp(((turn % 360) - 50) / 10, 0, 26)
				local i = math.min(math.floor(t), 25)
				local function smooth(k: number): number
					local q = radius[k]
					return math.max(q, ((radius[k - 1] or q) + q + (radius[k + 1] or q)) / 3)
				end
				return smooth(i) + (smooth(i + 1) - smooth(i)) * (t - i)
			end
			local strap, field = Band.make(w, {
				from = 50,
				to = 310,
				top = function(turn)
					return height(if turn > 180 then 360 - turn else turn) + 0.11
				end,
				low = function(turn)
					return height(if turn > 180 then 360 - turn else turn) - 0.11
				end,
				skin = far,
				lift = 0.06,
				step = 13,
				rows = 3,
				colour = leather,
			})
			w.Cut.split(strap, function(_, y, _, _, ny)
				return -0.15 - ny + 0 * y
			end, dark)
			w:Put(strap, {
				name = "strap",
				bind = "neck",
				home = "neck",
				finish = "matt",
				tones = false,
				line = if w.far then false else 0.02,
				thin = 1,
				far = true,
			})
			-- Its buckle, behind on her left.
			local turn = 214
			local a = math.rad(turn)
			local out = Vector3.new(math.sin(a), 0, -math.cos(a))
			local spot = out * (far(turn) + 0.07) + Vector3.new(0, height(360 - turn), 0)
			local place = Small.at(w, spot, CFrame.lookAt(Vector3.zero, out))
			place.name, place.finish, place.tones, place.line, place.far =
				"buckle", "matt", false, 0.018, false
			w:Put(
				Small.slab(w, { { -0.11, -0.15 }, { 0.11, -0.15 }, { 0.11, 0.15 }, { -0.11, 0.15 } }, {
					thick = 0.05,
					rim = 0.36,
					side = mix(brass, 0x9A4E08, 0.55),
					border = brass,
					face = dark,
				}),
				place
			)
			return field
		end)
	end,
}
