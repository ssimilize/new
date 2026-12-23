--!native
--!optimize 2
--[[
	Faces: eyes, lids, mouths, brows and cheeks for whatever is alive in a world, on the level of the pets: an eyeball with an
	iris, a dark rim, a pupil and two lights, a lid with a lash line, a mouth one looks into. Film has its own (Details.eye).

	Everything faces +z with its back at z = 0. Put a face on AFTER the craft, so that no thumb and no seam goes over it:
		local pieces = Craft.clay(body, options)
		Craft.Faces.put(pieces[1].shape, { y = 60, size = 22, mouth = "laugh" })

	Faces.put(body, options)     the whole face, laid on the front of the body and added to it
		x, y        the middle between the eyes            size    how wide one eye is, in studs
		apart       of an eye from the middle (0.62 sizes)  look    { x, y } from -1 to 1
		lid         0 wide open, 0.2 calm, 0.5 sleepy, 1 asleep       happy   true: closed and smiling, like an arch
		angle       of the lids: 1 angry, -1 worried        iris    colour       pupil   its share of the iris (0.56)
		one         any of these again, for the right eye alone: { lid = 1 } winks
		mouth       "smile" "grin" "laugh" "o" "grump" "wave" "smirk" or false       wide, tall, drop   in sizes
		teeth       0, 1, 2 or "row"      tongue  colour or false     lip  colour
		brow        true or its angle in degrees (positive = angry), hair  its colour, thick  in sizes (0.15)
		cheeks      colour or false       skin    colour of the lids (default: what the body has there)
		sides       of an eye: 20 for a giant, 12 for somebody small
	Faces.eye(size, options)     one eye; side = -1 or 1 says where its outer corner is
	Faces.mouth(width, options)  kind, tall, teeth, tongue, lip, deep
	Faces.free(options)          the `where` for fluff and paint: no lock and no stroke grows over this face
	Faces.lay(shape, body, x, y, lift)     bends a flat thing so that it follows the front of the body there

	Triangles of a face: 1000 to 1400 with 20 sides, 600 to 900 with 12.
]]

type Any = any

return function(Shape: Any)
	local Colour = Shape.Colour
	local Faces = {}
	local INK, WHITE, DEEP, TONGUE = 0x241726, 0xFFFDF6, 0x5E1622, 0xF2707C
	local TAU = 2 * math.pi
	local MOST = { 0.8, 0.84, 0.87, 0.9, 1 } -- how far aside the rings of an eye may go: pupil, iris, rim, white, edge

	-- A triangle whose corners have the colours that `tint` gives them.
	local function triangle(out: Any, a: number, b: number, c: number, tint: any)
		out:Triangle(a, b, c, 0, -1, 0)
		local colours, n = out.c, #out.c
		for i, at in { a, b, c } do
			colours[n - 3 + i] = if type(tint) == "function"
				then tint(out.x[at], out.y[at], out.z[at])
				else Colour.of(tint)
		end
	end
	local function quad(out: Any, a: number, b: number, c: number, d: number, tint: any)
		triangle(out, a, b, c, tint)
		triangle(out, a, c, d, tint)
	end

	-- A round spot with a middle that is a little higher.
	local function spot(
		out: Any,
		x: number,
		y: number,
		rx: number,
		ry: number,
		count: number,
		height: any,
		up: number,
		tint: any
	)
		local middle = out:Vertex(x, y, height(x, y) + up * 1.6)
		local first = middle + 1
		for i = 0, count - 1 do
			local a = i / count * TAU
			local px, py = x + math.cos(a) * rx, y + math.sin(a) * ry
			out:Vertex(px, py, height(px, py) + up)
		end
		for i = 0, count - 1 do
			triangle(out, middle, first + i, first + (i + 1) % count, tint)
		end
	end

	--[[
		A lid is a shell a little larger than the ball. It hangs in the two corners of the eye: its edge is the line
		y = level * sqrt(1 - u * u), so it turns down as a real one does. from, to = the lines it covers.
	]]
	local function shell(
		out: Any,
		a: number,
		b: number,
		deep: number,
		from: any,
		to: any,
		count: number,
		tint: any
	)
		local s = 1.07
		local function point(u: number, level: number): number
			local x, y = u * a, level * b * math.sqrt(math.max(0, 1 - u * u))
			local z = deep * math.sqrt(math.max(0, 1 - (x / a) ^ 2 - (y / b) ^ 2))
			return out:Vertex(x * s, y * s, z * s)
		end
		local left, right = out:Vertex(-a * s, 0, 0), out:Vertex(a * s, 0, 0)
		local rows = 3
		local before: { number }?
		for i = 1, count - 1 do
			local u = -math.cos(i / count * math.pi)
			local low, high = from(u), to(u)
			local now = {}
			for k = 0, rows do
				now[k + 1] = point(u, low + (high - low) * k / rows)
			end
			for k = 1, rows do
				if before then
					quad(out, before[k], now[k], now[k + 1], before[k + 1], tint)
				else
					triangle(out, left, now[k], now[k + 1], tint)
				end
				if i == count - 1 then
					triangle(out, now[k], right, now[k + 1], tint)
				end
			end
			before = now
		end
	end

	function Faces.eye(size: number, options: any): Any
		local o = options or {}
		local sides = o.sides or 20
		local look = o.look or { 0, 0 }
		local side = o.side or 1
		local a, b = size / 2, size * (o.tall or 1.14) / 2
		local deep = o.deep or size * 0.3
		local lid, angle = math.clamp(o.lid or 0.16, 0, 1), o.angle or 0
		local closed = lid >= 1 or o.happy == true
		local skin = Colour.of(o.skin or 0xE8A33D)
		local lash = Colour.of(o.lash or INK)
		local out = Shape.new()
		local function height(x: number, y: number): number
			return deep * math.sqrt(math.max(0, 1 - (x / a) ^ 2 - (y / b) ^ 2))
		end

		if not closed then
			local iris = Colour.of(o.iris or 0x2F9FB8)
			local rim = Colour.dark(iris, 0.5)
			local ring = size * (o.ring or 0.33) -- radius of the iris
			local cx, cy = look[1] * (a - ring) * 0.85, look[2] * (b - ring) * 0.8 - size * 0.01
			local function white(_, y: number): number
				return Colour.mix(WHITE, 0xBFB7DA, 0.5 * math.clamp(y / b * 1.1 - 0.25, 0, 1)) -- the lid throws shade
			end
			local function bright(_, y: number): number
				local share = math.clamp((y - cy) / ring * 0.5 + 0.5, 0, 1)
				return Colour.mix(Colour.light(iris, 0.34), Colour.dark(iris, 0.22), share)
			end
			local list = {
				{ cx, cy, ring * (o.pupil or 0.56), ring * (o.pupil or 0.56) * 1.06, INK },
				{ cx, cy, ring * 0.84, ring * 0.86, bright },
				{ cx, cy, ring, ring * 1.02, rim },
				{ 0, 0, a * 0.9, b * 0.9, white },
				{ 0, 0, a, b, white },
			}
			local middle = out:Vertex(cx, cy, height(cx, cy))
			local before: number?
			for k, row in list do
				local first = #out.x + 1
				for i = 0, sides - 1 do
					local at = i / sides * TAU
					local x, y = row[1] + math.cos(at) * row[3], row[2] + math.sin(at) * row[4]
					-- An iris that looks far aside goes under the edge of the eye.
					local far = math.sqrt((x / a) ^ 2 + (y / b) ^ 2)
					local most = MOST[k]
					if far > most then
						x, y = x / far * most, y / far * most
					end
					out:Vertex(x, y, height(x, y))
				end
				for i = 0, sides - 1 do
					local j = (i + 1) % sides
					if before then
						quad(out, before + i, first + i, first + j, before + j, row[5])
					else
						triangle(out, middle, first + i, first + j, row[5])
					end
				end
				before = first
			end
			-- Two lights, always on the side the sun is on.
			spot(
				out,
				cx - ring * 0.36,
				cy + ring * 0.4,
				ring * 0.3,
				ring * 0.34,
				9,
				height,
				size * 0.012,
				0xFFFFFF
			)
			spot(
				out,
				cx + ring * 0.38,
				cy - ring * 0.4,
				ring * 0.15,
				ring * 0.16,
				6,
				height,
				size * 0.012,
				0xFFFFFF
			)
		end
		out:Bare():Calm(0.55)

		-- Lids in the skin of whoever it is.
		local lids = Shape.new()
		local count = math.max(8, sides // 2 + 2)
		local shut = if o.happy then 0.42 else -0.34
		local function edge(u: number): number
			if closed then
				return shut
			end
			return math.clamp(1 - lid * 1.7 + angle * 0.34 * u * side, -0.9, 0.985)
		end
		local function shaded(_, y: number): number
			return Colour.mix(
				Colour.dark(skin, 0.1),
				Colour.light(skin, 0.1),
				math.clamp(y / b * 0.6 + 0.4, 0, 1)
			)
		end
		shell(lids, a, b, deep, edge, function()
			return 1
		end, count, shaded)
		if closed then
			shell(lids, a, b, deep, function()
				return -1
			end, edge, count, shaded)
		end
		out:Add(lids:Minor())

		-- The lash line on its edge, a flick at the outer corner.
		local points = {}
		for i = 0, count do
			local u = -math.cos(i / count * math.pi)
			local x, y = u * a, edge(u) * b * math.sqrt(math.max(0, 1 - u * u))
			points[i + 1] = { x * 1.08, y * 1.08, height(x, y) * 1.08 + size * 0.004 }
		end
		if closed or lid < 0.75 then
			local up = if closed and not o.happy then -0.02 else 0.1
			table.insert(
				points,
				if side > 0 then #points + 1 else 1,
				{ side * a * 1.24, b * up, -deep * 0.02 }
			)
		end
		out:Add(Shape.tube(points, function(share)
			return size * (0.022 + 0.026 * math.sin(math.clamp(share, 0, 1) * math.pi))
		end, { sides = 3, smooth = 1, soft = 180, cap = "point", colour = lash })
			:Bare()
			:Calm(0.6))
		return out
	end

	-- What a mouth looks like: its upper and its lower edge for u from -1 to 1, in halves of its width and in its height.
	local OPEN: { [string]: any } = {
		laugh = {
			tall = 0.62,
			top = function(u: number)
				return 0.1 * u * u - 0.02
			end,
			low = function(u: number)
				return -(1 - math.abs(u) ^ 2.5) ^ 0.62 + 0.08
			end,
		},
		grin = {
			tall = 0.36,
			top = function(u: number)
				return 0.42 * u * u - 0.06
			end,
			low = function(u: number)
				return -(1 - math.abs(u) ^ 2.8) ^ 0.7 + 0.36
			end,
		},
		o = {
			tall = 1.15,
			top = function(u: number)
				return 0.5 * math.sqrt(math.max(0, 1 - u * u))
			end,
			low = function(u: number)
				return -0.5 * math.sqrt(math.max(0, 1 - u * u))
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
			return 0.1 * math.sin(u * 2 * math.pi)
		end,
		smirk = function(u: number)
			return 0.2 * (u + 0.35) ^ 2 - 0.12 + 0.12 * math.max(0, u)
		end,
	}

	function Faces.mouth(width: number, options: any): Any
		local o = options or {}
		local kind = o.kind or "smile"
		local half = width / 2
		local out = Shape.new()
		local lip = Colour.of(o.lip or 0x7A2B2A)
		local line = LINE[kind]
		if line then
			local points = {}
			for i = 0, 12 do
				local u = i / 6 - 1
				points[i + 1] = { u * half, line(u) * width, 0 }
			end
			out:Add(Shape.tube(points, function(share)
				return width * (0.024 + 0.024 * math.sin(math.clamp(share, 0, 1) * math.pi))
			end, { sides = 5, smooth = 1, soft = 180, cap = "round", colour = o.lip or INK }))
			-- The skin gives way at both ends.
			for _, side in { -1, 1 } do
				out:Add(
					Shape.ball(width * 0.085, 1):Paint(o.lip or INK):Scale(1, 1, 0.6),
					side * half,
					line(side) * width,
					0
				)
			end
			return out:Bare():Calm(0.6)
		end

		local form = OPEN[kind] or error("no mouth is called " .. tostring(kind))
		local tall = o.tall or width * form.tall
		local deep = Colour.of(o.deep or DEEP)
		local count, rows = if (o.sides or 20) < 16 then 10 else 16, if (o.sides or 20) < 16 then 2 else 3
		local function top(u: number): number
			return form.top(u) * tall
		end
		local function low(u: number): number
			return form.low(u) * tall
		end
		local function inside(_, y: number): number
			return Colour.mix(Colour.dark(deep, 0.45), Colour.light(deep, 0.06), math.clamp(-y / tall, 0, 1))
		end
		-- Between two lines, from left to right. bulge = how far its middle stands out.
		local function patch(
			from: number,
			to: number,
			under: any,
			over: any,
			bulge: number,
			z: number,
			tint: any
		)
			local before: { number }?
			local corner = out:Vertex(from * half, (under(from) + over(from)) / 2, z)
			local steps = math.max(6, math.floor(count * (to - from) / 2 + 0.5))
			for i = 1, steps - 1 do
				local t = 0.5 - math.cos(i / steps * math.pi) / 2
				local u = from + (to - from) * t
				local now = {}
				for k = 0, rows do
					local share = k / rows
					local round = math.sin(share * math.pi) * math.sin(t * math.pi) ^ 0.5
					now[k + 1] =
						out:Vertex(u * half, under(u) + (over(u) - under(u)) * share, z + bulge * round)
				end
				for k = 1, rows do
					if before then
						quad(out, before[k], now[k], now[k + 1], before[k + 1], tint)
					else
						triangle(out, corner, now[k], now[k + 1], tint)
					end
				end
				before = now
			end
			local last = out:Vertex(to * half, (under(to) + over(to)) / 2, z)
			for k = 1, rows do
				triangle(out, (before :: any)[k], last, (before :: any)[k + 1], tint)
			end
		end
		patch(-1, 1, low, top, 0, width * 0.004, inside)
		if o.tongue ~= false then
			local colour = Colour.of(o.tongue or TONGUE)
			local reach = if kind == "o" then 0.62 else 0.6
			patch(
				-reach,
				reach,
				function(u: number)
					return low(u) + tall * 0.02
				end,
				function(u: number)
					return low(u) + tall * (0.04 + 0.4 * math.sqrt(math.max(0, 1 - (u / reach) ^ 2)))
				end,
				width * 0.045,
				width * 0.012,
				function(x: number, y: number): number
					local fold = math.exp(-(x / width * 16) ^ 2) * 0.16
					return Colour.dark(Colour.light(colour, 0.12 * math.clamp(1 + y / tall, 0, 1)), fold, 0.8)
				end
			)
		end
		local teeth = o.teeth or 0
		if teeth ~= 0 then
			local all = if teeth == "row"
				then { { -0.74, 0.74, 0.24 } }
				elseif teeth == 1 then { { -0.02, 0.36, 0.3 } }
				else { { -0.34, -0.03, 0.32 }, { 0.03, 0.34, 0.32 } }
			for _, one in all do
				local middle, wide = (one[1] + one[2]) / 2, (one[2] - one[1]) / 2
				patch(one[1], one[2], function(u: number)
					return top(u) - tall * one[3] * (1 - math.min(1, math.abs((u - middle) / wide)) ^ 4) ^ 0.5
				end, function(u: number)
					return top(u) + tall * 0.02
				end, width * 0.035, width * 0.02, WHITE)
			end
		end
		-- The lip goes once around.
		local points = {}
		for i = 0, count do
			local u = -math.cos(i / count * math.pi)
			points[i + 1] = { u * half, top(u), 0 }
		end
		for i = 1, count - 1 do
			local u = math.cos(i / count * math.pi)
			table.insert(points, { u * half, low(u), 0 })
		end
		out:Add(
			Shape.tube(
				points,
				width * (o.thick or 0.04),
				{ closed = true, sides = 4, smooth = 1, soft = 180, colour = lip }
			)
		)
		return out:Bare():Calm(0.5)
	end

	function Faces.lay(shape: Any, body: Any, x: number, y: number, lift: number?): Any
		local middle = body:Front(x, y)
		if not middle then
			error(string.format("nothing of the body is at %.1f, %.1f", x, y))
		end
		local up = lift or 0
		return shape:Warp(function(px: number, py: number, pz: number)
			-- Beside the body it stays as deep as the last place that was on it.
			local z = body:Front(x + px, y + py) or body:Front(x + px * 0.8, y + py * 0.8) or middle
			return x + px, y + py, z + pz + up
		end)
	end

	-- What colour the body has at a place of its front.
	local function skinAt(body: Any, x: number, y: number): number
		local z = body:Front(x, y) or 0
		local best, colour = math.huge, 0xFFFFFF
		local f, bx, by, bz = body.f, body.x, body.y, body.z
		for i = 1, #f, 3 do
			local a, b, c = f[i], f[i + 1], f[i + 2]
			local far = ((bx[a] + bx[b] + bx[c]) / 3 - x) ^ 2
				+ ((by[a] + by[b] + by[c]) / 3 - y) ^ 2
				+ ((bz[a] + bz[b] + bz[c]) / 3 - z) ^ 2
			if far < best then
				best, colour = far, body.c[i]
			end
		end
		return colour
	end

	-- An eye on the body: turned with the skin, and so deep in it that its edge never floats.
	local function set(body: Any, into: Any, x: number, y: number, size: number, options: any)
		local z, nx, ny, nz = body:Front(x, y)
		if not z then
			error(string.format("no place for an eye at %.1f, %.1f", x, y))
		end
		-- Half of the way the skin turns: eyes that look forward, not at the walls.
		local turn, tilt = math.atan2(nx, nz) * 0.62, -math.asin(math.clamp(ny, -1, 1)) * 0.62
		local place = CFrame.new(x, y, z) * CFrame.Angles(0, turn, 0) * CFrame.Angles(tilt, 0, 0)
		local gap = 0
		for i = 0, 7 do
			local at = i / 8 * TAU
			local spot3 = place * Vector3.new(math.cos(at) * size * 0.5, math.sin(at) * size * 0.56, 0)
			local under = body:Front(spot3.X, spot3.Y)
			gap = math.max(gap, if under then spot3.Z - under else size * 0.12)
		end
		gap = math.min(gap, size * 0.3)
		local with = table.clone(options)
		with.deep = size * 0.24 + gap
		into:Add(Faces.eye(size, with), place * CFrame.new(0, 0, -gap))
	end

	function Faces.put(body: Any, options: any): Any
		local o = options or {}
		local x, y, size = o.x or 0, o.y or 0, o.size or 1
		local apart = size * (o.apart or 0.62)
		local skin = o.skin or skinAt(body, x, y + size * 0.7)
		local out = Shape.new()
		for _, side in { -1, 1 } do
			local with = table.clone(o)
			if side == 1 and o.one then
				for key, value in o.one do
					with[key] = value
				end
			end
			local look = with.look or { 0, 0 }
			-- Both a little towards the middle: that is what makes a look.
			with.look = { look[1] - side * 0.16, look[2] }
			with.side, with.skin, with.tall, with.deep = side, skin, with.eyeTall, nil
			set(body, out, x + side * apart, y, size, with)
			if o.brow then
				local thick, wide = size * (o.thick or 0.15), size * 0.98
				local tilt = if o.brow == true then 0 else o.brow
				local brow = Shape.tube(
					{ { -wide / 2, -thick * 0.4, 0 }, { 0, thick * 0.35, 0 }, { wide / 2, -thick * 0.4, 0 } },
					function(share)
						return thick * (0.36 + 0.3 * math.sin(math.clamp(share, 0, 1) * math.pi))
					end,
					{ sides = 6, smooth = 2, cap = "round", soft = 180, colour = o.hair or INK }
				)
				brow:Turn(0, 0, side * tilt):Minor()
				out:Add(Faces.lay(brow, body, x + side * apart, y + size * (o.brows or 0.86), size * 0.06))
			end
			if o.cheeks ~= false then
				local blush = if o.cheeks then Colour.of(o.cheeks) else Colour.mix(skin, 0xFF5A6E, 0.5)
				local cheek = Shape.new()
				local rx, ry = size * 0.36, size * 0.26
				spot(
					cheek,
					0,
					0,
					rx,
					ry,
					14,
					function()
						return 0
					end,
					size * 0.02,
					function(px: number, py: number): number
						return Colour.mix(
							blush,
							skin,
							math.clamp(math.sqrt((px / rx) ^ 2 + (py / ry) ^ 2), 0, 1) ^ 1.4
						)
					end
				)
				out:Add(
					Faces.lay(
						cheek:Bare(),
						body,
						x + side * (apart + size * 0.42),
						y - size * 0.72,
						size * 0.01
					)
				)
			end
		end
		if o.mouth ~= false then
			local width = size * (o.wide or 1)
			local mouth = Faces.mouth(width, {
				kind = o.mouth,
				sides = o.sides,
				tall = o.tall and size * o.tall,
				teeth = o.teeth,
				tongue = o.tongue,
				lip = o.lip,
				deep = o.within,
				thick = o.lips,
			})
			out:Add(Faces.lay(mouth, body, x, y - size * (o.drop or 0.82), size * 0.03))
		end
		return body:Add(out)
	end

	function Faces.free(options: any): (number, number, number, number, number, number) -> boolean
		local o = options or {}
		local x, y, size = o.x or 0, o.y or 0, o.size or 1
		local apart = size * (o.apart or 0.62)
		local places = {}
		for _, side in { -1, 1 } do
			table.insert(places, { x + side * apart, y, size * 0.62, size * 0.68 })
			if o.cheeks ~= false then
				table.insert(
					places,
					{ x + side * (apart + size * 0.42), y - size * 0.72, size * 0.4, size * 0.3 }
				)
			end
			if o.brow then
				table.insert(
					places,
					{ x + side * apart, y + size * (o.brows or 0.86), size * 0.56, size * 0.24 }
				)
			end
		end
		if o.mouth ~= false then
			local wide, tall = size * (o.wide or 1), size * (o.tall or 0.62 * (o.wide or 1))
			table.insert(places, { x, y - size * (o.drop or 0.82) - tall * 0.3, wide * 0.6, tall * 0.85 })
		end
		return function(px, py, _, _, _, nz)
			if nz <= 0 then
				return true
			end
			for _, at in places do
				if ((px - at[1]) / at[3]) ^ 2 + ((py - at[2]) / at[4]) ^ 2 < 1 then
					return false
				end
			end
			return true
		end
	end

	return Faces
end
