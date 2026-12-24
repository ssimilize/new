--!native
--[[
	Skinwing: wings of an arm, long fingers and skin between them: dragon, bat, demon.

		Skinwing.put(w, {
			name    of the chain                     arm = { root, ..., wrist }, her right one, standing
			fingers { { path = { from the wrist .. tip }, wide = { ... }, fly = degrees it opens in the flight,
			          shut = degrees it closes from there in a dive } }        from the outermost to the innermost
			side    { from the root .. down her back }: where the skin ends at the body
			scallop 0.24: how deep the skin is cut out between two fingers      armWide = { ... }
			bone, claw = colours; skin = a colour or fn(u) -> colour, u from the wrist to the hem (skinCells = shares of u); shade = colour of the skin in the shade (default: by itself)
			hook    { points }: the claw at the wrist
			paint   function(shape, n): more colours on the skin inside of finger n, in her right wing's place (patches)
			hang    function(side) -> degrees that wing hangs lower than drawn while she stands
			thick   0.035 studs: how thick the skin is        dim   0.36: how dark its shade is
			move    { tilt = 58, tiltDive = 82, arm = 8 degrees the arm goes up in the flight, beat = 30, cup = 14,
			          rest = 1 how much it moves when she stands, long = 0.4 studs arm and fingers grow when they unfold }
		}) -> chains by side

	Drawn standing, half open. In the flight the same outline tips over until it looks back at whoever flies behind her, and
	opens: arm first, then the fingers one after the other. The stroke comes from the shoulder; hand and fingers follow late
	and close a little on the way up.
]]
local Build = script.Parent
local Leaf = require(Build.Leaf)
local Near = require(Build.Near)
local Sweep = require(Build.Sweep)

type Any = any

local Skinwing = {}

local V = Vector3.new

function Skinwing.put(w: Any, o: Any): Any
	local Move, INDEX = w.Move, w.Figure.INDEX
	local fingers, arm = o.fingers, o.arm
	local m = o.move or {}
	local tiltFly, tiltDive = m.tilt or 58, m.tiltDive or 82
	local out, power, cup, rest, long = m.arm or 8, m.beat or 30, m.cup or 14, m.rest or 1, m.long or 0.4
	local root, wrist = arm[1], arm[#arm]
	local reach = (wrist - root).Unit
	local few = w.far

	-- ── Bones: arm, hand, and two in every finger ──
	local function middle(path: { Vector3 }): Vector3
		return path[(#path + 1) // 2]
	end
	local chains = {}
	local ways = {}
	for n, finger in fingers do
		ways[n] = (finger.path[#finger.path] - wrist).Unit
	end
	for side = 1, -1, -2 do
		local flip = V(side, 1, 1)
		local points, from = { root * flip, wrist * flip }, { 0, 1 }
		for n, finger in fingers do
			table.insert(points, (wrist + (finger.path[2] - wrist) * 0.05) * flip)
			table.insert(from, 2)
			table.insert(points, middle(finger.path) * flip)
			table.insert(from, 1 + n * 2)
		end
		table.insert(points, fingers[1].path[#fingers[1].path] * flip)
		local low = if o.hang then o.hang(side) else 0
		chains[side] = w:Chain({
			name = o.name,
			kind = "own",
			side = side,
			above = "waist",
			points = points,
			from = from,
			move = function(i: number, s: any): CFrame
				local own, dt, flat, k, t = s.own, s.dt, s.flat, s.side, s.time
				local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
				local strong = s.beat / 24 * flat * (1 - dive)
				local calm = (1 - flat) * rest
				local breath = math.sin(t * 1.35)
				if i == 1 then
					local stroke = Move.beat(s.phase) * strong
					local tilt =
						Move.spring(own, "tilt", flat * (tiltFly + (tiltDive - tiltFly) * dive), 9, 0.55, dt)
					local lift = Move.spring(
						own,
						"lift",
						flat * (out - 16 * dive) + s.open * 7 + math.clamp(s.jolt.Y * 0.05, -9, 14),
						11,
						0.45,
						dt
					)
					local lean = Move.spring(own, "lean", math.clamp(s.turn * 0.06 * k, -10, 10), 8, 0.5, dt)
					return Move.turn(tilt, 0, 0)
						* Move.turn(
							0,
							-k * (cup * 0.4 * flat),
							k * (lift + lean + power * stroke + 2.2 * breath * calm - low * (1 - flat))
						)
				elseif i == 2 then
					local late = Move.beat(s.phase - 0.55) * strong
					-- Once in a while she shakes them out.
					local shake = (t + 3) % 17
					local shaken = if shake < 0.8 then math.sin(shake * 24) * (0.8 - shake) * 13 * calm else 0
					local far = Move.spring(own, "far", flat * (1 - 0.5 * dive), 9, 0.6, dt) * long
					return CFrame.new(reach * V(k, 1, 1) * far)
						* Move.turn(
							0,
							k * 2 * breath * calm,
							k * (power * 0.42 * late + 1.5 * breath * calm + shaken)
						)
				end
				local n, tip = (i - 1) // 2, i % 2 == 0
				local finger = fingers[n]
				local late = Move.beat(s.phase - 0.75 - 0.16 * (#fingers - n) - (if tip then 0.5 else 0))
					* strong
				if tip then
					-- The end of a finger bends under the air.
					local far = Move.spring(own, "tip" .. n, flat * (1 - 0.5 * dive), 8 - n, 0.6, dt) * long
					return CFrame.new(ways[n] * V(k, 1, 1) * far)
						* Move.turn(0, 0, k * (9 * late + 1.8 * math.sin(t * 1.35 - 0.8 - n * 0.3) * calm))
				end
				local open = Move.spring(own, i, flat, 9 - n, 0.5, dt)
				local shut = Move.spring(own, i + 20, dive, 9, 0.7, dt)
				local wide = finger.fly * open - (finger.shut or 20) * shut + s.open * 0.3 * finger.fly
				-- On the way up they fold a little, on the way down they are wide.
				return Move.turn(
					0,
					-k * cup * 0.35 * open,
					k * (wide + finger.fly * 0.32 * late + 1.2 * breath * calm)
				)
			end,
		})
	end

	-- ── What holds on to which bone ──
	local waist = INDEX.waist
	local lines = {}
	local nearArm = Near.line(arm)
	for n, finger in fingers do
		local path = finger.path
		local d, t = Near.line(path)(middle(path).X, middle(path).Y, middle(path).Z)
		lines[n] = { near = Near.line(path), half = if d < 1 then t else 0.5 }
	end
	local nearSide = Near.line(o.side)
	local function hold(which: { number }, body: boolean): any
		local both = {}
		for side = 1, -1, -2 do
			local bones = chains[side].bones
			local list = { { near = nearArm, bones = { bones[1], bones[2] }, at = { 0, 1 } } }
			for _, n in which do
				table.insert(list, {
					near = lines[n].near,
					bones = { bones[1 + n * 2], bones[2 + n * 2] },
					at = { math.max(0, lines[n].half - 0.3), math.min(1, lines[n].half + 0.3) },
				})
			end
			if body then
				table.insert(list, { near = nearSide, bones = { waist }, at = { 0 } })
			end
			both[side] = Near.weights(list)
		end
		return function(x: number, y: number, z: number, to: { number }): number
			return both[if x > 0 then 1 else -1](math.abs(x), y, z, to)
		end
	end

	-- ── Arm and fingers ──
	local function rod(
		path: { Vector3 },
		wide: { number },
		rings: number,
		ends: { number },
		bind: any,
		name: string
	)
		w:Put(
			Sweep.make({
				path = path,
				wide = wide,
				sides = if few then 5 else 8,
				rings = if few then 4 else rings,
				ends = ends,
				colour = o.bone,
			}),
			{ name = name, pair = true, finish = "satin", bind = bind, far = true, line = o.line }
		)
	end
	rod(arm, o.armWide or { 0.17, 0.15, 0.15, 0.17 }, 8, { 1, 1 }, function(x, y, z, to)
		local bones = chains[if x > 0 then 1 else -1].bones
		local _, t = nearArm(math.abs(x), y, z)
		local own, hand = w.Bind.soft(0, 0.3, t), w.Bind.soft(0.35, 0.95, t)
		to[1], to[2], to[3], to[4], to[5], to[6] =
			waist, 1 - own, bones[1], own * (1 - hand), bones[2], own * hand
		return 3
	end, "arm")
	for n, finger in fingers do
		rod(finger.path, finger.wide, 10, { 1, 0 }, function(x, y, z, to)
			local bones = chains[if x > 0 then 1 else -1].bones
			local _, t = lines[n].near(math.abs(x), y, z)
			local own = w.Bind.soft(lines[n].half - 0.3, lines[n].half + 0.3, t)
			to[1], to[2], to[3], to[4] = bones[1 + n * 2], 1 - own, bones[2 + n * 2], own
			return 2
		end, "finger")
	end
	if o.hook then
		w:Put(
			Sweep.make({
				path = o.hook,
				wide = o.hookWide or { 0.14, 0.12, 0.07, 0 },
				sides = if few then 5 else 8,
				rings = if few then 3 else 6,
				ends = { 1, 0 },
				colour = o.claw,
			}),
			{
				name = "claw",
				pair = true,
				finish = "satin",
				far = true,
				bind = function(x, _, _, to)
					to[1], to[2] = chains[if x > 0 then 1 else -1].bones[2], 1
					return 1
				end,
			}
		)
	end

	-- ── The skin ──
	local scallop = o.scallop or 0.24
	local function skin(at: any, which: { number }, body: boolean)
		-- The shade lies along the bones, broad at the wrist and gone at the tips: folds, as one draws them.
		local folds = {}
		for _, n in which do
			table.insert(folds, lines[n].near)
		end
		local sheet = Leaf.make({
			at = at,
			cells = if few then { 3, 2 } else { o.skinCells or 6, 4 },
			thick = if few then 0.07 else o.thick or 0.035,
			colour = o.skin,
		})
		if o.paint then
			o.paint(sheet, which[1])
		end
		w:Put(sheet, {
			name = "skin",
			pair = true,
			finish = "matt",
			far = true,
			line = o.line,
			thin = false,
			bind = hold(which, body),
			tones = {
				level = 0,
				shine = 0,
				depth = o.depth or 0.8,
				tint = function(colour: number): number
					return o.shade or w.Shape.Colour.mix(colour, 0x2A0A1E, o.dim or 0.36)
				end,
				drawn = function(x, y, z)
					x = math.abs(x)
					local shade = -1
					for k, near in folds do
						local d, t = near(x, y, z)
						shade = math.max(shade, (if k == 1 then 0.3 else 0.19) * (1 - t) ^ 1.2 + 0.03 - d)
					end
					local d = nearArm(x, y, z)
					return math.max(shade, 0.24 - d)
				end,
			},
		})
	end
	for n = 1, #fingers - 1 do
		local a, b = Leaf.edge(fingers[n].path), Leaf.edge(fingers[n + 1].path)
		skin(function(u, v)
			local far = u * (0.95 - scallop * math.sin(v * math.pi) ^ 0.8)
			return a(far):Lerp(b(far), v)
		end, { n, n + 1 }, false)
	end
	local last, inner, top = Leaf.edge(fingers[#fingers].path), Leaf.edge(o.side), Leaf.edge(arm)
	skin(function(u, v)
		local far = u * (0.95 - scallop * math.sin(v * math.pi) ^ 0.8)
		local p = last(far):Lerp(inner(far), v)
		-- Its upper edge follows the arm.
		return p + (top(1 - v) - last(0):Lerp(inner(0), v)) * (1 - u)
	end, { #fingers }, true)
	return chains
end

return Skinwing
