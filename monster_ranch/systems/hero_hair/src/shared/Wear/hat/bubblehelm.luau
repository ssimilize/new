--!native
-- A space helmet for somebody who wants the first cheese of the moon: a bubble of glass in a white frame, with the ears of a cat.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Ear = require(Build.Ear)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Tube = require(Build.Tube)

local HIGH = 0.3 -- the middle of the bubble over the middle of the head

local ACTS = { { "hat", V(0, HIGH, 0.1), Act.loose({ much = 0.45 }) } }

return {
	id = "bubblehelm",
	slot = "hat",
	name = "Moon Cat Helmet",
	set = "firstcheese",
	tier = 4,
	channels = { "main", "accent" },
	live = require(Live.Breath),
	make = function(w)
		Painted(w)
		Act.new(w, ACTS)
		local c, head = w.colours, w.M.head
		w:Spot("breath", "neck", head + V(0, -0.42, -1.3))
		local mix = w.Colour.mix
		Press(w, function(a, b, z)
			b -= HIGH
			z -= 0.1
			return math.sqrt((a / 1.42) ^ 2 + (b / 1.32) ^ 2 + (z / 1.34) ^ 2) * 1.38 - 1.38
		end)
		-- Turned around the axis from front to back: rows of { z, wide, high }.
		local lay = CFrame.new(head + V(0, HIGH, 0)) * CFrame.Angles(math.rad(90), 0, 0)
		local function turned(rows: any, sides: number, colour: any): any
			local own = {}
			for i, row in rows do
				own[i] = { row[1], math.max(row[2], 0.004), math.max(row[3], 0.004) }
			end
			return w.Shape.new():Add(
				w.Loft.make(own, {
					sides = if w.far then 12 else sides,
					colour = colour,
					crisp = 70,
					bottom = false,
					top = false,
				}),
				lay
			)
		end
		local grey = mix(c.main, 0x9AA3CC, 0.55)
		local frame = turned({
			{ 0.583, 1.45, 1.25 },
			{ 0.537, 1.5, 1.31 },
			{ 0.522, 1.58, 1.38 },
			{ 0.545, 1.64, 1.43 },
			{ 0.594, 1.655, 1.445 },
			{ 0.645, 1.61, 1.41 },
			{ 0.683, 1.5, 1.32 },
			{ 0.698, 1.39, 1.23 },
			{ 0.69, 1.31, 1.16 },
			{ 0.652, 1.29, 1.14 },
		}, 34, c.main)
		w.Cut.split(frame, function(x, y, z)
			local a, b, k = x - head.X, y - head.Y - HIGH, z - head.Z
			return (-0.75 * b - 0.35 * a + 0.12 * k - 0.62) * 0.6
		end, grey)
		w:Put(frame, {
			name = "frame",
			bind = "neck",
			home = "neck",
			finish = "matt",
			tones = false,
			line = 0.034,
			far = true,
		})
		-- The glass: before her face, and a round window behind.
		local function bubble(from: number, long: number, wide: number, high: number, many: number): any
			local rows = {}
			for i = 0, many do
				local a = math.pi / 2 * i / many
				rows[i + 1] = { from + long * math.sin(a), wide * math.cos(a), high * math.cos(a) }
			end
			return turned(rows, 20, 0xCFE8FF)
		end
		if not w.far then
			w:Put(
				bubble(0.46, -1.78, 1.5, 1.31, 7),
				{ name = "glass", bind = "neck", home = "neck", finish = "glass", line = false, far = false }
			)
			w:Put(
				bubble(0.78, 0.76, 1.33, 1.18, 4),
				{ name = "glass", bind = "neck", home = "neck", finish = "glass", line = false, far = false }
			)
		end
		-- What makes glass of it: a soft light above, a small one beside it, a pale edge on the other side.
		local function on(degrees: number, up: number, more: number): (Vector3, Vector3)
			local a, e = math.rad(degrees), math.rad(up)
			local way = V(math.sin(a) * math.cos(e), math.sin(e), -math.cos(a) * math.cos(e))
			local p = V(way.X * (1.5 + more), HIGH + way.Y * (1.31 + more), 0.46 + way.Z * (1.78 + more))
			return p, V(way.X / 1.5, way.Y / 1.31, way.Z / 1.78).Unit
		end
		local function light(degrees: number, up: number, wide: number, high: number, turn: number)
			local outline = {}
			for i = 0, 11 do
				local a = math.pi * 2 * i / 12
				outline[i + 1] = { math.cos(a) * wide, math.sin(a) * high }
			end
			local p, out = on(degrees, up, 0.012)
			local plate = Small.plate(
				w,
				outline,
				{ rings = 2, middle = { 0, 0 }, colour = 0xFFFFFF, thick = 0.03, back = false }
			)
			local place =
				Small.at(w, p, CFrame.lookAt(Vector3.zero, out) * CFrame.Angles(0, 0, math.rad(turn)))
			place.name, place.finish, place.line, place.far = "light", "night", false, false
			w:Put(plate, place)
		end
		light(38, 40, 0.3, 0.17, 38)
		light(60, 20, 0.09, 0.07, 30)
		local arc = {}
		for i = 0, 8 do
			local a = math.rad(-62 + 100 * i / 8)
			arc[i + 1] = head + V(-1.4 * math.cos(a), HIGH + 1.22 * math.sin(a), 0.02)
		end
		w:Put((Tube.make(w, {
			path = arc,
			wide = { 0.01, 0.09, 0.13, 0.12, 0.08, 0.01 },
			sides = 6,
			rings = 14,
			flat = 0.4,
			up = V(0, 0, 1),
			colour = 0xB9DBFA,
		})), { name = "gleam", bind = "neck", home = "neck", finish = "clear", line = false, far = false })
		-- The round edge of the glass above her hair: from the side it shows that this is a bubble.
		if not w.far then
			local before, behind = {}, {}
			for i = 0, 6 do
				before[i + 1] = head + (on(0, 34 + 56 * i / 6, 0.01))
				local a = math.rad(78 - 150 * i / 6)
				behind[i + 1] = head + V(0, HIGH + 1.19 * math.sin(a), 0.78 + 0.77 * math.cos(a))
			end
			for _, seam in { before, behind } do
				w:Put(
					(
						Tube.make(w, {
							path = seam,
							wide = { 0.03, 0.1, 0.115, 0.1, 0.03 },
							sides = 6,
							rings = 9,
							flat = 0.02, -- a ribbon on edge: the round of the glass from the side, nothing from behind or before
							up = Vector3.xAxis,
							colour = mix(c.main, 0xE4F2FF, 0.35),
						})
					),
					{
						name = "seam",
						bind = "neck",
						home = "neck",
						finish = "matt",
						line = false,
						far = false,
						tones = false,
					}
				)
			end
		end
		Ear.put(w, {
			at = { 0.98, 1.31, 0.58 },
			high = 0.8,
			wide = 0.86,
			outline = Ear.CAT,
			lean = 17,
			back = 0,
			look = 8,
			colour = c.main,
			inner = c.accent,
			inset = 0.66,
			tuft = 0,
			deep = 0.1,
			thick = 0.2,
			rings = 3,
			stiff = 1,
		})
	end,
}
