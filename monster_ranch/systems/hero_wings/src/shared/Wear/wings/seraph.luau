--!native
--[[
	Six Wings: two up, two to the sides, two small ones down, white feathers with ends of sky. They never beat together: the
	stroke runs from the upper pair to the lower one, like a wave. When she stands still each pair breathes for itself.

	Each wing is one curved cushion with the outline of the sheet, five broad round lobes behind a smooth leading edge; the
	three rows of feathers are painted on it, as they are drawn: sky, white, and a pale shade at the root.
]]
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Plume = require(Build.Plume)
local Tint = require(Build.Tint)

local V = Vector3.new

--[[
	The places are those of the drawn sheet, in points of the picture; `root` and `tip` say where two of them are in studs.
	lead: the smooth edge from her back to the tip. lobes: from the tip back, each from one notch to the next.
	feet: from which share of the leading edge the feather behind each notch comes: the net runs along the feathers.
	seams: where the lower edge of a feather runs on over the next one. white, pale: lobes of the two inner rows.
]]
local PAIRS = {
	{
		root = { 600, 560, 1.07, 3.7 },
		tip = { 838, 55, 2.1, 5.6 },
		z = 0.6,
		chain = 3.0,
		feet = { 0.4, 0.26, 0.14, 0.08 },
		fly = { phase = 0, beat = 40, spread = 22, up = 6, seed = 0 },
		lead = {
			{ 455, 600 },
			{ 520, 510 },
			{ 575, 410 },
			{ 605, 335 },
			{ 645, 280 },
			{ 700, 220 },
			{ 758, 152 },
			{ 800, 85 },
			{ 838, 55 },
		},
		lobes = {
			{ { 838, 55 }, { 862, 78 }, { 877, 125 }, { 876, 180 }, { 850, 243 } },
			{ { 850, 243 }, { 882, 230 }, { 910, 230 }, { 921, 270 }, { 908, 325 }, { 858, 373 } },
			{ { 858, 373 }, { 888, 380 }, { 897, 410 }, { 872, 455 }, { 812, 494 } },
			{ { 812, 494 }, { 823, 510 }, { 803, 543 }, { 765, 563 }, { 715, 566 } },
			{ { 715, 566 }, { 715, 598 }, { 670, 628 }, { 590, 640 }, { 455, 640 } },
		},
		seams = {
			{ { 850, 243 }, { 812, 256 }, { 770, 288 } },
			{ { 858, 373 }, { 815, 372 }, { 765, 390 } },
			{ { 812, 494 }, { 770, 486 }, { 725, 468 } },
			{ { 715, 566 }, { 690, 552 }, { 665, 520 } },
		},
		white = {
			{ { 766, 100 }, { 795, 168 }, { 798, 215 }, { 773, 262 }, { 742, 304 } },
			{ { 742, 304 }, { 785, 302 }, { 805, 322 }, { 797, 352 }, { 750, 378 } },
			{ { 750, 378 }, { 768, 392 }, { 756, 428 }, { 700, 470 } },
			{ { 700, 470 }, { 440, 600 }, { 420, 500 }, { 600, 250 } },
		},
		pale = {
			{ { 560, 330 }, { 622, 366 }, { 640, 392 }, { 648, 424 } },
			{ { 648, 424 }, { 668, 410 }, { 690, 424 }, { 712, 442 } },
			{ { 712, 442 }, { 762, 436 }, { 754, 464 }, { 700, 490 } },
			{ { 700, 490 }, { 692, 520 }, { 650, 540 }, { 600, 540 } },
			{ { 600, 540 }, { 440, 680 }, { 400, 540 } },
		},
	},
	{
		root = { 1440, 770, 1.12, 2.95 },
		tip = { 1042, 628, 2.8, 3.38 },
		z = 0.53,
		chain = 2.64,
		feet = { 0.4, 0.26, 0.14, 0.12 },
		fly = { phase = 0.55, beat = 38, spread = 34, up = 0, seed = 1 },
		lead = {
			{ 1575, 775 },
			{ 1500, 730 },
			{ 1440, 685 },
			{ 1385, 645 },
			{ 1318, 611 },
			{ 1240, 595 },
			{ 1160, 590 },
			{ 1090, 600 },
			{ 1042, 628 },
		},
		lobes = {
			{ { 1042, 628 }, { 1047, 662 }, { 1066, 698 }, { 1092, 722 } },
			{ { 1092, 722 }, { 1082, 746 }, { 1092, 778 }, { 1128, 804 }, { 1182, 822 } },
			{ { 1182, 822 }, { 1172, 846 }, { 1195, 876 }, { 1242, 887 }, { 1300, 872 } },
			{ { 1300, 872 }, { 1310, 890 }, { 1355, 890 }, { 1400, 868 }, { 1430, 836 } },
			{ { 1430, 836 }, { 1465, 848 }, { 1515, 842 }, { 1575, 815 } },
		},
		seams = {
			{ { 1092, 722 }, { 1150, 724 }, { 1222, 716 } },
			{ { 1182, 822 }, { 1225, 818 }, { 1282, 792 } },
			{ { 1300, 872 }, { 1335, 846 }, { 1362, 806 } },
			{ { 1430, 836 }, { 1440, 808 }, { 1440, 780 } },
		},
		white = {
			{ { 1152, 560 }, { 1162, 640 }, { 1190, 688 }, { 1238, 708 } },
			{ { 1238, 708 }, { 1213, 722 }, { 1212, 752 }, { 1240, 775 }, { 1285, 778 } },
			{ { 1285, 778 }, { 1273, 792 }, { 1300, 808 }, { 1365, 792 } },
			{ { 1365, 792 }, { 1620, 800 }, { 1620, 600 }, { 1300, 520 } },
		},
		pale = {
			{ { 1410, 600 }, { 1378, 660 }, { 1380, 690 }, { 1395, 712 } },
			{ { 1395, 712 }, { 1348, 708 }, { 1332, 738 }, { 1356, 772 } },
			{ { 1356, 772 }, { 1352, 800 }, { 1385, 810 }, { 1420, 790 } },
			{ { 1420, 790 }, { 1620, 860 }, { 1620, 660 } },
		},
	},
	{
		root = { 585, 930, 1.0, 2.3 },
		tip = { 928, 1080, 2.3, 1.65 },
		z = 0.46,
		chain = 2.26,
		feet = { 0.4, 0.26, 0.18, 0.05 },
		fly = { phase = 1.1, beat = 30, spread = 34, up = -8, seed = 2 },
		lead = {
			{ 436, 890 },
			{ 520, 893 },
			{ 600, 903 },
			{ 655, 912 },
			{ 712, 914 },
			{ 772, 930 },
			{ 832, 968 },
			{ 888, 1022 },
			{ 928, 1080 },
		},
		lobes = {
			{ { 928, 1080 }, { 915, 1102 }, { 872, 1109 }, { 822, 1092 } },
			{ { 822, 1092 }, { 834, 1112 }, { 816, 1138 }, { 780, 1139 }, { 737, 1116 } },
			{ { 737, 1116 }, { 739, 1140 }, { 705, 1146 }, { 668, 1122 }, { 640, 1085 } },
			{ { 640, 1085 }, { 630, 1106 }, { 590, 1092 }, { 552, 1045 } },
			{ { 552, 1045 }, { 532, 1052 }, { 482, 1012 }, { 436, 940 } },
		},
		seams = {
			{ { 822, 1092 }, { 802, 1064 }, { 772, 1035 } },
			{ { 737, 1116 }, { 716, 1084 }, { 694, 1046 } },
			{ { 640, 1085 }, { 626, 1060 }, { 618, 1025 } },
			{ { 552, 1045 }, { 545, 1015 }, { 545, 990 } },
		},
		white = {
			{ { 890, 960 }, { 853, 1012 }, { 815, 1031 }, { 770, 1024 } },
			{ { 770, 1024 }, { 759, 1055 }, { 725, 1055 }, { 682, 1016 } },
			{ { 682, 1016 }, { 673, 1042 }, { 638, 1034 }, { 596, 995 } },
			{ { 596, 995 }, { 420, 940 }, { 420, 850 }, { 800, 860 } },
		},
		pale = {
			{ { 670, 880 }, { 702, 928 }, { 690, 962 } },
			{ { 690, 962 }, { 702, 985 }, { 678, 1002 }, { 648, 985 } },
			{ { 648, 985 }, { 640, 1014 }, { 605, 1008 }, { 560, 975 } },
			{ { 560, 975 }, { 420, 960 }, { 420, 850 } },
		},
	},
}
local SWEEP = 0.4 -- how far they are swept back

return {
	id = "seraph",
	slot = "wings",
	name = "Six Wings",
	set = "sixwings",
	tier = 5,
	channels = { "main", "second", "accent" },
	make = function(w)
		local c, mix, Cut, Lock = w.colours, w.Shape.Colour.mix, w.Cut, w.Lock
		-- Two dark or two pale colours would lie dull on each other: then the light one of the two leads.
		local same = math.abs(Tint.bright(c.second) - Tint.bright(c.main)) < 0.12
		local long = mix(c.second, c.accent, if same then 0.75 else 0.3)
		local deep = if same then Cut.shade(long, 0.7) else mix(c.accent, Cut.shade(c.accent, 0.7), 0.1)
		-- Black feathers before black hair are none.
		local short = if Tint.bright(c.main) < 0.2 then mix(c.main, long, 0.4) else c.main
		local fluff = Cut.shade(short, 0.5)
		for n, pair in PAIRS do
			local r, t = pair.root, pair.tip
			-- From the picture into studs: turned and sized so that both places lie where they shall.
			local px, py = t[1] - r[1], r[2] - t[2]
			local qx, qy = t[3] - r[3], t[4] - r[4]
			local flip = if px < 0 then -1 else 1
			px *= flip
			local size = px * px + py * py
			local a, b = (qx * px + qy * py) / size, (qy * px - qx * py) / size
			local function place(p: { number }): (number, number)
				local x, y = (p[1] - r[1]) * flip, r[2] - p[2]
				return r[3] + a * x - b * y, r[4] + b * x + a * y
			end
			local function at(p: { number }): Vector3
				local x, y = place(p)
				return V(x, y, 0)
			end
			local function line(list: any, steps: number): { Vector3 }
				local out = {}
				for i, p in list do
					out[i] = at(p)
				end
				return Lock.soft(out, steps)
			end
			local function back(p: Vector3): Vector3
				return V(p.X, p.Y, pair.z + SWEEP * math.max(0, p.X - 0.35) ^ 1.5)
			end

			-- ── The cushion between its two edges ──
			local lead = Leaf.edge(line(pair.lead, 4))
			local edges, us = {}, { 0 }
			local many = #pair.lobes
			-- Close to a notch on both sides, evenly between.
			local steps = if w.far then { 0.3, 0.7, 1 } else { 0.06, 0.2, 0.4, 0.6, 0.8, 0.94, 1 }
			for i = many, 1, -1 do
				local one = line(pair.lobes[i], 5)
				local turned = {}
				for m = #one, 1, -1 do
					table.insert(turned, one[m])
				end
				edges[many + 1 - i] = Leaf.edge(turned)
				for _, s in steps do
					table.insert(us, (many - i + s) / many)
				end
			end
			local function trail(u: number): Vector3
				local i = math.clamp(math.ceil(u * many), 1, many)
				return edges[i](u * many - i + 1)
			end
			local middle = if w.far then 0.16 else 0.13
			local function thick(u: number, v: number): number
				return 0.05 + (middle - 0.05) * (4 * v * (1 - v)) ^ 0.6 * math.min(1, 6 * (1 - u))
			end
			local feet = pair.feet
			local function foot(u: number): number
				local at = math.clamp(u, 0, 1) * many
				local i = math.min(math.floor(at), many - 1)
				local a, b = feet[many - i] or 0, feet[many - i - 1] or 1
				return a + (b - a) * (at - i)
			end
			local spine = lead
			lead = function(u)
				return spine(foot(u))
			end
			local cells = { us, if w.far then { 0, 0.5, 1 } else { 0, 0.3, 0.65, 1 } }
			local shape = Leaf.make({
				at = function(u, v)
					return back(lead(u):Lerp(trail(u), v))
				end,
				cells = cells,
				thick = thick,
				colour = long,
			})
			-- The ink goes around it in the plane of the wing. In a notch its two walls would run through each other and leave
			-- black splinters: there it takes the notch alone and leaves out what is next to it.
			local ahead = (lead(1) - lead(0.5)).Unit
			local function away(from: Vector3, to: Vector3, inside: Vector3): Vector3
				local d = to - from
				local out = V(-d.Y, d.X, 0)
				out = if out.Magnitude > 1e-6 then out.Unit else V(0, 0, 0)
				return if out:Dot(from - inside) < 0 then -out else out
			end
			shape._hull = function(line: number): any
				return Leaf.make({
					at = function(u, v)
						local p, q = lead(u), trail(u)
						if u > 0.999 then
							return back(p + ahead * line)
						end
						local top = p + away(lead(u - 0.01), lead(u + 0.01), q) * line
						local near = math.floor(u * many + 0.5)
						if near > 0 and near < many and math.abs(u * many - near) < 0.1 then
							local notch = trail(near / many)
							q = notch + (notch - lead(near / many)).Unit * line
						else
							q += away(trail(u - 0.004), trail(u + 0.004), p) * line
						end
						-- Inside of its edge it lies exactly over the cloth: so no fold of it comes through.
						return back(if v > 0.999 then q else top:Lerp(trail(u), v))
					end,
					cells = cells,
					thick = function(u, v)
						return thick(u, v) + 2 * line
					end,
				})
			end

			-- ── What is painted on it ──
			if not w.far then
				-- The lower edge of each feather is deeper: along its lobe, then over the next one.
				local rows = {}
				for i, lobe in pair.lobes do
					local way = line(lobe, 4)
					local first = #way // 3
					local list = {}
					for m = first, #way do
						table.insert(list, way[m])
					end
					local seam = pair.seams[i]
					if seam then
						for m, p in line(seam, 4) do
							if m > 1 then
								table.insert(list, p)
							end
						end
					end
					rows[i] = list
				end
				-- Which side the feather is on, seen along its edge.
				local side = -flip
				local WIDE = if n == 3 then 0.085 else 0.115
				Cut.split(shape, function(x, y)
					x = math.abs(x)
					local best = -0.3
					for _, list in rows do
						local count = #list
						local near, value = 0.09, -0.3
						for m = 1, count - 1 do
							local p, q = list[m], list[m + 1]
							local dx, dy = q.X - p.X, q.Y - p.Y
							local ex, ey = x - p.X, y - p.Y
							local s = math.clamp((ex * dx + ey * dy) / (dx * dx + dy * dy), 0, 1)
							ex, ey = ex - dx * s, ey - dy * s
							local far = ex * ex + ey * ey
							if far < near then
								near = far
								local along = (m - 1 + s) / (count - 1)
								local wide = WIDE * math.sin(math.pi * along) ^ 0.7
								local d = math.sqrt(far)
								value = if (dx * ey - dy * ex) * side > 0 then wide - d else -d
							end
						end
						best = math.max(best, value)
					end
					return best
				end, deep)
			end
			local function patch(lobes: any): any
				local round = {}
				for _, one in lobes do
					for m, p in line(one, 5) do
						if m > 1 then
							table.insert(round, { p.X, p.Y })
						end
					end
				end
				local inside = Cut.poly(round)
				return function(x, y)
					return inside(math.abs(x), y)
				end
			end
			Cut.split(shape, patch(pair.white), short)
			if not w.far then
				Cut.split(shape, patch(pair.pale), fluff)
			end

			-- ── Its bones, as they were ──
			local root = back(V(0.36, pair.chain, 0))
			local tip = back(at(pair.tip))
			local reach = (tip - root).Magnitude
			local move = Plume.fly(w, pair.fly)
			local chains = {}
			for s = 1, -1, -2 do
				local turn = V(s, 1, 1)
				chains[s] = w:Chain({
					name = "wing" .. n,
					kind = "own",
					side = s,
					above = "waist",
					points = { root * turn, root:Lerp(tip, 0.45) * turn, tip * turn },
					move = move,
				})
			end
			w:Put(shape, {
				name = "wing",
				pair = true,
				far = true,
				thin = if w.far then nil else 0.7,
				line = if w.far then 0.02 else 0.034,
				tones = false,
				bind = function(x, y, z, to)
					local bones = chains[if x > 0 then 1 else -1].bones
					local own = w.Bind.soft(0.22, 0.68, (V(math.abs(x), y, z) - root).Magnitude / reach)
					to[1], to[2], to[3], to[4] = bones[1], 1 - own, bones[2], own
					return 2
				end,
			})
		end
	end,
}
