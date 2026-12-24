--!native
--!optimize 2
--[[
	Wet: ink that is not dry yet. Round, nearly black, one hard white light where the sky falls on it, a blue one from below,
	and around it the paper has drunk a pale halo.

		Wet.run(w, form, { { { { x, y, z }, ... }, { studs, ... } } }) -> field, shine
		                                    streams that lie on a form: places from the first to the last, half as wide as the second list says.
		                                    field above 0 inside, in studs; shine: the light on them
		Wet.on(w, field, shine) -> over     for Fold.new { over }: the streams on the paper, their halo, their light
		Wet.paint(w, shape)                 a round thing of ink (glob, drop): its lights by where it looks
		Wet.drop(w, at, long, r) -> Shape   a drop that hangs from `at`: thin above, heavy below
		Wet.colours(w) -> ink, light, blue, halo
]]
type Any = any
type Rule = (number, number, number) -> number
local V = Vector3.new
local sqrt, max, min, abs = math.sqrt, math.max, math.min, math.abs

local Wet = {}

function Wet.colours(w: Any): (number, number, number, number)
	local c, mix = w.colours, w.Colour.mix
	-- (Darker than her outline it would eat the line, lighter it is no ink.)
	local ink = mix(c.second, w.ink, 0.35)
	return ink, 0xFFFFFF, mix(c.second, c.glow, 0.5), mix(c.main, mix(c.glow, c.second, 0.35), 0.34)
end

function Wet.run(w: Any, form: Any, list: { Any }): (Rule, Rule)
	local Patch, Lock = w.Patch, w.Lock
	local rows = {}
	local lights = {}
	local function row(into: any, a: Vector3, b: Vector3, r: number, r2: number)
		local d = b - a
		table.insert(into, { a.X, a.Y, a.Z, d.X, d.Y, d.Z, max(d:Dot(d), 1e-9), r, r2 - r })
	end
	for _, one in list do
		local way = {}
		for i, p in one[1] do
			way[i] = if form then Patch.onto(form, V(p[1], p[2], p[3])) else V(p[1], p[2], p[3])
		end
		local soft = if #way > 2 then Lock.along(Lock.soft(way, 6), 9) else way
		local n = #soft
		local wide = one[2]
		local function at(t: number): number
			local k = t * (#wide - 1)
			local i = min(k // 1, #wide - 2)
			return wide[i + 1] + (wide[i + 2] - wide[i + 1]) * (k - i)
		end
		for i = 1, n do
			local p = if form then Patch.onto(form, soft[i]) else soft[i]
			soft[i] = p
		end
		for i = 1, n - 1 do
			row(rows, soft[i], soft[i + 1], at((i - 1) / (n - 1)), at(i / (n - 1)))
		end
		-- The light lies on the last third and on the bend above, a little to her right.
		local last = at(1)
		local e = soft[n]
		local side = V(-e.Z, 0, e.X)
		side = if side.Magnitude > 1e-3 then side.Unit * (if e.Z < 0 then 1 else -1) else V(1, 0, 0)
		row(
			lights,
			e + side * last * 0.36 + V(0, last * 0.5, 0),
			e + side * last * 0.4 + V(0, last * 0.1, 0),
			last * 0.2,
			last * 0.24
		)
		if n > 4 then
			local a, b = n // 3, n // 3 + max(1, n // 4)
			row(
				lights,
				soft[a] + side * at(a / n) * 0.4,
				soft[b] + side * at(b / n) * 0.4,
				at(a / n) * 0.15,
				at(b / n) * 0.1
			)
		end
	end
	local function near(set: any, k: number): Rule
		return function(x, y, z)
			local best = -0.5
			for _, o in set do
				local px, py, pz = x - o[1], y - o[2], z - o[3]
				local t = math.clamp((px * o[4] + py * o[5] + pz * o[6]) / o[7], 0, 1)
				px, py, pz = px - o[4] * t, py - o[5] * t, pz - o[6] * t
				local d = o[8] + o[9] * t - sqrt(px * px + py * py + pz * pz)
				-- Where two streams meet the corner between them fills up.
				local h = max(k - abs(best - d), 0) / math.max(k, 1e-6)
				best = max(best, d) + h * h * k / 4
			end
			return best
		end
	end
	return near(rows, 0.045), near(lights, 0)
end

function Wet.on(w: Any, field: Rule, shine: Rule?): any
	local ink, light, blue, halo = Wet.colours(w)
	local mix, noise = w.Colour.mix, math.noise
	local far = w.far
	return function(colour: number, x: number, y: number, z: number, front: boolean): number
		if not front then
			return colour
		end
		local d = field(x, y, z)
		if d > 0 then
			if far then
				return ink
			end
			if shine and shine(x, y, z) > 0 then
				return light
			end
			-- Light from below lies along the lower left edge.
			return if d > 0.012 and field(x - 0.02, y - 0.022, z) < 0.014 then blue else ink
		end
		-- What the paper drinks: not even, it creeps along the fibres.
		if not far and d > -0.034 - 0.022 * noise(x * 17, y * 17, z * 17) then
			return mix(colour, halo, 0.8)
		end
		return colour
	end
end

local SKY = V(0.5, 0.7, -0.52).Unit
local GROUND = V(-0.55, -0.62, -0.5).Unit

function Wet.paint(w: Any, shape: Any, turn: CFrame?)
	local _, light, blue = Wet.colours(w)
	if w.far then
		return
	end
	local sky, ground = SKY, GROUND
	if turn then
		sky, ground = turn:VectorToObjectSpace(sky), turn:VectorToObjectSpace(ground)
	end
	local cut = w.Cut
	cut.split(shape, function(_, _, _, a, b, c)
		local g = a * ground.X + b * ground.Y + c * ground.Z
		return min(g - 0.62, 0.9 - g) * 0.2
	end, blue)
	cut.split(shape, function(_, _, _, a, b, c)
		return (a * sky.X + b * sky.Y + c * sky.Z - 0.925) * 0.3
	end, light)
end

function Wet.drop(w: Any, at: Vector3, long: number, r: number): Any
	local ink = Wet.colours(w)
	local shape = w.Loft.make({
		{ at.Y - long, r * 0.02, nil, nil, at.X, at.Z },
		{ at.Y - long + r * 0.1, r * 0.55, nil, nil, at.X, at.Z },
		{ at.Y - long + r * 0.4, r * 0.93, nil, nil, at.X, at.Z },
		{ at.Y - long + r * 0.85, r, nil, nil, at.X, at.Z },
		{ at.Y - long + r * 1.4, r * 0.8, nil, nil, at.X, at.Z },
		{ at.Y - long + r * 2.1, r * 0.42, nil, nil, at.X, at.Z },
		{ at.Y - (long - r * 2.1) * 0.4, r * 0.3, nil, nil, at.X, at.Z },
		{ at.Y + 0.02, r * 0.5, nil, nil, at.X, at.Z },
	}, { sides = if w.far then 6 else 12, crisp = 180, colour = ink })
	Wet.paint(w, shape)
	return shape
end

return Wet
