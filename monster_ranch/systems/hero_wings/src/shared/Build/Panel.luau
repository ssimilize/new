--!native
--!optimize 2
--[[
	Panel: a wing that is one stretched sheet in a frame: moth, butterfly, dragonfly, stained glass, kite, sail.
	It is drawn on its own flat ground: `a` along the wing from the root, `b` across it, up. Two bones a side.

		Panel.put(w, {
			name, root, way (Vector3: where `a` goes), up (Vector3: about where `b` goes), all of her right side
			top, bottom   { { a, b } }: its two edges from the root to the tip, made soft
			cells         { 9, 3 }          thick 0.05        bow  0.1: how far its middle stands out to the back
			colour        a number or fn(a, b) -> number     finish "shine"
			paint         fn(shape, flat, rim) after the tones: flat(x, y, z) -> a, b; rim(a, b) -> about how far the edge is
			frame         { wide, deep?, colour, finish }     nil = no frame, ink instead
			tones, line, move (see Panel.fly)
		}) -> chains, to(a, b, out?) -> Vector3
		Panel.fly(w, { phase, tilt, spread, up, clap, beat, fold, slow, wide, seed }) -> move
			clap = how far it shuts with a stroke, beat = how far it goes up and down; slow = how it breathes at rest
]]
local Build = script.Parent
local Leaf = require(Build.Leaf)
local Sweep = require(Build.Sweep)

local V = Vector3.new

type Any = any

local Panel = {}

function Panel.fly(w: Any, o: Any): any
	local Move = w.Move
	local late, tilt = o.phase or 0, o.tilt or 58
	local spread, up, clap, beat = o.spread or 14, o.up or 0, o.clap or 30, o.beat or 12
	local fold, slow, seed, turned = o.fold or 24, o.slow or 13, o.seed or 0, o.turn or 0
	return function(i: number, s: any): CFrame
		local own, dt, flat, k, t = s.own, s.dt, s.flat, s.side, s.time
		local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
		local strong = s.beat / 24 * flat * (1 - dive)
		if i == 1 then
			local stroke = Move.beat(s.phase - late) * strong
			-- At rest it opens and shuts as slowly as she breathes, sometimes twice quickly.
			local quick = (t + seed * 1.7) % 9
			local rest = math.sin(t * 0.9 - seed * 0.5) * slow
				+ (if quick < 0.8 then math.sin(quick / 0.8 * math.pi * 4) * slow else 0)
			local tip = Move.spring(own, "tilt", flat * (tilt + (84 - tilt) * dive), 9, 0.55, dt)
			local wide =
				Move.spring(own, "wide", flat * (spread - 1.5 * spread * dive) + s.open * 8, 9, 0.5, dt)
			local lift = Move.spring(
				own,
				"lift",
				flat * (up - fold * dive) + s.open * 4 + math.clamp(s.jolt.Y * 0.05, -10, 12),
				11,
				0.42,
				dt
			)
			local lean = Move.spring(own, "lean", math.clamp(s.turn * 0.06 * k, -10, 10), 8, 0.5, dt)
			return Move.turn(tip, 0, 0)
				* Move.turn(
					0,
					k * (wide - clap * (0.5 - 0.5 * stroke) * math.abs(strong) - rest * (1 - flat)),
					k * (lift + lean + beat * stroke + turned * flat)
				)
		end
		local after = Move.beat(s.phase - late - 0.7) * strong
		return Move.turn(
			0,
			k * (clap * 0.4 * after - 3 * math.sin(t * 0.9 - seed * 0.5 - 0.8) * (1 - flat)),
			k * (beat * 0.5 * after + 4 * dive)
		)
	end
end

function Panel.put(w: Any, o: Any): (any, any)
	local few = w.far
	local root: Vector3 = o.root
	local A: Vector3 = o.way.Unit
	local up: Vector3 = o.up or Vector3.yAxis
	local B = (up - A * up:Dot(A)).Unit
	local N = A:Cross(B)
	if N.Z < 0 then
		N = -N
	end
	local top, bottom = o.top, o.bottom
	local long = 0
	for _, list in { top, bottom } do
		for _, p in list do
			long = math.max(long, p[1])
		end
	end
	local bow = o.bow or 0.1
	local function to(a: number, b: number, out: number?): Vector3
		local share = math.clamp(a / long, 0, 1)
		return root + A * a + B * b + N * (bow * 4 * share * (1 - share) + (out or 0))
	end
	local function edge(list: any): any
		local flat = {}
		for n, p in list do
			flat[n] = V(p[1], p[2], 0)
		end
		return Leaf.edge(flat, 6)
	end
	local over, under = edge(top), edge(bottom)

	local chains = {}
	local half = to(long * 0.5, 0)
	for side = 1, -1, -2 do
		local flip = V(side, 1, 1)
		chains[side] = w:Chain({
			name = o.name,
			kind = "own",
			side = side,
			above = "waist",
			points = { root * flip, half * flip, to(long, 0) * flip },
			move = o.move,
		})
	end
	-- How high the wing is over a and how deep below, as two short rows of numbers.
	local MANY = 48
	local highs, lows = table.create(MANY + 1, -9), table.create(MANY + 1, 9)
	for n = 0, 160 do
		local p, q = over(n / 160), under(n / 160)
		local i, j =
			math.clamp(p.X / long * MANY, 0, MANY) // 1 + 1, math.clamp(q.X / long * MANY, 0, MANY) // 1 + 1
		highs[i] = math.max(highs[i], p.Y)
		lows[j] = math.min(lows[j], q.Y)
	end
	for i = 2, MANY + 1 do
		highs[i] = if highs[i] == -9 then highs[i - 1] else highs[i]
		lows[i] = if lows[i] == 9 then lows[i - 1] else lows[i]
	end
	local function rim(a: number, b: number): number
		local at = math.clamp(a / long * MANY, 0, MANY - 0.001)
		local i, t = at // 1 + 1, at % 1
		local high = highs[i] + (highs[i + 1] - highs[i]) * t
		local low = lows[i] + (lows[i + 1] - lows[i]) * t
		return math.min((high - b) * 0.92, (b - low) * 0.86, (long - a) * 1.1)
	end
	local ax, ay, az, bx, by, bz = A.X, A.Y, A.Z, B.X, B.Y, B.Z
	local rx, ry, rz = root.X, root.Y, root.Z
	local function flat(x: number, y: number, z: number): (number, number)
		x = math.abs(x) - rx
		y -= ry
		z -= rz
		return x * ax + y * ay + z * az, x * bx + y * by + z * bz
	end
	local function bind(x: number, y: number, z: number, out: { number }): number
		local a = flat(x, y, z)
		local s = w.Bind.soft(0.28, 0.72, a / long)
		local bones = chains[if x > 0 then 1 else -1].bones
		out[1], out[2], out[3], out[4] = bones[1], 1 - s, bones[2], s
		return 2
	end
	local colour = o.colour
	if type(colour) == "function" then
		local paint = colour
		colour = function(u, v)
			local p = over(u):Lerp(under(u), v)
			return paint(p.X, p.Y)
		end
	end
	local thick = o.thick or 0.05
	local sheet = Leaf.make({
		at = function(u, v)
			local p = over(u):Lerp(under(u), v)
			return to(p.X, p.Y)
		end,
		cells = if few then { 4, 2 } else o.cells or { 9, 3 },
		thick = if few then math.max(thick, 0.1) else thick,
		colour = colour,
		crisp = 50,
	})
	w:Put(sheet, {
		name = o.name,
		pair = true,
		finish = o.finish or "shine",
		bind = bind,
		far = true,
		line = if o.frame then false elseif few then 0.017 else o.line or 0.03,
		tones = o.tones,
		after = if o.paint
			then function(shape)
				o.paint(shape, flat, rim)
			end
			else nil,
	})
	local frame = o.frame
	if frame then
		local loop = {}
		local steps = if few then 6 else 14
		for n = 0, steps do
			local p = over(n / steps)
			table.insert(loop, to(p.X, p.Y))
		end
		for n = steps - 1, 0, -1 do
			local p = under(n / steps)
			table.insert(loop, to(p.X, p.Y))
		end
		-- The first and the last lie in each other at the root: a hair apart.
		loop[#loop] += B * -0.02
		local wide = frame.wide
		w:Put(
			Sweep.make({
				path = loop,
				wide = wide,
				deep = frame.deep or wide,
				out = N,
				sides = if few then 4 else frame.sides or 6,
				rings = if few then 12 else frame.rings or 34,
				ends = { 1, 1 },
				colour = frame.colour,
			}),
			{
				name = o.name .. "frame",
				pair = true,
				finish = frame.finish or "satin",
				bind = bind,
				far = true,
				line = if few then 0.02 else frame.line or 0.03,
			}
		)
	end
	return chains, to
end

return Panel
