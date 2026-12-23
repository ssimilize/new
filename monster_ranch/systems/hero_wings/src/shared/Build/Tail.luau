--!native
--[[
	Tail: a tail of one piece on a chain of its own: cat, dragon, squirrel, comet, ribbon.

		Tail.put(w, {
			path     { Vector3 ... } from her back to its end; bones = { 1, 3, 5 } the points of it that get a joint (the first is 1)
			wide     { half widths along it };  deep = { ... } when it is flat;  out = where its flat side looks
			colour   a number or fn(t) -> number;   sides, rings;   ends = { 1, 1 }
			finish   "matt";   line;   tones
			tip      { from = 0.7, colour, teeth = 0, bite = 0.1 }: another colour at its end, with teeth of flame when teeth > 0
			brush    true: fluffy, shaded like fur (Build/Brush)
			after    fn(shape, near): more paint; near(x, y, z) -> distance, t, how far beside the middle
			fly      { tilt = 24, dive = 56, wag = 1, slow = 1.2, stroke = 9, curl = 0, late = 0.6, up = 0 }
			         tilt = degrees it is laid down to whoever flies behind; wag = how far it swings, slow = how quickly;
			         stroke = how far it beats; curl = degrees every joint more is bent in the flight; up = lifted while she falls
			move     fn(i, s) -> CFrame laid over the usual way
			twigs    { { at = Vector3, from = 3, move = fn(s) -> CFrame } }: more bones that hang on joint `from`: fins, ribbons;
			         they come after its own ones in chain.bones
		}) -> chain, bind, near, line
		Tail.at(line, share) -> place, direction       a point on it, for spikes and rings
		Tail.fly(w, fly) -> move
]]
local Build = script.Parent
local Brush = require(Build.Brush)
local Near = require(Build.Near)
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)

type Any = any

local Tail = {}

function Tail.fly(w: Any, fly: Any?, more: any?): any
	local Move = w.Move
	local o: Any = fly or {}
	local tilt, down, wag, slow = o.tilt or 24, o.dive or 56, o.wag or 1, o.slow or 1.2
	local power, curl, lag, up = o.stroke or 9, o.curl or 0, o.late or 0.6, o.up or 30
	return function(i: number, s: any): CFrame
		local own, t, flat, dt = s.own, s.time, s.flat, s.dt
		local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
		local late = i * lag
		local stroke = Move.beat(s.phase - 0.5 - late) * s.beat / 24 * flat * (1 - dive)
		local walk = math.clamp(s.speed / 8, 0, 1) * (1 - flat)
		local calm = (1 - 0.5 * flat) * (1 + 0.5 * walk)
		-- From side to side, further at its end; quicker when she walks.
		local swing = math.sin(t * (slow + 3 * walk) - late * 1.2) * (2 + 2.2 * i) * wag * calm
		local nod = math.sin(t * slow * 0.77 - late) * (1 + 0.9 * i) * wag * calm
		local rudder = Move.spring(own, "rudder", math.clamp(-s.turn * 0.12, -18, 18), 9 - i, 0.35, dt)
		local drop = Move.spring(own, "drop", math.clamp(s.jolt.Y * 0.06, -12, 14), 10 - i, 0.25, dt)
		local turned = Move.turn(
			-0.6 * drop + nod + power * stroke + (if i > 1 then curl * flat else 0),
			swing + rudder,
			0
		)
		if i == 1 then
			local loose = math.clamp(s.air.Y / 14, 0, 1) * (1 - flat)
			local lie =
				Move.spring(own, "tilt", flat * (tilt + (down - tilt) * dive) - up * loose, 8, 0.5, dt)
			turned = Move.turn(lie, 0, 0) * turned
		end
		return if more then more(i, s) * turned else turned
	end
end

function Tail.put(w: Any, o: Any): (Any, any, any, { Vector3 })
	Tint.paint(w)
	local few = w.far
	local path = o.path
	local points = {}
	for n, i in o.bones or { 1, 3, 4 } do
		points[n] = path[i]
	end
	if points[#points] ~= path[#path] then
		table.insert(points, path[#path])
	end
	local many, twigs = #points - 1, o.twigs or {}
	local all, from = {}, {}
	for n = 1, many do
		all[n], from[n] = points[n], n - 1
	end
	for _, twig in twigs do
		table.insert(all, twig.at)
		table.insert(from, twig.from)
	end
	table.insert(all, path[#path])
	local usual = Tail.fly(w, o.fly, o.move)
	local chain = w:Chain({
		name = "tail",
		kind = "own",
		above = "waist",
		points = all,
		from = from,
		move = function(i: number, s: any): CFrame
			return if i > many then twigs[i - many].move(s) else usual(i, s)
		end,
	})
	local own = table.move(chain.bones, 1, many, 1, {})
	local bind = w.Bind.chain({ bones = own, points = points, above = w.Figure.INDEX.waist }, o.soft or 0.14)
	local sides, rings =
		if few then o.fewSides or 6 else o.sides or 10, if few then o.fewRings or 8 else o.rings or 15
	local tip = o.tip
	local shape, line, tones = nil, nil, o.tones
	local near = Near.line(path, 12, o.out)
	if o.brush then
		local brush = Brush.make(w, {
			path = path,
			wide = o.wide,
			deep = o.deep,
			sides = sides,
			rings = rings,
			colour = o.colour,
			tip = tip and tip.colour,
			from = tip and tip.from,
			teeth = tip and tip.teeth,
			bite = tip and tip.bite,
			lean = tip and tip.lean,
		})
		shape = brush.shape
		line = { path[1], path[#path] }
		tones = tones or { drawn = brush.drawn, level = 0, shine = 0, depth = 0.7 }
	else
		shape, line = Sweep.make({
			path = path,
			wide = o.wide,
			deep = o.deep,
			out = o.out,
			sides = sides,
			rings = rings,
			ends = o.ends or { 1, 1 },
			colour = o.colour,
			square = o.square,
			wave = o.wave,
		})
	end
	w:Put(shape, {
		name = "tail",
		finish = o.finish or "matt",
		bind = bind,
		far = true,
		thin = if few then false else nil,
		line = if few then 0.017 else o.line,
		tones = tones,
		after = function(body)
			if tip and not o.brush then
				local long = 0
				for n = 2, #path do
					long += (path[n] - path[n - 1]).Magnitude
				end
				w.Cut.split(body, function(x, y, z)
					local _, t = near(x, y, z)
					return (t - tip.from) * long
				end, tip.colour)
			end
			if o.after and not few then
				o.after(body, near)
			end
		end,
	})
	return chain, bind, near, line
end

function Tail.at(line: { Vector3 }, share: number): (Vector3, Vector3)
	local long = 0
	for n = 2, #line do
		long += (line[n] - line[n - 1]).Magnitude
	end
	local goal = share * long
	for n = 2, #line do
		local step = (line[n] - line[n - 1]).Magnitude
		if goal <= step or n == #line then
			return line[n - 1]:Lerp(line[n], math.clamp(goal / math.max(step, 1e-6), 0, 1)),
				(line[n] - line[n - 1]).Unit
		end
		goal -= step
	end
	return line[#line], Vector3.yAxis
end

return Tail
