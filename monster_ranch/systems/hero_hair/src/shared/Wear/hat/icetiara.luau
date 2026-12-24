--!native
-- A tiara of cut ice: tall crystals in a fan over the brow, small ones at their feet, every face in another light.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Tube = require(Build.Tube)

-- The awakening breaks the tall stones out of the band: they hang in the air over her brow, each by itself, and come home.
local function stone(i: number, turn: number): any
	local a = math.rad(turn)
	local out = V(math.sin(a), 0, -math.cos(a) * 0.4)
	return {
		"stone" .. i,
		V(math.sin(a) * 1.05, 1.4, -math.cos(a) * 0.9),
		function(s, own)
			local up = Act.spring(own, i, s.lift, 6 + i * 0.6, 0.4, s.dt)
			local ring =
				Act.spring(own, "ring" .. i, math.clamp(math.abs(s.jolt.Y) * 0.02, 0, 5), 24 + i, 0.1, s.dt)
			return CFrame.new(
				out * (0.24 * up) + V(0, up * (0.42 + 0.09 * math.sin(s.time * 2.6 + i * 1.3)), 0)
			) * CFrame.Angles(
				math.rad(ring),
				math.rad(14 * up * math.sin(s.time * 1.7 + i)),
				math.rad(-0.2 * turn * up)
			)
		end,
		"hat",
	}
end
local ACTS = {
	{ "hat", V(0, 0.9, 0), Act.loose({ much = 0.35 }) },
	stone(1, 0),
	stone(2, 19),
	stone(3, -19),
	stone(4, 37),
	stone(5, -37),
}

return {
	id = "icetiara",
	slot = "hat",
	name = "Tiara of Cut Ice",
	set = "gemqueen",
	tier = 4,
	channels = { "metal", "accent", "glow" },
	live = require(Live.Glint)({ spot = "stone", every = 2.2, size = 0.95, colour = "metal" }),
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		local c, head = w.colours, w.M.head
		local mix = w.Colour.mix
		local clear = mix(c.metal, 0xFFFFFF, 0.55)
		-- One light for each face, as glass breaks it.
		local FACES = {
			0xFFFFFF,
			mix(c.metal, 0xC4BDEE, 0.55),
			mix(clear, 0xFFFFFF, 0.5),
			mix(c.accent, clear, 0.72),
			mix(c.metal, 0xDAD6F6, 0.6),
			mix(c.glow, clear, 0.82),
		}
		local function crystal(high: number, wide: number, seed: number): any
			return w.Loft.make({
				{ -0.3 * high, wide * 0.1 },
				{ 0.32 * high, wide },
				{ 0.46 * high, wide * 0.9 },
				{ 0.8 * high, 0.006 },
			}, {
				sides = if w.far then 4 else 6,
				crisp = 1,
				bottom = true,
				top = false,
				colour = function(row, degrees)
					return FACES[(math.floor(degrees / 60 + 0.5) * 2 + row * 3 + seed) % #FACES + 1]
				end,
			})
		end
		-- turn around her head, height of the foot, how high, how wide, how much it leans out
		local STONES = {
			{ 0, 1.24, 0.98, 0.27, 0 },
			{ 19, 1.22, 0.7, 0.21, 17 },
			{ -19, 1.22, 0.7, 0.21, -17 },
			{ 37, 1.12, 0.6, 0.19, 40 },
			{ -37, 1.12, 0.6, 0.19, -40 },
			{ 53, 0.98, 0.42, 0.14, 60 },
			{ -53, 0.98, 0.42, 0.14, -60 },
			{ 10, 1.14, 0.38, 0.125, 9, 1 },
			{ -10, 1.14, 0.38, 0.125, -9, 1 },
			{ 28, 1.08, 0.36, 0.12, 28, 1 },
			{ -28, 1.08, 0.36, 0.12, -28, 1 },
		}
		local function foot(turn: number, high: number, more: number): Vector3
			local a = math.rad(turn)
			return head + V(math.sin(a) * (1.0 + more), high, -math.cos(a) * (0.86 + more) + 0.06)
		end
		Press(w, function(a, b, z)
			-- The hair lies under the band and stays behind the stones.
			if z > 0.1 or b < 0.7 then
				return -1
			end
			return math.sqrt(a * a + (b - 0.2) ^ 2 + (z - 0.06) ^ 2) - 1.2
		end, true)
		for i, one in STONES do
			if w.far and one[6] then
				continue
			end
			if not one[6] then
				local lean = math.rad(one[5])
				w:Spot(
					"stone",
					"neck",
					foot(one[1], one[2] + one[3] * 0.62 * math.cos(lean), 0.1)
						+ V(math.sin(lean) * one[3] * 0.6, 0, 0)
				)
			end
			local shape = w.Shape.new():Add(
				crystal(one[3], one[4], i),
				CFrame.new(foot(one[1], one[2], if one[6] then 0.13 else 0))
					* CFrame.Angles(0, math.rad(-one[1]), 0)
					* CFrame.Angles(math.rad(10), 0, math.rad(-one[5]))
			)
			w:Put(shape, {
				name = "crystal",
				bind = if i <= 5 then act["stone" .. i] else "neck",
				home = "neck",
				finish = "satin",
				tones = false,
				line = 0.024,
				far = true,
			})
		end
		-- The band they stand on.
		local path = {}
		for i = -4, 4 do
			local t = i * 20
			path[i + 5] = foot(t, 1.2 - 0.2 * (i / 4) ^ 2 - 0.12 * (i / 4) ^ 4, 0.04)
		end
		w:Put(
			(
				Tube.make(
					w,
					{ path = path, wide = 0.065, sides = 6, rings = 14, colour = mix(c.metal, 0xA9B4DC, 0.5) }
				)
			),
			{ name = "band", bind = "neck", home = "neck", finish = "shine", line = 0.022, far = false }
		)
	end,
}
