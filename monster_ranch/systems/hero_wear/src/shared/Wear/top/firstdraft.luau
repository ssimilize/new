--!native
--[[
	First Draft: a coat folded out of paper that somebody has poured ink over. Nothing on it is cloth: a trunk of flat facets, lapels
	folded over to the printed side, a skirt pleated like a fan with a printed one below it, box sleeves with bellows at the elbow.
	One giant clip holds it. Over her right shoulder the ink still runs. Page: design/hero/lands/toon.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Fold = require(Build.Fold)
local Skirt = require(Build.Skirt)
local Torso = require(Build.Torso)
local Wet = require(Build.Wet)
local Sweep = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Sweep)
local V = Vector3.new
local rad, sin, cos = math.rad, math.sin, math.cos

-- A place on a ring { y, wide, front, back }: 0 = in front, 90 = her right.
local function on(row: { number }, degrees: number, more: number?): Vector3
	local s, c = sin(rad(degrees)), -cos(rad(degrees))
	local out = more or 0
	return V(s * (row[2] + out), row[1], c * ((if c < 0 then row[3] else row[4]) + out))
end

return {
	id = "firstdraft",
	slot = "top",
	name = "First Draft",
	set = "stillwet",
	tier = 4,
	channels = { "main", "second", "accent", "metal", "glow" },
	make = function(w)
		local Field, mix = w.Field, w.Colour.mix
		local c = w.colours
		local far = w.far
		local paper, print = c.main, c.metal
		local dots = mix(print, c.accent, 0.62)
		local ink = Wet.colours(w)
		local AXIS = V(0, 0, 0)

		-- ── The trunk ──
		local BODY = {
			{ 3.02, 0.35, 0.33, 0.33 },
			{ 2.84, 0.5, 0.42, 0.42 },
			{ 2.46, 0.57, 0.5, 0.47 },
			{ 2.0, 0.53, 0.49, 0.46 },
		}
		local up = {}
		for i = #BODY, 1, -1 do
			table.insert(up, BODY[i])
		end
		local form = Field.column(up, 0.02)
		local run, shine = Wet.run(w, form, {
			{ { { 0.3, 2.98, -0.1 }, { 0.44, 2.86, -0.22 }, { 0.42, 2.66, -0.4 } }, { 0.16, 0.15, 0.1 } },
			{ { { 0.4, 2.8, -0.35 }, { 0.38, 2.5, -0.45 }, { 0.37, 2.2, -0.45 } }, { 0.09, 0.045, 0.06 } },
			{ { { 0.25, 2.88, -0.4 }, { 0.22, 2.62, -0.5 } }, { 0.08, 0.05 } },
			{ { { 0.5, 2.8, -0.1 }, { 0.56, 2.4, -0.12 } }, { 0.12, 0.05 } },
			{ { { 0.35, 2.95, 0.2 }, { 0.36, 2.75, 0.36 }, { 0.32, 2.38, 0.44 } }, { 0.17, 0.12, 0.065 } },
			{ { { 0.2, 2.9, 0.38 }, { 0.16, 2.62, 0.46 } }, { 0.09, 0.05 } },
			{ { { 0.48, 2.8, 0.2 }, { 0.52, 2.2, 0.2 } }, { 0.1, 0.05 } },
		})
		local over = Wet.on(w, run, shine)
		local trunk = Fold.new(w, { paper = paper, print = print, dots = dots, over = over })
		local AT = if far
			then { 30, 90, 150, 210, 270, 330 }
			else { 20, 58, 90, 122, 160, 200, 238, 270, 302, 340 }
		local rings = {}
		for i, row in BODY do
			rings[i] = {}
			for n, degrees in AT do
				-- (Every second row lies half a facet farther round: creases run askew, as in a crumpled bag.)
				rings[i][n] = on(row, degrees)
			end
		end
		for i = 1, #BODY - 1 do
			trunk:Strip(rings[i], rings[i + 1], { from = AXIS, cross = i }, true)
		end
		trunk:Put({ name = "trunk", bind = Torso.bind(w) })
		w:Cover(function(x, y, z)
			return math.max(form(x, y, z) - 0.05, y - 3.06, 1.9 - y)
		end)

		-- ── The skirt: a fan, and a printed one below it that is a little longer ──
		local function fan(name: string, options: any)
			local skirt = Fold.new(w, {
				paper = paper,
				print = print,
				dots = dots,
				over = options.over,
			})
			local many, from, to = options.many, options.from, 360 - options.from
			local rows = options.rows
			local lines = {}
			for r, row in rows do
				lines[r] = {}
				for n = 0, many * 2 do
					local degrees = from + (to - from) * n / (many * 2)
					local ridge = n % 2 == 1
					local p = on(row, degrees, if ridge then row[5] else -row[5])
					if r == #rows then
						-- Its edge is cut straight and the pleats lie askew: so it ends in points.
						p += V(0, if ridge then -options.point else options.point, 0)
						-- Longer behind.
						p -= V(0, options.tail * math.max(0, -cos(rad(degrees))) ^ 2, 0)
					end
					lines[r][n + 1] = p
				end
			end
			for r = 1, #rows - 1 do
				skirt:Strip(lines[r], lines[r + 1], { from = V(0, 0, 0.02), back = options.back })
			end
			skirt:Put({ name = name, bind = Skirt.hang(w, nil, 0.33), line = options.line })
			return lines[#rows]
		end
		local LOW = 1.3
		local pour, light = Wet.run(w, nil, {
			{ { { 0.5, 2.0, -0.22 }, { 0.72, 1.6, -0.3 }, { 0.8, 1.42, -0.32 } }, { 0.09, 0.05, 0.06 } },
			{ { { 0.56, 2.0, 0.05 }, { 0.84, 1.55, 0.06 } }, { 0.12, 0.055 } },
			{ { { 0.42, 2.0, 0.3 }, { 0.6, 1.5, 0.5 }, { 0.64, 1.3, 0.56 } }, { 0.12, 0.06, 0.07 } },
		})
		if not far then
			fan("under", {
				many = 11,
				from = 26,
				back = true,
				rows = {
					{ 1.9, 0.5, 0.44, 0.42, 0.01 },
					{ 1.5, 0.7, 0.57, 0.62, 0.03 },
					{ LOW - 0.07, 0.83, 0.66, 0.76, 0.045 },
				},
				point = 0.06,
				tail = 0.13,
				line = 0.028,
			})
		end
		fan("fan", {
			many = if far then 9 else 12,
			from = 17,
			rows = {
				{ 2.03, 0.545, 0.505, 0.475, 0.012 },
				{ 1.72, 0.7, 0.6, 0.62, 0.05 },
				{ LOW + 0.05, 0.93, 0.75, 0.86, 0.085 },
			},
			point = 0.055,
			tail = 0.1,
			over = Wet.on(w, pour, light),
		})

		-- ── Lapels: the corners of the sheet folded over, so one sees its printed side ──
		local lapel = Fold.new(w, { paper = paper, print = print, dots = dots })
		for side = 1, -1, -2 do
			local function at(x: number, y: number, z: number): Vector3
				return V(x * side, y, z)
			end
			local neck, tip, foot = at(0.2, 3.03, -0.3), at(0.6, 2.72, -0.44), at(0.035, 2.3, -0.545)
			local notch, corner = at(0.33, 2.86, -0.44), at(0.5, 2.98, -0.36)
			local look = V(0, 0, 9)
			-- Two folds, as in a collar with a notch.
			lapel:Panel({ neck, notch, foot }, { from = look, back = true })
			lapel:Panel({ notch, tip, foot }, { from = look, back = true })
			lapel:Panel({ neck, corner, notch }, { from = look, back = true })
		end
		lapel:Put({ name = "lapel", bind = Torso.bind(w), line = 0.03 })

		-- ── The collar: a strip that stands up behind, its two corners bent outwards ──
		local collar = Fold.new(w, { paper = paper, print = print, dots = dots })
		local STAND = { 62, 100, 140, 180, 220, 260, 298 }
		local HIGH = { 0.1, 0.33, 0.24, 0.2, 0.24, 0.33, 0.1 }
		local foot, head = {}, {}
		for i, degrees in STAND do
			foot[i] = on({ 2.95, 0.42, 0.38, 0.37 }, degrees)
			head[i] = on({ 2.95 + HIGH[i], 0.5, 0.45, 0.45 }, degrees, HIGH[i] * 0.55)
		end
		collar:Strip(foot, head, { from = V(0, 0, 0) })
		collar:Put({ name = "collar", bind = "waist", line = 0.03 })

		-- ── The sleeves: a box, bellows at the elbow, a box that opens, its end turned up ──
		local SLEEVE = {
			{ 0.13, 0.09 },
			{ 0.04, 0.25 },
			{ -0.28, 0.265 },
			{ -0.46, 0.23 },
			{ -0.53, 0.275 },
			{ -0.6, 0.215 },
			{ -0.67, 0.275 },
			{ -0.74, 0.22 },
			{ -1.13, 0.345 },
		}
		local SIDES = if far then 5 else 7
		for side = 1, -1, -2 do
			local word = if side > 0 then "right" else "left"
			local arm = w.Figure.bind(word .. "shoulder")
			local back = arm:Inverse()
			local function place(row: { number }, n: number, more: number?): Vector3
				local a = rad(n * 360 / SIDES + 14) * side
				return V(sin(a) * (row[2] + (more or 0)), row[1], -cos(a) * (row[2] + (more or 0)))
			end
			local drip = nil
			if side > 0 then
				local flow, glint = Wet.run(w, nil, {
					{
						{
							{ 0.02, 0.14, 0 },
							{ 0.16, 0.02, -0.12 },
							{ 0.17, -0.25, -0.2 },
						},
						{ 0.24, 0.17, 0.07 },
					},
					{
						{
							{ 0.2, 0, 0.02 },
							{ 0.28, -0.3, 0.03 },
							{ 0.25, -0.48, 0.02 },
						},
						{ 0.17, 0.09, 0.065 },
					},
					{ { { 0.1, 0, 0.18 }, { 0.12, -0.34, 0.25 } }, { 0.17, 0.07 } },
					{ { { -0.12, 0, -0.18 }, { -0.1, -0.2, -0.26 } }, { 0.12, 0.06 } },
				})
				drip = Wet.on(w, flow, glint)
			end
			local sleeve = Fold.new(w, {
				paper = paper,
				print = print,
				dots = dots,
				-- The arm hangs down when one sees her: the light is asked as she stands.
				light = CFrame.Angles(0, 0, rad(-w.Figure.SPREAD * side)):VectorToWorldSpace(Fold.LIGHT),
				over = drip and function(colour, x, y, z, front)
					local p = back * V(x, y, z)
					return (drip :: any)(colour, p.X, p.Y, p.Z, front)
				end,
			})
			local lines = {}
			for i, row in SLEEVE do
				if far and (i == 5 or i == 6 or i == 7) then
					continue
				end
				local line = {}
				for n = 1, SIDES do
					line[n] = arm * place(row, n)
				end
				table.insert(lines, line)
			end
			local middle = arm * V(0, -0.5, 0)
			local down = arm:VectorToWorldSpace(V(0, -1, 0))
			for i = 1, #lines - 1 do
				sleeve:Strip(
					lines[i],
					lines[i + 1],
					{ from = middle, along = down, cross = if i == 2 then side else nil },
					true
				)
			end
			-- Turned up: the printed side, its edge in points.
			local low, high = {}, {}
			for n = 1, SIDES do
				low[n] = lines[#lines][n]
				high[n] = arm * place({ -0.93 + (if n % 2 == 0 then 0.05 else -0.03), 0.35 }, n, 0.045)
			end
			sleeve:Strip(low, high, { from = middle, along = down, back = true }, true)
			sleeve:Put({ name = "sleeve", bind = w.Bind.limb("arm", side, 0.5) })
		end
		w:Cover(
			Field.pair(
				Field.put(
					Field.rod({ 0, 0.02, 0 }, { 0, -1.02, 0 }, 0.31, 0.25),
					w.Figure.bind("rightshoulder")
				)
			)
		)

		-- ── What has been poured: it stands up on her shoulder, round and heavy ──
		local R = w.Figure.bind("rightshoulder")
		local glob = Field.join(
			0.12,
			Field.egg(0.33, 2.99, 0.02, 0.17, 0.1, 0.22),
			Field.egg(0.55, 2.93, 0.0, 0.18, 0.12, 0.2),
			Field.put(Field.egg(0.16, -0.06, -0.06, 0.13, 0.17, 0.17), R),
			Field.rod({ 0.42, 2.92, -0.28 }, { 0.45, 2.74, -0.5 }, 0.09, 0.06),
			Field.rod({ 0.45, 2.74, -0.5 }, { 0.44, 2.56, -0.53 }, 0.05, 0.075),
			Field.rod({ 0.36, 2.93, 0.24 }, { 0.36, 2.7, 0.42 }, 0.085, 0.055),
			Field.put(Field.rod({ 0.22, -0.1, 0.0 }, { 0.275, -0.36, 0.0 }, 0.09, 0.055), R)
		)
		local lump = w.Skin.over(
			glob,
			{ 0.08, 2.4, -0.55, 1.0, 3.2, 0.55 },
			if far then 0.12 else 0.062,
			{ colour = ink }
		)
		Wet.paint(w, lump)
		w:Put(
			lump,
			{ name = "ink", bind = "body", line = false, finish = "satin", tones = false, far = true }
		)

		-- Drops at the points of the fan and at the end of the sleeve.
		local hang = Skirt.hang(w, nil, 0.33)
		for i, one in
			{
				{ V(0.84, 1.36, -0.33), 0.17, 0.052 },
				{ V(0.93, 1.33, 0.12), 0.24, 0.06 },
				{ V(0.69, 1.24, 0.62), 0.2, 0.056 },
			}
		do
			if far and i ~= 2 then
				continue
			end
			w:Put(Wet.drop(w, one[1], one[2], one[3]), {
				name = "drop",
				bind = hang,
				line = false,
				tones = false,
				finish = "satin",
				thin = false,
				far = true,
			})
		end

		-- ── The clip ──
		local z = -0.6
		-- (A real one: three bends, and between its wires one sees the coat. Tight, it was a red zero.)
		local CLIP = {
			{ -0.1, -0.12 },
			{ -0.1, 0.17 },
			{ -0.07, 0.25 },
			{ 0, 0.285 },
			{ 0.07, 0.25 },
			{ 0.1, 0.17 },
			{ 0.1, -0.26 },
			{ 0.05, -0.375 },
			{ -0.065, -0.42 },
			{ -0.18, -0.375 },
			{ -0.23, -0.26 },
			{ -0.23, 0.22 },
			{ -0.165, 0.37 },
			{ 0, 0.435 },
			{ 0.165, 0.37 },
			{ 0.23, 0.22 },
			{ 0.23, -0.2 },
		}
		local path = {}
		local frame = CFrame.new(0.02, 2.24, z) * CFrame.Angles(rad(-4), 0, rad(-14))
		for i, p in CLIP do
			path[i] = frame * V(p[1], p[2], if i <= 6 then -0.014 else 0.014)
		end
		w:Put(
			Sweep.make({
				path = path,
				wide = if far then 0.034 else 0.025,
				sides = if far then 4 else 6,
				rings = if far then 20 else 48,
				ends = { 0.5, 0.5 },
				colour = c.accent,
			}),
			{ name = "clip", bind = Torso.bind(w), line = 0.017, thin = false, far = true, finish = "satin" }
		)
	end,
}
