--!native
--[[
	Branch Office: two twigs of laurel that got tired of being a wreath. A golden twig runs out of a red berry at each shoulder
	blade, golden leaves stand on it, green gold ones hang from it. Standing they breathe, leaf after leaf; in the flight the
	twigs beat, the outer leaves a moment later than the inner ones, and spread like fingers; in a dive all of them lie back.
	All places are read off the sheet (from behind; from the side how far they lean back).
]]
local Build = script.Parent.Parent.Parent.Build
local Laurel = require(Build.Laurel)
local Plume = require(Build.Plume)
local Sweep = require(Build.Sweep)

local V = Vector3.new

local ROOT = V(0.45, 3.0, 0.52)
local MOVED = V(0.05, 0.05, 0) -- her shoulders are broader than the drawn ones
local LEAN = 0.76 -- the wing goes back almost as far as it goes out
local OUT = V(LEAN, 0, math.sqrt(1 - LEAN * LEAN))
local FACE = OUT:Cross(Vector3.yAxis)
local HALF = 1.02 -- where the outer half of the twig begins
local TWIG = {
	{ 0.5, 2.98 },
	{ 0.62, 2.92 },
	{ 0.8, 2.88 },
	{ 0.98, 2.9 },
	{ 1.16, 2.99 },
	{ 1.3, 3.12 },
	{ 1.39, 3.24 },
}

-- on: the bone of the twig it sits on. z: which one lies over which, seen from behind. late: when its turn comes.
local LEAVES = {
	{
		gold = true,
		on = 1,
		z = 0,
		late = 0.2,
		lit = {
			{ 0.77, 2.97 },
			{ 0.84, 3.04 },
			{ 0.87, 3.2 },
			{ 0.94, 3.36 },
			{ 1.05, 3.49 },
			{ 1.14, 3.59 },
			{ 1.2, 3.68 },
		},
		dark = {
			{ 0.8, 2.94 },
			{ 0.95, 2.97 },
			{ 1.1, 3.06 },
			{ 1.2, 3.2 },
			{ 1.245, 3.38 },
			{ 1.24, 3.52 },
			{ 1.2, 3.68 },
		},
	},
	{
		gold = true,
		on = 2,
		z = -0.05,
		late = 0.55,
		lit = {
			{ 1.25, 3.12 },
			{ 1.27, 3.25 },
			{ 1.29, 3.42 },
			{ 1.36, 3.56 },
			{ 1.5, 3.68 },
			{ 1.64, 3.77 },
			{ 1.77, 3.87 },
		},
		dark = {
			{ 1.3, 3.12 },
			{ 1.4, 3.21 },
			{ 1.55, 3.33 },
			{ 1.68, 3.42 },
			{ 1.76, 3.57 },
			{ 1.79, 3.72 },
			{ 1.77, 3.87 },
		},
	},
	{
		gold = true,
		on = 2,
		z = 0,
		late = 0.8,
		lit = {
			{ 1.28, 3.02 },
			{ 1.36, 3.11 },
			{ 1.43, 3.24 },
			{ 1.53, 3.33 },
			{ 1.68, 3.385 },
			{ 1.85, 3.44 },
			{ 2.05, 3.58 },
		},
		dark = {
			{ 1.28, 2.96 },
			{ 1.45, 3.03 },
			{ 1.62, 3.05 },
			{ 1.8, 3.08 },
			{ 1.94, 3.2 },
			{ 2.03, 3.38 },
			{ 2.05, 3.58 },
		},
	},
	{
		on = 2,
		z = -0.08,
		late = 1,
		lit = {
			{ 1.2, 2.93 },
			{ 1.35, 2.99 },
			{ 1.5, 3.04 },
			{ 1.65, 3.05 },
			{ 1.85, 3.01 },
			{ 2.02, 2.985 },
			{ 2.21, 2.985 },
		},
		dark = {
			{ 1.2, 2.88 },
			{ 1.38, 2.84 },
			{ 1.55, 2.735 },
			{ 1.7, 2.69 },
			{ 1.88, 2.72 },
			{ 2.06, 2.83 },
			{ 2.21, 2.985 },
		},
	},
	{
		on = 2,
		z = -0.04,
		late = 0.75,
		lit = {
			{ 0.92, 2.83 },
			{ 1.03, 2.85 },
			{ 1.18, 2.87 },
			{ 1.35, 2.84 },
			{ 1.5, 2.76 },
			{ 1.67, 2.6 },
			{ 1.86, 2.405 },
		},
		dark = {
			{ 0.92, 2.78 },
			{ 1.05, 2.7 },
			{ 1.17, 2.56 },
			{ 1.29, 2.455 },
			{ 1.45, 2.385 },
			{ 1.65, 2.36 },
			{ 1.86, 2.405 },
		},
	},
	{
		on = 1,
		z = 0,
		late = 0.4,
		lit = {
			{ 0.66, 2.83 },
			{ 0.79, 2.81 },
			{ 0.93, 2.77 },
			{ 1.06, 2.69 },
			{ 1.16, 2.56 },
			{ 1.24, 2.38 },
			{ 1.38, 2.14 },
		},
		dark = {
			{ 0.64, 2.8 },
			{ 0.72, 2.66 },
			{ 0.77, 2.5 },
			{ 0.83, 2.36 },
			{ 0.95, 2.24 },
			{ 1.12, 2.165 },
			{ 1.38, 2.14 },
		},
	},
	{
		on = 1,
		z = 0.04,
		late = 0.1,
		lit = {
			{ 0.5, 2.87 },
			{ 0.59, 2.83 },
			{ 0.67, 2.74 },
			{ 0.725, 2.61 },
			{ 0.755, 2.48 },
			{ 0.775, 2.35 },
			{ 0.8, 2.2 },
		},
		dark = {
			{ 0.42, 2.86 },
			{ 0.395, 2.77 },
			{ 0.395, 2.66 },
			{ 0.43, 2.54 },
			{ 0.51, 2.42 },
			{ 0.63, 2.31 },
			{ 0.8, 2.2 },
		},
	},
}

return {
	id = "branchoffice",
	slot = "wings",
	name = "Branch Office",
	set = "laurel",
	tier = 4,
	channels = { "metal", "accent", "glow" },
	make = function(w)
		local c, Move, mix = w.colours, w.Move, w.Shape.Colour.mix
		local gold, green = Laurel.colours(w)
		-- From the places seen from behind into the plane of the wing.
		local function flat(p: { number }): { number }
			return { (p[1] - ROOT.X) / LEAN, p[2] - ROOT.Y }
		end
		local function all(list: { { number } }): { { number } }
			local out = {}
			for i, p in list do
				out[i] = flat(p)
			end
			return out
		end
		local frame = CFrame.fromMatrix(ROOT + MOVED, OUT, Vector3.yAxis, FACE)
		local function place(p: { number }, z: number): Vector3
			local q = flat(p)
			return frame * V(q[1], q[2], z)
		end

		-- ── The bones: the twig in two halves, and one for each leaf ──
		local fly = Plume.fly(w, { beat = 30, spread = 24, up = 8, tilt = 56, fold = 34, idle = 0.8 })
		local chains = {}
		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			local points, from = { (ROOT + MOVED) * flip, place({ HALF, 2.91 }, 0) * flip }, { 0, 1 }
			for n, one in LEAVES do
				local foot = one.lit[1]
				points[n + 2], from[n + 2] = place(foot, one.z) * flip, one.on
			end
			table.insert(points, place({ 1.6, 3.3 }, 0) * flip)
			chains[side] = w:Chain({
				name = "laurel",
				kind = "own",
				side = side,
				above = "waist",
				points = points,
				from = from,
				move = function(i: number, s: any): CFrame
					if i <= 2 then
						return fly(i, s)
					end
					local own, dt, wide, k, t = s.own, s.dt, s.flat, s.side, s.time
					local one = LEAVES[i - 2]
					local up = if one.gold then 1 else -1
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * wide
					local calm = 1 - wide
					-- Standing: a breath that runs from the berry to the outermost leaf.
					local breath = math.sin(t * 1.7 - one.late * 2.6 - (if one.gold then 0 else 0.5))
					-- Now and then a wind nobody else feels goes through them.
					local gust = (t + (if k > 0 then 0 else 0.35)) % 9 - one.late
					local rustle = if gust > 0 and gust < 0.8
						then math.sin(gust * 24) * (0.8 - gust) * 14 * calm
						else 0
					-- In the plane of the wing: in the flight they open like fingers, in a dive they close.
					local open =
						Move.spring(own, i, wide * (4 + 9 * one.late) - dive * 34, 12 - 4 * one.late, 0.4, dt)
					local jolt = Move.spring(
						own,
						i + 20,
						math.clamp(s.jolt.Y * 0.06, -12, 12),
						13 - 3 * one.late,
						0.22,
						dt
					)
					-- Out of it: every leaf comes after the twig, the outer ones latest.
					local stroke = Move.beat(s.phase - 0.5 - 1.1 * one.late) * s.beat / 24 * wide * (1 - dive)
					local turn = up * (open + 2.6 * breath * calm + rustle * 0.5) - jolt
					return CFrame.fromAxisAngle(V(FACE.X * k, 0, FACE.Z), k * math.rad(turn))
						* CFrame.fromAxisAngle(
							V(OUT.X * k, 0, OUT.Z),
							-k * math.rad(up * (13 * stroke + 1.6 * breath * calm + rustle))
						)
				end,
			})
		end
		local function on(which: number): any
			return function(x: number, _: number, _: number, to: { number }): number
				to[1], to[2] = chains[if x > 0 then 1 else -1].bones[which], 1
				return 1
			end
		end

		-- ── The leaves ──
		for n, one in LEAVES do
			w:Put(
				Laurel.leaf(w, {
					frame = frame * CFrame.new(0, 0, one.z),
					lit = all(one.lit),
					dark = all(one.dark),
					half = not one.gold,
					deep = if w.far then 0.13 else 0.1,
					bow = 0.05,
					colours = if one.gold then gold else green,
				}),
				{
					name = "leaf",
					pair = true,
					far = true,
					thin = false,
					line = if w.far then 0.02 else 0.034,
					tones = false,
					bind = on(n + 2),
				}
			)
		end

		-- ── The twig ──
		local path = {}
		for i, p in TWIG do
			path[i] = place(p, 0.05)
		end
		local twig = Sweep.make({
			path = path,
			wide = { 0.052, 0.062, 0.068, 0.066, 0.058, 0.04, 0 },
			sides = if w.far then 4 else 6,
			rings = if w.far then 4 else 7,
			ends = { 0, 0 },
			colour = gold[1],
			place = true,
		})
		if not w.far then
			w.Cut.split(twig, function(_, _, _, _, _, _, t, q, h)
				return 0.4 * (h * 0.3 - q) - 0.16 + 0 * t
			end, gold[2])
			w.Cut.split(twig, function(_, _, _, _, _, _, t, q, h)
				return 0.4 * (q + h * 0.2) - 0.25 - 0.1 * math.max(0, t - 0.6)
			end, gold[3])
		end
		w:Put(twig, {
			name = "twig",
			pair = true,
			far = true,
			thin = false,
			line = if w.far then 0.02 else 0.034,
			tones = false,
			bind = function(x, _, _, to)
				local bones = chains[if x > 0 then 1 else -1].bones
				local own = w.Bind.soft(HALF - 0.16, HALF + 0.16, math.abs(x))
				to[1], to[2], to[3], to[4] = bones[1], 1 - own, bones[2], own
				return 2
			end,
		})

		-- ── The berry it grows out of ──
		local rows, many, R = {}, if w.far then 4 else 6, 0.125
		for i = 0, many do
			local a = math.pi * (i / many - 0.5)
			rows[i + 1] = { ROOT.Y + MOVED.Y + 0.01 + R * math.sin(a), math.max(R * math.cos(a), 0.004) }
			rows[i + 1][3], rows[i + 1][4] = rows[i + 1][2], rows[i + 1][2]
			rows[i + 1][5], rows[i + 1][6] = ROOT.X + MOVED.X, ROOT.Z + 0.03
		end
		local berry = w.Loft.make(rows, {
			sides = if w.far then 6 else 10,
			bottom = false,
			top = false,
			crisp = 100,
			colour = c.accent,
		})
		if not w.far then
			w.Cut.split(berry, function(x, y)
				return ROOT.Y + MOVED.Y - 0.035 - y + 0.25 * (math.abs(x) - ROOT.X - MOVED.X)
			end, mix(c.accent, 0x5A0010, 0.3))
			w.Cut.split(berry, function(x, y, z)
				local a = V(
					math.abs(x) - ROOT.X - MOVED.X + 0.035,
					(y - ROOT.Y - MOVED.Y - 0.075) * 1.7,
					z - ROOT.Z - 0.12
				)
				local b = V(
					math.abs(x) - ROOT.X - MOVED.X + 0.035,
					(y - ROOT.Y - MOVED.Y - 0.075) * 1.7,
					z - ROOT.Z + 0.06
				)
				return 0.036 - math.min(a.Magnitude - 0.02, b.Magnitude - 0.02)
			end, mix(c.accent, 0xFFFFFF, 0.6))
		end
		w:Put(berry, {
			name = "berry",
			pair = true,
			far = true,
			thin = false,
			line = if w.far then 0.02 else 0.034,
			tones = false,
			bind = on(1),
		})
	end,
}
