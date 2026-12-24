--!native
-- One pane from temple to temple, night above and a bright sea below, with light running through it.
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Band = require(Build.Band)
local Painted = require(Build.Painted)
local Small = require(Build.Small)

local ACTS = { { "hat", Vector3.new(0, -0.1, -1.1), Act.nose() } }

return {
	id = "neonvisor",
	slot = "glasses",
	name = "Night Drive Visor",
	tier = 4,
	channels = { "glow", "main" },
	live = require(Live.Visor),
	make = function(w)
		Painted(w)
		Act.new(w, ACTS)
		for _, one in { { 1.36, -0.08, -0.36 }, { -1.36, -0.08, -0.36 } } do
			w:Spot("pod", "neck", w.M.head + Vector3.new(one[1], one[2], one[3]))
		end
		for i = -5, 5 do
			local turn = i * 12
			local a = math.rad(turn)
			local far = Band.head(w, turn, 0.1) + 0.27
			w:Spot(
				"rim",
				"neck",
				w.M.head
					+ Vector3.new(
						math.sin(a) * far,
						0.215 - 0.1 * (math.abs(turn) / 66) ^ 3,
						-math.cos(a) * far
					)
			)
		end
		local mix = w.Colour.mix
		local glow = w.colours.glow
		local night = mix(glow, 0x0A0830, 0.86)
		local EDGE = 66
		local function top(turn: number): number
			local t = math.abs(turn) / EDGE
			return 0.2 - 0.1 * t ^ 3
		end
		local function low(turn: number): number
			local t = math.abs(turn) / EDGE
			-- A notch for the nose, then low over the cheeks, up to the ears.
			return -0.52 + 0.14 * math.max(1 - math.abs(turn) / 13, 0) + 0.3 * t ^ 2.4
		end
		local pane = Band.make(w, {
			from = -EDGE,
			to = EDGE,
			top = top,
			low = low,
			lift = 0.17,
			round = 0.16,
			step = 6.6,
			rows = 5,
			colour = night,
		})
		local head = w.M.head
		local cut = w.Cut.split
		pane:Paint(function(x, y, z)
			local turn = math.deg(math.atan2(x - head.X, -(z - head.Z)))
			local t = math.clamp((top(turn) - (y - head.Y)) / (top(turn) - low(turn)), 0, 1)
			return mix(night, glow, math.clamp(t * 1.25 - 0.3, 0, 1) ^ 1.5 * 0.92)
		end)
		local function place(x: number, y: number, z: number): (number, number)
			return math.deg(math.atan2(x - head.X, -(z - head.Z))), y - head.Y
		end
		-- Lines of light, shorter the lower they lie.
		local bright = mix(glow, 0xFFFFFF, 0.6)
		for i, high in { 0.02, -0.12, -0.26 } do
			cut(pane, function(x, y, z)
				local turn, b = place(x, y, z)
				return math.min(0.017 - math.abs(b - high), (54 - i * 9 - math.abs(turn + 4)) * 0.01)
			end, bright)
		end
		-- One broad glint.
		cut(pane, function(x, y, z)
			local turn, b = place(x, y, z)
			local a = turn / 57
			return math.max(0.05 - math.abs(a + 0.5 - b * 0.55), 0.016 - math.abs(a + 0.38 - b * 0.55))
		end, mix(glow, 0xFFFFFF, 0.86))
		w:Put(pane, {
			name = "pane",
			bind = "neck",
			home = "neck",
			finish = "matt",
			tones = false,
			line = 0.026,
			far = true,
		})
		-- The rim of light above it.
		local rim = Band.make(w, {
			from = -EDGE,
			to = EDGE,
			top = function(turn)
				return top(turn) + 0.05
			end,
			low = function(turn)
				return top(turn) - 0.03
			end,
			lift = 0.21,
			round = 0.5,
			step = 8,
			rows = 2,
			colour = 0xFFFFFF,
		})
		w:Put(rim, { name = "rim", bind = "neck", home = "neck", finish = "glow", line = false, far = true })
		-- A white pod over each ear, with a lamp in it.
		for hand = 1, -1, -2 do
			local turn = 74 * hand
			local a = math.rad(turn)
			local out = Vector3.new(math.sin(a), 0, -math.cos(a))
			local spot = out * (Band.head(w, turn, -0.08) + 0.12) + Vector3.new(0, -0.08, 0)
			local at = Small.at(w, spot, CFrame.lookAt(Vector3.zero, out))
			at.name, at.finish, at.tones, at.line, at.far = "pod", "matt", false, 0.026, true
			local shell = mix(w.colours.main, 0xFFFFFF, 0.8)
			w:Put(
				Small.disc(w, {
					{ 0.14, 0.27 },
					{ -0.02, 0.29 },
					{ -0.09, 0.24 },
					{ -0.11, 0.15 },
					{ -0.08, 0.13 },
					{ -0.08, 0 },
				}, function(row)
					return if row >= 5
						then bright
						elseif row >= 4 then night
						elseif row == 1 then mix(shell, 0x8C88B8, 0.5)
						else shell
				end, 12),
				at
			)
		end
	end,
}
