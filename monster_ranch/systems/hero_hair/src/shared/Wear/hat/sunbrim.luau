--!native
-- Straw, a teal ribbon that flies behind her, and the biggest sunflower of the field.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live

local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)

local Small = require(Build.Small)

-- The sunflower, on her left.
local LIE = CFrame.Angles(math.rad(6), 0, math.rad(3))
local TURN = math.rad(-38)
local OUT = V(math.sin(TURN), 0.5, -math.cos(TURN)).Unit
local FROM = V(math.sin(TURN) * 1.6, 1.27, -math.cos(TURN) * 1.62)
local FLOWER = LIE * CFrame.lookAt(FROM, FROM + OUT)

local ACTS = {
	{ "hat", V(0, 0.6, 0.08), Act.loose({ much = 1.2 }) },
	{
		-- It looks for the sun, nods when it has found it, and whirls when she catches a star.
		"flower",
		FLOWER.Position,
		function(s, own)
			local t = s.time
			local spin = 9 * math.sin(t * 0.9)
			local got = Act.felt(s, "star", "ring", "gift")
			if got then
				spin += Act.keys(got, { { 0, 0 }, { 0.9, 330 }, { 1.2, 368 }, { 1.45, 360 } })
			end
			own.wheel = (own.wheel or 0) + s.dt * 14 * math.clamp((s.speed - 14) / 20, 0, 1) * 30
			local turn = CFrame.Angles(
				math.rad(7 * math.sin(t * 0.7 + 1)),
				math.rad(9 * math.sin(t * 0.53)),
				math.rad(spin + own.wheel)
			)
			local around = FLOWER.Rotation
			return around * turn * around:Inverse()
		end,
		"hat",
	},
}

return {
	id = "sunbrim",
	slot = "hat",
	name = "Sunflower Straw Hat",
	tier = 3,
	channels = { "second" },
	live = require(Live.Bee),
	make = function(w)
		Painted(w)
		local act = Act.new(w, ACTS)
		w:Spot("crown", "neck", w.M.head + V(0, 1.75, 0))
		if not w.far then
			w:Spot("flower", act.chain, w.M.head + FLOWER.Position, 2)
		end
		local mix = w.Colour.mix
		local straw, shade, light = 0xF7CF7A, 0xD69A48, 0xFFE9B4
		local teal = mix(w.colours.second, 0x2BB6B0, 0.72)
		local cut = w.Cut.split
		local lie = LIE
		local back = lie:Inverse()
		local form = w.Field.egg(0, 0.5, 0.08, 1.52, 1.26, 1.5)
		Press(w, function(a, b, c)
			local p = back * V(a, b, c)
			return if p.Y < 0.42 then -1 else form(p.X, p.Y, p.Z) + 0.12
		end)
		-- Crown and brim in one: from under the brim, around its edge, to the top.
		local rows = {
			{ 0.62, 1.34 },
			{ 0.56, 1.7 },
			{ 0.5, 2.06 },
			{ 0.46, 2.42 },
			{ 0.51, 2.45 },
			{ 0.58, 2.1 },
			{ 0.66, 1.76 },
			{ 0.76, 1.54 },
			{ 1.02, 1.47 },
			{ 1.3, 1.31 },
			{ 1.56, 1.02 },
			{ 1.72, 0.62 },
			{ 1.77, 0.01 },
		}
		local function far(row: number): number
			return math.clamp((rows[math.clamp(math.floor(row + 0.5), 1, #rows)][2] - 1.54) / 0.9, 0, 1)
		end
		local function waves(turn: number): number
			local a = math.rad(turn)
			-- Up over the face, down at the sides, and one soft wave more.
			return 0.09 * math.sin(3 * a + 0.6) + 0.14 * math.cos(a) - 0.1 * math.cos(2 * a) + 0.12
		end
		local hat = w.Loft.make(rows, {
			sides = if w.far then 12 else 30,
			colour = function(row)
				return if row <= 3 then shade else straw
			end,
			crisp = 100,
			bottom = false,
			top = false,
			lift = function(turn, row)
				return waves(turn) * far(row) ^ 1.4
			end,
		})
		local function flat(x: number, z: number): number
			return math.sqrt(x * x + z * z)
		end
		-- The weave: rings, and between them short slanting strokes.
		cut(hat, function(x, y, z, _, ny)
			local r = flat(x, z)
			local s = if r > 1.56 then r else 1.56 + (y - 0.76) * 1.02
			local ring = 0.012 - math.abs((s + 0.05) % 0.2 - 0.1)
			return if ny < -0.2 then ring - 0.002 else ring
		end, mix(straw, shade, 0.62))
		cut(hat, function(x, y, z, _, ny)
			if ny < -0.2 then
				return -1
			end
			local r = flat(x, z)
			local s = if r > 1.56 then r else 1.56 + (y - 0.76) * 1.02
			local n, t = math.floor((s + 0.05) / 0.2 + 0.5), ((s + 0.05) / 0.2 + 0.5) % 1 - 0.5
			local turn = math.deg(math.atan2(x, -z)) / 360 * 30 + n * 0.37
			local which = math.floor(turn)
			-- Not everywhere: only where straw crosses.
			local some = math.sin(which * 12.9 + n * 7.7) * 43758.5 % 1
			return if some > 0.34
				then -1
				else math.min(
					0.01 - math.abs((turn % 1 - 0.5) * 0.2 * r - t * 0.1),
					(0.32 - math.abs(t)) * 0.2
				)
		end, mix(straw, shade, 0.75))
		-- Shade of the crown on the brim, and light where the lamp stands.
		cut(hat, function(x, y, z, _, ny)
			local r = flat(x, z)
			if ny < -0.2 then
				return -1
			end
			if r > 1.56 then
				return math.min(0.24 - math.abs(r - 1.6), (0.7 * x + 0.4 * z - 0.2) * 0.3)
			end
			return (0.7 * x - 0.44 * (y - 1) + 0.36 * z - 0.98) * 0.8
		end, mix(straw, shade, 0.8))
		cut(hat, function(x, y, z, _, ny)
			local r = flat(x, z)
			local turn = math.deg(math.atan2(x, -z))
			local edge = math.min(0.035 - math.abs(r - 2.33), (46 - math.abs(turn + 42)) * 0.02)
			local top = 0.15 - math.sqrt((x + 0.5) ^ 2 * 0.5 + (y - 1.5) ^ 2 * 2 + math.max(z + 0.4, 0) ^ 2)
			return if ny < 0 then -1 else math.max(edge, top)
		end, light)
		local own = Small.at(w, V(0, 0, 0), lie)
		own.name, own.finish, own.tones, own.line, own.far = "hat", "matt", false, 0.034, true
		w:Put(hat, own)
		-- The ribbon.
		local band = w.Loft.make(
			{ { 0.73, 1.6 }, { 0.75, 1.63 }, { 0.98, 1.54 }, { 1.12, 1.46 }, { 1.13, 1.42 } },
			{
				sides = if w.far then 12 else 22,
				colour = teal,
				crisp = 60,
				bottom = false,
				top = false,
			}
		)
		cut(band, function(x, y, z)
			return (0.7 * x - 0.3 * (y - 1) + 0.36 * z - 0.9) * 0.8
		end, mix(teal, 0x1A4A8A, 0.45))
		cut(band, function(x, y, z)
			return math.min(0.02 - math.abs(y - 1.04), -0.7 * x - 0.6 * z - 0.6)
		end, mix(teal, 0xFFFFFF, 0.55))
		local tie = Small.at(w, V(0, 0, 0), lie)
		tie.name, tie.finish, tie.tones, tie.line, tie.far = "ribbon", "matt", false, 0.026, true
		w:Put(band, tie)
		local head = w.M.head
		for hand = 1, -1, -2 do
			local from = head + lie * V(0.1 * hand, 0.92, 1.56)
			local way = {
				from,
				from + V(0.12 * hand, -0.02, 0.42),
				from + V(0.26 * hand, -0.3, 0.86),
				from + V(0.3 * hand, -0.82, 1.02),
				from + V(0.44 * hand, -1.34, 1.08),
			}
			local flies = Act.swing(w, {
				path = way,
				name = "ribbon",
				bones = 3,
				from = 0.18,
				stiff = 0.24,
				damp = 0.35,
				heavy = 0.45,
				wind = 1.5,
			})
			local shape = w.Lock.make({
				path = way,
				wide = { 0.1, 0.17, 0.2, 0.21, 0.2 },
				thick = 0.2,
				flat = true,
				out = V(0, 0.4, 1),
				rings = 12,
				colour = function()
					return teal
				end,
			})
			cut(shape, function(_, _, _, nx, ny)
				return -0.4 * ny + 0.8 * nx - 0.5
			end, mix(teal, 0x1A4A8A, 0.45))
			w:Put(shape, {
				name = "tail",
				thin = 1,
				bind = flies,
				home = "neck",
				finish = "matt",
				tones = false,
				line = 0.024,
				far = false,
			})
		end
		if not w.far then
			local knot = Small.at(w, lie * V(0, 0.92, 1.58))
			knot.name, knot.finish, knot.tones, knot.line, knot.far = "knot", "matt", false, 0.024, false
			w:Put(Small.bead(w, 0.15, mix(teal, 0xFFFFFF, 0.12), { sides = 7, rows = 4, flat = 0.9 }), knot)
		end
		local at = FLOWER
		local function put(name: string, shape: any, place: CFrame, ink: any, far_: boolean)
			local p = Small.at(w, V(0, 0, 0), place)
			p.name, p.finish, p.tones, p.line, p.far = name, "matt", false, ink, far_
			if name ~= "leaf" then
				p.bind = act.flower
			end
			w:Put(shape, p)
		end
		local petal = Small.smooth({
			{ 0, 0.16, true },
			{ 0.12, 0.36 },
			{ 0.1, 0.54 },
			{ 0, 0.7, true },
			{ -0.1, 0.54 },
			{ -0.12, 0.36 },
		}, 1)
		local gold, amber = 0xFFC21E, 0xF08A1A
		local ring = w.Shape.new()
		for layer = 1, if w.far then 1 else 2 do
			local many = if w.far then 7 else 12
			local one = Small.plate(w, petal, {
				rings = 1,
				thick = 0.09,
				middle = { 0, 0.42 },
				colour = if layer == 1 then amber else gold,
			})
			for i = 1, many do
				ring:Add(
					one,
					CFrame.Angles(0, 0, math.rad(360 / many * (i + layer * 0.5)))
						* CFrame.new(0, 0, if layer == 1 then 0.03 else -0.03)
						* CFrame.Angles(math.rad(if layer == 1 then 5 else 15), 0, 0)
				)
			end
		end
		-- A crease down the middle of every petal in front (one rule for all of them, folded round the ring).
		local many = if w.far then 7 else 12
		local turn = math.pi * 2 / many
		cut(ring, function(x, y)
			local r = math.sqrt(x * x + y * y)
			local a = math.atan2(-x, y) - (if w.far then turn * 0.5 else 0)
			local side = r * math.sin(a - turn * math.floor(a / turn + 0.5))
			return 0.014 - math.abs(side) - math.max(r - 0.52, 0) * 0.2
		end, amber)
		put("petals", ring, at, 0.02, false)
		local brown = 0x7A3E1C
		local heart =
			Small.disc(w, { { 0.05, 0.27 }, { -0.06, 0.28 }, { -0.13, 0.2 }, { -0.15, 0 } }, brown, 16)
		cut(heart, function(x, y)
			local r = math.sqrt(x * x + y * y)
			return 0.012 - math.abs(r - 0.19)
		end, 0x4A2212)
		cut(heart, function(x, y)
			-- Seeds: a ring of dots.
			local r, a = math.sqrt(x * x + y * y), math.atan2(y, x)
			local n = 9
			local t = (a / (2 * math.pi) * n) % 1 - 0.5
			return 0.02 - math.sqrt((r - 0.115) ^ 2 + (t * 2 * math.pi * 0.115 / n) ^ 2)
		end, 0xE09A48)
		put("heart", heart, at * CFrame.new(0, 0, -0.04), 0.022, true)
		if not w.far then
			local leaf = Small.plate(
				w,
				Small.smooth({
					{ 0, 0, true },
					{ 0.2, 0.26 },
					{ 0.14, 0.58 },
					{ 0, 0.8, true },
					{ -0.14, 0.58 },
					{ -0.2, 0.26 },
				}, 1),
				{
					rings = 2,
					thick = 0.07,
					middle = { 0, 0.4 },
					colour = 0x5EB84A,
				}
			)
			cut(leaf, function(x)
				return x - 0.016
			end, 0x3A8A48)
			for _, way in { 118, 62 } do
				put(
					"leaf",
					leaf,
					at * CFrame.new(0, 0, 0.1) * CFrame.Angles(0, 0, math.rad(way)) * CFrame.new(0, 0.34, 0),
					0.02,
					false
				)
			end
		end
	end,
}
