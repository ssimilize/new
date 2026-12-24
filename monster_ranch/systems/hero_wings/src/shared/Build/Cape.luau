--!native
--!optimize 2
--[[
	Cape: cloth from the shoulders with folds that are really there, painted on both sides, moved by rows of bones.
	Places on it: `u` -1..1 from her left edge to her right one, `v` 0 at the neck .. 1 at the hem.

		Cape.put(w, {
			long 2.5     studs from the neck to the hem          top 2.98: how high it begins
			wide 1.2     half its width at the hem               deep 0.95: how far the hem stands behind her
			round 72     degrees it goes round her at the hem    folds 5, fold 0.09: how many, how deep at the hem
			neck         { 0.6, 0.46, 74 }: half its width and depth at the neck, and how many degrees it goes round there
			bow          { 0.85, 0.8 }: how it widens; 0.6 = at once, like a tent over the shoulders
			hem          fn(u) -> studs the edge is longer (+) or shorter (-)
			edge         { { u, v }, ... } from u = -1 to 1, instead of hem: the points of a torn or burning edge, as drawn. One column
			             of the cloth ends in each, so tips may lean and stay sharp; v may be more than 1. steps 2: columns between two
			outer inner  a number or fn(u, v) -> number: the colour of its two sides
			paint        { { fn(u, v, across, down) -> number (inside > 0), colour, side } }: a print, sharp at every size; across
			             and down are studs from the middle of the neck; side "outer", "inner" or nil = both; far = true: large
			             enough that others see it too (the far version leaves out every print that does not say so)
			shade        true: the hollows of the folds are painted darker on both sides
			strands 5, bones 4       cells { 18, 7 }      line 0.028      finish "matt"
			collar       { colour, wide 0.085, clasp = colour, finish }: the roll it hangs on, with two buttons in front; nil = none
			fly          { lift 13, curl 12, spread 20, ripple 9 }: degrees in the flight: at the neck, more with every bone, to the
			             sides, and the wave that runs through it; low -2: how far it may close at the neck (one that stands off
			             closes in the flight: lift -14, low -20). Beyond about 32 degrees whoever flies behind sees its inside
		}) -> chains, place(u, v, out?) -> Vector3, bind
]]
local Build = script.Parent
local Leaf = require(Build.Leaf)
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)

local V = Vector3.new
local rad, sin, cos, abs = math.rad, math.sin, math.cos, math.abs
local BACK = 0.02
local NECK, BOW = { 0.6, 0.46, 74 }, { 0.85, 0.8 }

type Any = any

local Cape = {}

function Cape.put(w: Any, o: Any): (any, any, any)
	local few = w.far
	local long, top = o.long or 2.5, o.top or 2.98
	local wide, deep, round = o.wide or 1.2, o.deep or 0.95, o.round or 72
	local folds, fold = o.folds or 5, o.fold or 0.09
	local neck, bow = o.neck or NECK, o.bow or BOW
	local TOPWIDE, TOPDEEP, TOPROUND = neck[1], neck[2], neck[3]
	local edge = o.edge
	local hem = o.hem or function()
		return 0
	end
	local soft = w.Bind.soft
	Tint.paint(w)

	local function rx(v: number): number
		return TOPWIDE + (wide - TOPWIDE) * v ^ bow[1]
	end
	local function rz(v: number): number
		return TOPDEEP + (deep - TOPDEEP) * v ^ bow[2]
	end
	local function angle(u: number, v: number): number
		return rad(u * (TOPROUND + (round - TOPROUND) * v))
	end
	local function wave(u: number, v: number): number
		return cos(u * folds * math.pi) * fold * (0.12 + 0.88 * v)
	end
	local function place(u: number, v: number, out: number?): Vector3
		local a = angle(u, v)
		local more = wave(u, v) + (out or 0)
		local x, z = rx(v) + more, rz(v) + more
		-- The shoulders: its corners in front lie a little lower.
		local down = v * (long + hem(u)) + 0.05 * u * u * (1 - v)
		return V(sin(a) * x, top - down, BACK + cos(a) * z)
	end
	-- Back again: where on the cape a point of the bind pose lies.
	local function flat(x: number, y: number, z: number): (number, number)
		local v = math.clamp((top - y) / long, 0, if edge then 2 else 1)
		local a = math.atan2(x / rx(v), (z - BACK) / rz(v))
		local u = a / rad(TOPROUND + (round - TOPROUND) * v)
		if not edge then
			v = math.clamp((top - y) / (long + hem(math.clamp(u, -1, 1))), 0, 1)
		end
		return u, v
	end

	-- ── Bones: strands down the cape, each a row ──
	local strands, bones = if few then 3 else o.strands or 5, o.bones or 4
	local fly = o.fly or {}
	local lift, curl, spread, ripple = fly.lift or 13, fly.curl or 12, fly.spread or 20, fly.ripple or 9
	local shares = {}
	for i = 0, bones do
		shares[i + 1] = 0.05 + 0.95 * (i / bones) ^ 0.9
	end
	local chains, columns = {}, {}
	local Move = w.Move
	for n = 1, strands do
		local u = (n - 1) / (strands - 1) * 2 - 1
		columns[n] = u
		local points = {}
		for i, v in shares do
			points[i] = place(u, v)
		end
		local a = angle(u, 0.6)
		local out = V(sin(a), 0, cos(a))
		-- Lifting it: what hangs down turns to where its outside looks.
		local above: Vector3 = Vector3.yAxis
		local axis = -(above:Cross(out)).Unit
		chains[n] = w:Chain({
			name = "cape" .. n,
			kind = "own",
			above = "waist",
			points = points,
			move = function(i: number, s: any): CFrame
				local own, dt, flat1, t = s.own, s.dt, s.flat, s.time
				local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat1
				local strong = s.beat / 24 * flat1 * (1 - dive)
				local still = 1 - flat1
				local walk = math.clamp(s.speed / 12, 0, 1.4) * still
				local late = i * 0.85
				-- Standing: a slow breath of wind from her left to her right, more of it at the hem.
				local air = sin(t * 1.15 - late + u * 1.4) * (0.7 + 0.75 * i) * still
				local flap = sin(t * 8.5 - late * 1.25 + u * 1.9) * (1.2 + 1.5 * i) * walk
				local back = math.clamp(-s.high.Z, 0, 1) * 34 * still
				local goal = back + walk * (if i == 1 then 13 else 7) + math.clamp(-s.jolt.Y * 0.09, -5, 22)
				local up = Move.spring(own, i, goal, 9 - i * 0.9, 0.34, dt)
				-- In the air: it lies along her back, its hem curls up, a wave runs through it with every stroke.
				local stream = flat1 * (if i == 1 then lift * (1 - 0.6 * dive) else curl * (1 - 0.75 * dive))
				local billow = Move.beat(s.phase - late - abs(u) * 0.5) * strong * ripple * (0.45 + 0.4 * i)
				local shiver = sin(t * 17 - late * 1.6 + u * 3) * (0.8 + 0.7 * i) * dive
				local side = Move.spring(own, i + 10, math.clamp(-s.turn * 0.07, -13, 13), 8 - i, 0.3, dt)
				local aside = if i == 1 then u * spread * flat1 * (1 - 0.75 * dive) else u * 3 * strong
				local rise = math.max(
					up + air + flap + stream + billow + shiver,
					if i == 1 then fly.low or -2 else -14
				)
				return Move.turn(0, 0, aside + side * (if i == 1 then 0.8 else 0.5))
					* CFrame.fromAxisAngle(axis, rad(rise))
			end,
		})
	end
	local waist = w.Figure.INDEX.waist
	local function bind(x: number, y: number, z: number, to: { number }): number
		local u, v = flat(x, y, z)
		local c = math.clamp((u + 1) / 2 * (strands - 1), 0, strands - 1.001)
		local n = c // 1 + 1
		local s = soft(0, 1, c % 1)
		-- Between two bones of a strand.
		local i = 1
		while i < bones and v > (shares[i] + shares[i + 1]) / 2 do
			i += 1
		end
		local from = (shares[i] + shares[math.max(i - 1, 1)]) / 2
		local mid = (shares[i] + shares[i + 1]) / 2
		local t = if i == 1
			then soft(0, shares[2] * 0.5, v)
			else math.clamp((v - from) / math.max(mid - from, 1e-3), 0, 1)
		local count = 0
		for side = 0, 1 do
			local share = if side == 0 then 1 - s else s
			local row = chains[n + side].bones
			to[count * 2 + 1], to[count * 2 + 2] = if i == 1 then waist else row[i - 1], share * (1 - t)
			to[count * 2 + 3], to[count * 2 + 4] = row[i], share * t
			count += 2
		end
		return count
	end

	-- ── The cloth ──
	local outer, inner = o.outer, o.inner or o.outer
	local function colour(u: number, v: number, front: boolean): number
		local what = if front then outer else inner
		return if type(what) == "function" then what(u * 2 - 1, v) else what
	end
	local cells = o.cells or { 18, 7 }
	local steps = if few then 1 else o.steps or 2
	if edge then
		cells = { (#edge - 1) * steps, (o.cells or { 0, 6 })[2] }
	end
	local cloth = Leaf.make({
		at = function(u, v)
			if edge then
				-- Its column runs from its place at the neck to its place on the edge; between two tips the edge hangs in a bow.
				local s = u * (#edge - 1)
				local n = math.min(s // 1, #edge - 2)
				local t = s - n
				local a, b = edge[n + 1], edge[n + 2]
				local far = a[2] + (b[2] - a[2]) * t - 0.16 * abs(b[2] - a[2]) * sin(t * math.pi)
				return place((u * 2 - 1) * (1 - v) + (a[1] + (b[1] - a[1]) * t) * v, v * far)
			end
			return place(u * 2 - 1, v)
		end,
		cells = if few then { if edge then cells[1] else 12, 3 } else cells,
		thick = if few then 0.1 else o.thick or 0.035,
		colour = function(u, v, front)
			-- The sheet looks to du x dv, that is to her: its front is the inside.
			return colour(u, v, not front)
		end,
		crisp = 75,
	})
	local prints = o.paint or {}
	w:Put(cloth, {
		name = "cape",
		finish = o.finish or "matt",
		bind = bind,
		far = true,
		thin = if few then false else nil,
		line = if o.line == false then false elseif few then 0.017 else o.line or 0.028,
		tones = if o.shade == false
			then nil
			else {
				depth = 0.85,
				fine = false,
				-- The hollow of a fold lies in the shade: on the inside it is the other way round.
				drawn = function(x: number, y: number, z: number, nx: number, _, nz: number): number
					local u, v = flat(x, y, z)
					local a = angle(u, v)
					local outside = nx * sin(a) + nz * cos(a) > 0
					local c = cos(u * folds * math.pi) * (if outside then 1 else -1)
					local slope = sin(u * folds * math.pi) * (if outside then 0.35 else -0.35)
					-- They begin as thin lines below the neck and open towards the hem.
					return -c + slope - 1.32 + 0.72 * soft(0.05, 1, v)
				end,
			},
		after = function(shape)
			for _, print in prints do
				local what, side = print[1], print[3]
				if few and not print.far then
					continue
				end
				w.Cut.split(shape, function(x, y, z, nx, _, nz)
					local u, v = flat(x, y, z)
					local a = angle(u, v)
					local outside = (nx or 0) * sin(a) + (nz or 0) * cos(a) > 0
					if side and (side == "outer") ~= outside then
						return -1
					end
					return what(u, v, a * (rx(v) + rz(v)) / 2, top - y)
				end, print[2])
			end
		end,
	})

	-- ── The roll it hangs on ──
	local collar = o.collar
	if collar then
		local path = {}
		for n = 0, 10 do
			local u = 1 - n / 5
			path[n + 1] = place(u, 0.012, -0.005) + V(0, 0.015, 0)
		end
		table.insert(path, 1, V(0.4, 2.86, -0.4))
		table.insert(path, V(-0.4, 2.86, -0.4))
		local thick = collar.wide or 0.085
		w:Put(
			Sweep.make({
				path = path,
				wide = thick,
				deep = thick * 0.85,
				sides = if few then 4 else 7,
				rings = if few then 8 else 17,
				ends = { 1, 1 },
				colour = collar.colour,
			}),
			{ name = "collar", finish = collar.finish or "matt", bind = w.Bind.bone(waist), far = true }
		)
		if collar.clasp and not few then
			for side = 1, -1, -2 do
				w:Put(
					w.Shape.new():Add(
						w.Shape.ball(0.125, 1):Paint(collar.clasp),
						CFrame.new(0.4 * side, 2.86, -0.44) * CFrame.Angles(0, 0.35 * side, 0)
					),
					{ name = "clasp", finish = "gold", bind = w.Bind.bone(waist) }
				)
			end
		end
	end
	return chains, place, bind
end

-- A star of five points on the cloth, round its middle: above 0 inside. Turned by `turn`.
function Cape.star(x: number, y: number, size: number, turn: number?): number
	local far = math.sqrt(x * x + y * y)
	if far > size then
		return -1
	end
	local share = (math.atan2(y, x) + (turn or 0)) / (2 * math.pi) * 5 % 1
	return size * (1 - 0.52 * (1 - abs(share * 2 - 1))) - far
end

-- Where stars lie on a cape: { across, down, size, turn }, never one on another. `sizes` the large ones first; from, to = how
-- far down; narrow = half its width at the neck, broad = half its width at the hem.
function Cape.sky(sizes: { number }, from: number, to: number, narrow: number, broad: number): { { number } }
	local list: { { number } } = {}
	local n = 0
	for _, size in sizes do
		for _ = 1, 40 do
			n += 1
			local a, b = (n * 0.618034 + 0.3) % 1, (n * 0.754877 + 0.4) % 1
			local x, y = (a * 2 - 1) * (narrow + (broad - narrow) * b), from + (to - from) * b
			local free = true
			for _, one in list do
				free = free and math.sqrt((x - one[1]) ^ 2 + (y - one[2]) ^ 2) > (size + one[3]) * 1.35 + 0.05
			end
			if free then
				table.insert(list, { x, y, size, n * 0.7 })
				break
			end
		end
	end
	return list
end

return Cape
