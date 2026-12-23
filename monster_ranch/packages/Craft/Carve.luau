--!native
--!optimize 2
--[[
	Carve: a face that is part of the body, for whoever is large or passed closely. It is modelled into the skin BEFORE the craft,
	so that prints, pile and wool go over lids, lips, muzzle and cheeks too; what is not made of the craft (eyeballs, teeth,
	the tongue) is set in after it. Every craft but film does both by itself:

		Craft.clay(body, { unit = 70, face = { y = 62, size = 21, mouth = "laugh", teeth = 2 } })

	The options are those of Faces.put, in the same measures (size = an eye across, everything else in sizes), and:
		sink     how deep the balls sit: 0 = half out, 1 = flush (0.42)      ridge   the bone above the eyes (0.2)
		muzzle   how far nose and mouth stand out (0.5)                      lump    of the cheeks (0.3)
		jaw      how far the chin comes forward (0.5); both 0 without a mouth
		nose     { colour =, wide, tall, deep, y } in sizes, or true, or false (default false)
		bag      how far the lower lid comes up: 0 low, 0.35 calm, 0.8 a grin that reaches the eyes
		cheeks   a colour: two soft pads pressed on below the eyes
		cute     true: huge pupils, no bags, a small soft muzzle; what else is given still counts
		lashes   false for no dark line on the lids        cell   the finest triangle, in sizes (0.36)

	By hand: local face = Faces.carve(body, options); then the craft with where = face.free; then face.finish(pieces[1].shape).
	Costs 2400 to 3500 triangles with 20 sides (an open mouth most). The flat Faces.put is for the small ones.
]]

type Any = any

return function(Shape: Any)
	local Colour = Shape.Colour
	local INK, WHITE, DEEP, TONGUE = 0x241726, 0xFFFDF6, 0x4A1018, 0xF2707C
	local MARK = 0x010203 -- nobody paints with it
	local TAU, rad, sin, cos, max, min = 2 * math.pi, math.rad, math.sin, math.cos, math.max, math.min

	-- An open mouth between two lines, u from -1 to 1, in its height; a closed one is a crease along a line, in its width.
	local OPEN: { [string]: any } = {
		-- Both lines end in a round corner; the corners look up.
		laugh = {
			tall = 0.66,
			top = function(u: number)
				return 0.24 * u * u - 0.1 + 0.13 * math.sqrt(max(0, 1 - u * u))
			end,
			low = function(u: number)
				return 0.24 * u * u - 0.1 - 0.9 * math.sqrt(max(0, 1 - u * u))
			end,
		},
		grin = {
			tall = 0.42,
			top = function(u: number)
				return 0.56 * u * u - 0.2 + 0.08 * math.sqrt(max(0, 1 - u * u))
			end,
			low = function(u: number)
				return 0.56 * u * u - 0.2 - 0.8 * math.sqrt(max(0, 1 - u * u))
			end,
		},
		o = {
			tall = 1.15,
			top = function(u: number)
				return 0.5 * math.sqrt(max(0, 1 - u * u))
			end,
			low = function(u: number)
				return -0.5 * math.sqrt(max(0, 1 - u * u))
			end,
		},
	}
	local LINE: { [string]: any } = {
		smile = function(u: number)
			return 0.3 * u * u - 0.3
		end,
		grump = function(u: number)
			return -0.26 * u * u
		end,
		wave = function(u: number)
			return 0.1 * sin(u * TAU)
		end,
		smirk = function(u: number)
			return 0.2 * (u + 0.35) ^ 2 - 0.12 + 0.12 * max(0, u)
		end,
	}

	local CUTE: { [string]: any } = {
		ring = 0.43,
		pupil = 0.74,
		bag = -0.1,
		lid = 0.08,
		ridge = 0.08,
		muzzle = 0.24,
		jaw = 0.1,
		lump = 0.24,
		drop = 0.86,
		wide = 1,
		lips = 0.07,
		apart = 0.7,
	}

	local function tinted(out: Any, a: number, b: number, c: number, tint: any)
		out:Triangle(a, b, c, 0, -1, 0)
		local colours, n = out.c, #out.c
		for i, at in { a, b, c } do
			colours[n - 3 + i] = if type(tint) == "function"
				then tint(out.x[at], out.y[at], out.z[at])
				else tint
		end
	end

	-- A cap of a ball around the direction +z, ring by ring: { angle from the middle, radius, colour of the ring inside it }.
	local function cap(rings: any, sides: number): Any
		local out = Shape.new()
		local middle = out:Vertex(0, 0, rings[1][2])
		local before: number?
		for _, ring in rings do
			local first = #out.x + 1
			local across, ahead = sin(rad(ring[1])) * ring[2], cos(rad(ring[1])) * ring[2]
			for i = 0, sides - 1 do
				local a = i / sides * TAU
				out:Vertex(cos(a) * across, sin(a) * across, ahead)
			end
			for i = 0, sides - 1 do
				local j = (i + 1) % sides
				if before then
					tinted(out, before + i, first + i, first + j, ring[3])
					tinted(out, before + i, first + j, before + j, ring[3])
				else
					tinted(out, middle, first + i, first + j, ring[3])
				end
			end
			before = first
		end
		return out
	end

	-- The ball itself: iris and pupil turn with it, the two lights stay where the sun is.
	local function eyeball(r: number, o: any, look: any, turned: number): Any
		local iris = Colour.of(o.iris or 0x2F9FB8)
		local sides = o.sides or 20
		local wide = 42 * (o.ring or 0.33) / 0.33
		local function bright(_, y: number): number
			local share = math.clamp(y / (r * sin(rad(wide))) * 0.5 + 0.5, 0, 1)
			return Colour.mix(Colour.light(iris, 0.36), Colour.dark(iris, 0.24), share)
		end
		local pupil = wide * (o.pupil or 0.56)
		local ball = cap({
			{ pupil, r * 1.035, INK },
			{ (pupil + wide * 0.86) / 2, r * 1.035, bright },
			{ wide * 0.86, r * 1.03, bright },
			{ wide, r * 1.01, Colour.dark(iris, 0.5) },
			{ wide + 14, r, WHITE },
			{ 96, r, WHITE },
		}, sides)
		ball:Turn(-look[2] * 26, look[1] * 32, 0)
		-- The upper lid throws a shade on the white.
		for i, n in ball.f do
			if ball.c[i] == WHITE then
				ball.c[i] = Colour.mix(WHITE, 0xB4AAD4, 0.6 * math.clamp(ball.y[n] / r * 1.3 - 0.2, 0, 1))
			end
		end
		for _, light in { { 24, -20, 11, 10 }, { -20, 24, 5.5, 7 } } do
			ball:Add(
				cap({ { light[3], r * 1.06, 0xFFFFFF } }, light[4]):Turn(
					-light[1],
					light[2] - turned * 0.7,
					0
				)
			)
		end
		return ball:Bare():Calm(0.5)
	end

	--[[
		A lid turns around the line through both corners of the eye, as a real one does: `edge(u)` is how high its rim stands, in
		degrees (0 = straight ahead), and from there it goes over the ball and under the bone. It has a thick round rim.
	]]
	local function fold(
		r: number,
		upper: boolean,
		edge: (number) -> number,
		count: number,
		colour: number
	): Any
		local out = Shape.new()
		local way = if upper then 1 else -1
		local rows = { { 0, 1.02 }, { -5, 1.1 }, { 1, 1.19 }, { 0.42, 1.22, true }, { 1, 1.26, true } }
		local before: { number }?
		local function finish(u: number, line: { number }, last: boolean)
			local corner = out:Vertex(u * r * 1.2, 0, -r * 0.05)
			for k = 1, #line - 1 do
				if last == upper then
					out:Triangle(line[k], corner, line[k + 1], colour, -1, 0)
				else
					out:Triangle(line[k], line[k + 1], corner, colour, -1, 0)
				end
			end
		end
		for i = 1, count - 1 do
			local u = -cos(i / count * math.pi)
			local across = math.sqrt(1 - u * u)
			local from = edge(u) * way
			local now = {}
			for k, row in rows do
				local at = if row[3] then from + (104 - from) * row[1] else from + row[1]
				local a = rad(at * way)
				now[k] =
					out:Vertex(u * r * row[2], across * sin(a) * r * row[2], across * cos(a) * r * row[2])
			end
			if before then
				for k = 1, #rows - 1 do
					if upper then
						out:Quad(before[k], now[k], now[k + 1], before[k + 1], colour, -1, 0)
					else
						out:Quad(before[k], before[k + 1], now[k + 1], now[k], colour, -1, 0)
					end
				end
			else
				finish(-1, now, false)
			end
			before = now
		end
		finish(1, before :: any, true)
		return out
	end

	return function(body: Any, options: any): any
		local o = options or {}
		if o.cute then
			local with = table.clone(CUTE)
			for key, value in o do
				with[key] = value
			end
			o = with
		end
		local x, y, size = o.x or 0, o.y or 0, o.size or 1
		local r, tall = size / 2, o.eyeTall or 1.08
		local apart = size * (o.apart or 0.66)
		local sink = r * (o.sink or 0.42)
		local kind = if o.mouth == nil then "smile" else o.mouth
		local width, mx, my = size * (o.wide or 1.4), x, y - size * (o.drop or 1.15)
		local open, line = OPEN[kind], LINE[kind]
		if kind and not open and not line then
			error("no mouth is called " .. tostring(kind))
		end
		local high = if open then (if o.tall then size * o.tall else width * open.tall) else size * 0.12
		local front = body:Front(x, y)
		if not front then
			error(string.format("nothing of the body is at %.1f, %.1f", x, y))
		end
		local skin = if o.skin then Colour.of(o.skin) else nil
		if not skin then
			local best = math.huge
			for i = 1, #body.f, 3 do
				local a = body.f[i]
				local far = (body.x[a] - x) ^ 2 + (body.y[a] - y - size * 0.7) ^ 2 + (body.z[a] - front) ^ 2
				if far < best then
					best, skin = far, body.c[i]
				end
			end
		end
		local dim = Colour.dark(skin, 0.3)

		-- ─── The skin gives way ─────────────────────────────────────────────────────
		local lowest = min(my - high - size * 0.4, y - size * 1.2)
		if line then
			-- Well below the line too: along a very long edge a cut this narrow is taken for a splinter and left out.
			lowest = min(lowest, my + min(line(0), line(1)) * width - size * 0.7)
		end
		local function here(px: number, py: number, pz: number): boolean
			return math.abs(px - x) < apart + size * 0.95
				and py < y + size * 1.05
				and py > lowest
				and pz > front - size * 1.3
		end
		local cell = size * (o.cell or 0.36)
		body:Fine(cell, here)
		if line then
			body:Fine(size * 0.2, function(px, py, pz)
				local u = (px - mx) / width * 2
				return math.abs(u) < 1.15
					and math.abs(py - my - line(math.clamp(u, -1, 1)) * width) < size * 0.3
					and here(px, py, pz)
			end)
		end
		if open then
			-- Its edge is what everybody looks at: round needs corners to be round with.
			body:Fine(size * 0.25, function(px, py, pz)
				local u, v = (px - mx) / width * 2, (py - my) / high
				return math.abs(u) < 1.15 and v < 0.35 and v > -1.25 and here(px, py, pz)
			end)
		end
		local ridge, lump = o.ridge or 0.2, o.lump or 0.3
		local muzzle, jaw = o.muzzle or (if kind then 0.5 else 0), o.jaw or (if kind then 0.5 else 0)
		-- The muzzle carries the mouth: a smile that hangs low must not end up on its underside.
		local chin, snout = my - high * 0.95, (my + y - size * 0.5) / 2
		if line then
			snout = my + (line(0) + line(1)) / 2 * width + size * 0.12
			chin = my + min(line(0), line(1)) * width - size * 0.36
		end
		local function hill(px: number, py: number, cx: number, cy: number, rx: number, ry: number): number
			return math.exp(-((px - cx) / (rx * size)) ^ 2 - ((py - cy) / (ry * size)) ^ 2)
		end
		do
			local nx, ny, nz = body:Smooth()
			for n = 1, #body.x do
				local px, py = body.x[n], body.y[n]
				if nz[n] > 0.05 and body.z[n] > front - size * 1.6 then
					local up = muzzle * hill(px, py, mx, snout, 0.36 * (o.wide or 1.4) + 0.1, 0.55)
						+ jaw * hill(px, py, mx, chin, 0.34 * (o.wide or 1.4) + 0.1, 0.42)
					for _, side in { -1, 1 } do
						local ex = x + side * apart
						up += ridge * hill(px, py, ex, y + size * 0.72, 0.6, 0.24) + lump * hill(
							px,
							py,
							ex + side * size * 0.3,
							y - size * 0.86,
							0.36,
							0.28
						)
					end
					up *= size
					body.x[n] += nx[n] * up
					body.y[n] += ny[n] * up
					body.z[n] += nz[n] * up
				end
			end
			body:Touch()
		end

		local more = Shape.new() -- of the same material: lids, lips, brows, nose
		local later = {} -- what is set in after the craft

		-- ─── Eyes ──────────────────────────────────────────────────────────────────
		local eyes = {}
		for index, side in { -1, 1 } do
			local with = o
			if side == 1 and o.one then
				with = table.clone(o)
				for key, value in o.one do
					with[key] = value
				end
			end
			local ex = x + side * apart
			local z, nx, ny, nz = body:Front(ex, y)
			if not z then
				error(string.format("no place for an eye at %.1f, %.1f", ex, y))
			end
			local turn, tilt = math.atan2(nx, nz) * 0.6, -math.asin(math.clamp(ny, -1, 1)) * 0.6
			local place = CFrame.new(ex, y, z) * CFrame.Angles(0, turn, 0) * CFrame.Angles(tilt, 0, 0)
			eyes[index] = {
				side = side,
				with = with,
				place = place,
				middle = place * CFrame.new(0, 0, -sink),
				turn = turn,
			}
		end
		-- Two hollows with straight walls; the balls and the lids fill them.
		body:Raise(function(px, py, pz, _, _, nz)
			local best = -1
			for _, eye in eyes do
				local at = eye.place:PointToObjectSpace(Vector3.new(px, py, pz))
				if at.Z > -r * 1.3 and nz > -0.2 then
					best = max(best, 1 - (at.X / (r * 1.13)) ^ 2 - (at.Y / (r * 1.13 * tall)) ^ 2)
				end
			end
			return best
		end, -(sink + r * 0.35), { colour = dim, side = dim })
		for _, eye in eyes do
			local with, side = eye.with, eye.side
			local lid, angle = math.clamp(with.lid or 0.2, 0, 1), with.angle or 0
			local shut = lid >= 1 or with.happy == true
			local bag = with.bag or 0.35
			local count = max(8, (o.sides or 20) // 2)
			local function lower(u: number): number
				if shut then
					return (if with.happy then 26 else -26) * (1 - u * u * 0.4) - 1
				end
				return -58 + 34 * bag
			end
			local function upper(u: number): number
				if shut then
					return lower(u) + 5
				end
				return max(lower(u) + 5, 56 - 74 * lid + angle * 20 * u * side)
			end
			for _, part in
				{
					fold(r, true, upper, count, skin :: any),
					fold(r, false, lower, count, Colour.light(skin, 0.14)),
				}
			do
				more:Add(part:Scale(1, tall, 1), eye.middle)
			end
			if not shut then
				-- Both a little towards the middle: that is what makes a look; and not at the walls beside them.
				local look = with.look or { 0, 0 }
				local ball = eyeball(
					r,
					with,
					{ look[1] - side * 0.14 - math.deg(eye.turn) / 32 * 0.5, look[2] },
					math.deg(eye.turn)
				)
				table.insert(later, { ball:Scale(1, tall, 1), eye.middle })
			end
			if o.lashes ~= false then
				local points = {}
				for i = 1, count - 1 do
					local u = -cos(i / count * math.pi)
					-- Under the rim of an open lid; on the line where two closed ones meet.
					local a, out =
						rad(upper(u) - (if shut then 2.5 else 4)), r * (if shut then 1.23 else 1.14)
					local across = math.sqrt(1 - u * u) * out
					points[i] = { u * out, across * sin(a) * tall, across * cos(a) }
				end
				local dark = Shape.tube(points, function(share)
					return size
						* (if shut then 1.5 else 1)
						* (0.014 + 0.026 * sin(math.clamp(share, 0, 1) * math.pi))
				end, { sides = 3, smooth = 1, soft = 180, cap = "point", colour = o.lash or INK })
				table.insert(later, { dark:Bare():Calm(0.5), eye.middle })
			end
			if o.brow then
				local thick, wide = size * (o.thick or 0.17), size * 1.05
				local lean = rad(side * (if o.brow == true then 0 else o.brow))
				local points = {}
				for i = -2, 2 do
					local px, py = i / 4 * wide, thick * (0.4 - 0.2 * i * i)
					local at_x = x + side * apart + px * cos(lean) - py * sin(lean)
					local at_y = y + size * (o.brows or 0.86) + px * sin(lean) + py * cos(lean)
					points[i + 3] = { at_x, at_y, (body:Front(at_x, at_y) or eye.place.Z) + thick * 0.25 }
				end
				more:Add(Shape.tube(points, function(share)
					return thick * (0.5 + 0.42 * sin(math.clamp(share, 0, 1) * math.pi))
				end, { sides = 7, smooth = 1, cap = "round", soft = 180, colour = o.hair or INK }))
			end
		end

		if o.cheeks then
			for _, eye in eyes do
				local cx, cy = x + eye.side * (apart + size * 0.4), y - size * 0.76
				local z, nx, ny, nz = body:Front(cx, cy)
				if z then
					more:Add(
						Shape.ball(Vector3.new(size * 0.6, size * 0.44, size * 0.3), 2, 2):Paint(o.cheeks),
						CFrame.new(cx, cy, z)
							* CFrame.Angles(0, math.atan2(nx, nz), 0)
							* CFrame.Angles(-math.asin(math.clamp(ny, -1, 1)), 0, 0)
							* CFrame.new(0, 0, -size * 0.03)
					)
				end
			end
		end

		-- ─── Mouth ─────────────────────────────────────────────────────────────────
		local function skinAt(px: number, py: number): number
			return body:Front(px, py) or body:Front(mx + (px - mx) * 0.85, py) or front
		end
		if open then
			local function top(u: number): number
				return my + open.top(u) * high
			end
			local function low(u: number): number
				return my + open.low(u) * high
			end
			-- A lip of the same clay rolled around it; the lower one is fuller.
			local rim, count = {}, 13
			for i = 0, count do
				local u = -cos(i / count * math.pi)
				table.insert(rim, { mx + u * width * 0.52, top(u) + size * 0.03 })
			end
			for i = 1, count - 1 do
				local u = cos(i / count * math.pi)
				table.insert(rim, { mx + u * width * 0.52, low(u) - size * 0.03 })
			end
			for _, at in rim do
				at[3] = skinAt(at[1], at[2]) + size * 0.01
			end
			local thick = size * (o.lips or 0.085)
			more:Add(Shape.tube(rim, function(share)
				return thick * (1 + 0.35 * max(0, sin((share - 0.5) * TAU)))
			end, {
				closed = true,
				sides = 6,
				smooth = 0,
				soft = 180,
				colour = o.lip or Colour.light(skin, 0.07),
			}))
			local deep, middle = size * (o.deep or 0.62), skinAt(mx, (top(0) + low(0)) / 2)
			local dark = Colour.of(o.within or DEEP)
			body:Raise(function(px, py, _, _, _, nz)
				local u = (px - mx) / width * 2
				if nz < 0.1 or math.abs(u) >= 1 then
					return -max(0.02, math.abs(u) - 1) * size
				end
				return min(top(u) - py, py - low(u))
			end, -deep, { colour = dark, side = Colour.light(dark, 0.12) })
			-- Rounded teeth that hang from the gum, each for itself.
			local teeth = o.teeth or 0
			local list = if teeth == "row"
				then { -0.6, -0.36, -0.12, 0.12, 0.36, 0.6 }
				elseif teeth == 1 then { 0.16 }
				elseif teeth == 2 then { -0.17, 0.17 }
				else {}
			local wide = if teeth == "row" then 0.22 else 0.28
			for _, u in list do
				local long = high * (if teeth == "row" then 0.32 else 0.36) * (1 - 0.3 * u * u)
				local tooth = Shape.ball(Vector3.new(width * wide * 0.5, long * 1.25, size * 0.2), 2, 3)
					:Paint(WHITE)
				local px, py = mx + u * width / 2, top(u) - long * 0.42
				table.insert(later, {
					tooth:Bare():Calm(0.35),
					CFrame.new(px, py, skinAt(px, top(u) + size * 0.06) - size * 0.27),
				})
			end
			if o.tongue ~= false then
				local colour = Colour.of(o.tongue or TONGUE)
				local wide_, tall_ = width * (if kind == "o" then 0.62 else 0.6), high * 0.52
				local tongue = Shape.ball(Vector3.new(wide_, tall_, deep * 1.15), 2, 2.3)
				tongue:Warp(function(px, py, pz)
					-- A furrow down its middle.
					return px, py - (if py > 0 then tall_ * 0.16 * math.exp(-(px / wide_ * 7) ^ 2) else 0), pz
				end)
				tongue:Paint(function(_, py)
					return Colour.mix(
						Colour.dark(colour, 0.22),
						Colour.light(colour, 0.1),
						math.clamp(py / tall_ + 0.5, 0, 1)
					)
				end)
				table.insert(
					later,
					{ tongue:Bare():Calm(0.3), CFrame.new(mx, low(0) + tall_ * 0.3, middle - deep * 0.62) }
				)
			end
		elseif line then
			local groove = Colour.of(o.lip or Colour.mix(Colour.dark(skin, 0.6), INK, 0.5))
			-- First a cut along its middle: a groove narrower than a triangle would slip through between the corners.
			body:Split(function(px, py, _, _, _, nz)
				local u = (px - mx) / width * 2
				local far = py - my - line(math.clamp(u, -1, 1)) * width
				return if nz < 0.1 or math.abs(u) > 1.05 or math.abs(far) > size then -size else far
			end)
			body:Raise(function(px, py, _, _, _, nz)
				local u = (px - mx) / width * 2
				if nz < 0.1 or math.abs(u) >= 1 then
					return -max(0.02, math.abs(u) - 1) * size
				end
				return size * 0.062 * (1 - u ^ 4) - math.abs(py - my - line(u) * width)
			end, -size * 0.01, { colour = MARK, side = groove })
			-- Pressed in straight from the front: along a skin that leans, its floor would slide out of sight.
			local floor = {}
			for i = 1, #body.f do
				if body.c[i] == MARK then
					body.c[i] = groove
					floor[body.f[i]] = true
				end
			end
			for n in floor do
				body.z[n] -= size * 0.15
			end
			body:Touch()
			-- Below it the lower lip.
			local points = {}
			for i = 0, 6 do
				local u = (i / 3 - 1) * 0.62
				local px, py = mx + u * width / 2, my + line(u) * width - size * 0.18
				points[i + 1] = { px, py, skinAt(px, py) - size * 0.02 }
			end
			more:Add(Shape.tube(points, function(share)
				return size * 0.1 * (0.35 + 0.65 * sin(math.clamp(share, 0, 1) * math.pi))
			end, { sides = 8, smooth = 1, cap = "round", soft = 180, colour = skin }))
		end

		if o.nose then
			local nose = if type(o.nose) == "table" then o.nose else {}
			local wide, tall_, deep = nose.wide or 0.8, nose.tall or 0.7, nose.deep or 0.8
			local ny = y - size * (nose.y or 0.5)
			local z = skinAt(x, ny)
			more:Add(
				Shape.ball(Vector3.new(wide, tall_, deep) * size, if wide > 0.6 then 3 else 2, 2.1)
					:Paint(nose.colour or skin),
				x,
				ny,
				z + size * deep * 0.16
			)
		end
		body:Add(more:Minor())

		-- Where the mouth lies, from its upper to its lower edge.
		local mouth = { my, high + size * 0.2 } -- more above than below: wool hangs down
		if line then
			local one, two = line(0) * width, line(1) * width
			mouth = { my + (one + two) / 2, math.abs(one - two) / 2 + size * 0.4 }
		end
		return {
			-- True where a print, a seam or a lock of wool may be.
			free = function(px: number, py: number, pz: number?): boolean
				-- Behind the face; not by the normal: the back of a lip looks backwards too.
				if pz and pz < front - size * 1.6 then
					return true
				end
				for _, eye in eyes do
					if ((px - eye.place.X) / (size * 0.72)) ^ 2 + ((py - y) / (size * 0.78)) ^ 2 < 1 then
						return false
					end
				end
				return not kind or ((px - mx) / (width * 0.62)) ^ 2 + ((py - mouth[1]) / mouth[2]) ^ 2 >= 1
			end,
			finish = function(shape: Any): Any
				for _, part in later do
					shape:Add(part[1], part[2])
				end
				return shape
			end,
		}
	end
end
