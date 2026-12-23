--!native
--[[
	Rose Window: a butterfly of coloured glass in lead. The panes lie in rings round the root like in the window of a large old
	church, no two neighbours alike, and light comes through them.
]]
local Butterfly = require(script.Parent.Parent.Parent.Build.Butterfly)

-- Rings: where they end; how many panes to the half circle
local RINGS = { { 0.62, 3.2 }, { 1.2, 5.4 }, { 1.85, 8.2 }, { 9, 11.5 } }

local function pane(a: number, b: number): (number, number, number)
	local far, turn = math.sqrt(a * a + b * b), math.atan2(b, a) / math.pi
	local n = 1
	while far > RINGS[n][1] do
		n += 1
	end
	local at = (turn + 1) * RINGS[n][2] + n * 0.37
	local edge = math.min(math.abs(at % 1 - 0.5) - 0, 0.5)
	-- How far the lead is: to the side, and along.
	local side = (0.5 - edge) * far * math.pi / RINGS[n][2]
	local along = math.min(RINGS[n][1] - far, if n > 1 then far - RINGS[n - 1][1] else 1)
	return n, at // 1, math.min(side, along)
end

return {
	id = "rosewindow",
	slot = "wings",
	name = "Rose Window",
	tier = 4,
	channels = { "accent", "glow", "second", "hair", "metal", "main" },
	make = function(w)
		local c, mix = w.colours, w.Shape.Colour.mix
		local lead = mix(w.Cut.shade(c.metal, 1), 0x1A1626, 0.72)
		local glass = {
			mix(c.accent, 0xFFFFFF, 0.12),
			mix(c.glow, 0xFFFFFF, 0.1),
			mix(c.hair, 0xFFFFFF, 0.3),
			mix(c.main, 0xFFFFFF, 0.3),
		}
		local marks: any = {}
		for n = 1, 3 do
			table.insert(marks, {
				function(a, b)
					local ring, at = pane(a, b)
					return if (at * 2 + ring * 3) % 4 == n then 1 else -1
				end,
				glass[n + 1],
			})
		end
		-- A light in the middle of every pane.
		table.insert(marks, {
			function(a, b)
				local _, _, edge = pane(a, b)
				return edge - 0.115
			end,
			mix(c.second, 0xFFFFFF, 0.55),
		})
		table.insert(marks, {
			function(a, b, rim)
				local _, _, edge = pane(a, b)
				return math.max(0.026 - edge, 0.07 - rim)
			end,
			lead,
		})
		Butterfly.put(
			w,
			{ name = "rose", colour = glass[1], marks = marks, tones = { depth = 0.35 }, clap = 32 }
		)
	end,
}
