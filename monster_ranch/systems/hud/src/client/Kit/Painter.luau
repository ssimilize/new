--!native
--[[
	Painter: a shape and a stuff -> pixels. Light comes from the top left. Pure Luau.

		Painter.paint(shape, look, density, pause?) -> pixels (RGBA buffer), width, height
		    look = {
		        stuff = row of Stuffs,
		        tone = "page" | "bit" | "tag" | "main" | "soft" | "no",
		        kind = "patch" | "button" | "tag" | "cut",      cut: an outline sewn on, small and flat
		        seed = 1,
		        sewn = true,          false: no seam
		        base = Color3?,       another colour than the stuff's (a monster has its own)
		        thread = Color3?,
		        chalk = true?,        not there yet: only a line of tailor's chalk on what lies below
		        inset = 6.5, pitch = 8                          where the seam runs, a stitch every `pitch`
		        lift = 1,             how high it lies: the shadow
		        picture = { side, cells, colours }?      made of several pieces: cells[row * side + column + 1] = number of a
		                              colour (0 = nothing), as in Forms; the whole square lies over the shape
		        rim = points?         a figure on a piece of felt cut so much larger; the seam runs through that
		        dim = 0 to 1?         as if in shadow: there, but not now
		    }
	The picture is larger than the shape by Painter.AIR points on every side: shadow and tufts need room.
]]

local Light = require(game:GetService("ReplicatedStorage").Content.Light) :: any
local Weave = require(script.Parent.Weave)

local Painter = { AIR = 10 }

local AIR, SIDE = Painter.AIR, Weave.SIDE
local floor, sqrt, sin, cos, abs, max, min, exp =
	math.floor, math.sqrt, math.sin, math.cos, math.abs, math.max, math.min, math.exp
local readu8, writeu8, readi8 = buffer.readu8, buffer.writeu8, buffer.readi8

local LX, LY, LZ = -0.42, -0.66, 0.62 -- to the light

local function clamp(v: number): number
	return if v < 0 then 0 elseif v > 1 then 1 else v
end

local function smooth(a: number, b: number, v: number): number
	local u = clamp((v - a) / (b - a))
	return u * u * (3 - 2 * u)
end

-- A fixed roughness for a place on an edge: -1 to 1.
local function rough(x: number, y: number): number
	local v = sin(x * 12.9898 + y * 78.233) * 43758.5453
	return (v - floor(v)) * 2 - 1
end

local function ripple(t: number, seed: number): number
	return sin(t * 0.9 + seed) * 0.5 + sin(t * 2.13 + seed * 2.3) * 0.3 + sin(t * 4.7 + seed * 1.1) * 0.2
end

-- ─── How it is cut: what an edge adds to the distance. t runs along the edge ─────────

local CUT: { [string]: (number, number, number, number) -> number } = {
	hem = function(t, x, y)
		return rough(floor(x * 2.2), floor(y * 2.2)) * 0.28 + sin(t * 1.3) * 0.1
	end,
	crimp = function(t)
		return abs((t / 4.6) % 1 - 0.5) * 3 - 0.75
	end,
	brush = function(_, x, y, side)
		-- left and right the hairs leave the cloth one by one
		return if side > 0.6
			then ripple(y * 2.4, 2) * 1.5 + rough(1, floor(y * 1.7)) * 1.1
			else ripple(x * 0.16, 1) * 0.7
	end,
	tuft = function(t, x, y)
		return -abs(sin(t * 0.36 + 0.5)) * 2.1
			+ 0.9
			+ rough(floor(x * 1.8), floor(y * 1.8)) * 0.42
			+ ripple(t, 3) * 0.3
	end,
	round = function(t)
		return ripple(t * 0.13, 5) * 0.6
	end,
	gum = function(t)
		return ripple(t * 0.09, 2) * 0.5
	end,
}

function Painter.paint(shape: any, look: any, density: number, pause: (() -> ())?): (buffer, number, number)
	local stuff, kind = look.stuff, look.kind or "patch"
	local tone = stuff[look.tone or "page"]
	local seed = look.seed or 1
	local base: Color3 = look.base or tone.base
	local thread: Color3 = look.thread or tone.thread
	local shade: Color3 = stuff.shade
	-- a line of ink and what is printed beside it are drawn finer on a small figure: at 44 px they closed every gap
	local small = if kind == "cut" then math.clamp(shape.w / 46, 0.35, 1) else 1
	local lift = (look.lift or (if kind == "button" then 1.15 elseif kind == "cut" then 0.45 else 1)) * small
	local k = density
	local width, height = math.ceil((shape.w + AIR * 2) * k), math.ceil((shape.h + AIR * 2) * k)
	local pixels = buffer.create(width * height * 4)

	local weave = Weave.get(stuff.weave)
	local grain = stuff.grain * (if kind == "button" then 0.7 else 1)
	local cut = CUT[stuff.edge]
	local rim = look.rim or 0
	if rim > 0 then -- the figure lies on a piece of felt that was cut a little larger
		local own = shape
		shape = table.clone(own)
		shape.dist = function(x, y)
			local d, gx, gy = own.dist(x, y)
			return d - rim, gx, gy
		end
		shape.walk = function(deep)
			return own.walk(deep - rim)
		end
	end
	local dist = shape.dist
	local edge = stuff.edge
	local chalk = look.chalk == true
	local inset = look.inset or (if kind == "cut" then 2.6 elseif kind == "tag" then 4 else 6.5)
	local br, bg, bb = base.R, base.G, base.B
	local sr, sg, sb = shade.R, shade.G, shade.B
	local tr, tg, tb = thread.R, thread.G, thread.B
	local puff = stuff.puff * (if kind == "cut" then 0.8 elseif kind == "tag" then 0.35 else 1)
	local shine = stuff.shine
	local thick = if kind == "button"
		then 2.6
		elseif kind == "tag" then 1.4
		elseif kind == "cut" then 1.8
		else 2.6
	-- a page of film is a lit screen in a black frame; its foil sibling has paper inside a folded rim
	local frame = if edge == "reel" and kind == "patch"
		then 12.5
		elseif edge == "crimp" and look.tone == "page" then 9
		else 0
	local isButton, isPatch = kind == "button", kind == "patch"
	local ink = edge == "ink"
	local clear = if isPatch or isButton then stuff.alpha or 1 else 1
	local deep = 24
	local picture = look.picture
	local dim = look.dim or 0

	-- Which piece of a picture lies here: the 25 cells around vote, so pieces have round edges and not steps.
	local tones = {}
	local votes, across = table.create(12, 0), table.create(5, 0)
	if picture then
		for i, colour in picture.colours do
			tones[i] = { colour.R, colour.G, colour.B }
		end
	end
	-- how much the vote changes over one pixel: so wide is the soft step between two pieces
	local step1 = if picture then 0.75 * picture.side / (shape.w * k) else 1
	local function piece(x: number, y: number): (number, number, number)
		local side, cells = picture.side, picture.cells
		local u, v = x / shape.w * side - 0.5, y / shape.h * side - 0.5
		local i, j = floor(u + 0.5), floor(v + 0.5)
		local fx, fy = u - i, v - j
		for n = 1, #tones do
			votes[n] = 0
		end
		for step = -2, 2 do
			across[step + 3] = exp(-0.42 * (step - fx) * (step - fx))
		end
		for row = -2, 2 do
			local r = j + row
			if r >= 0 and r < side then
				local wy = exp(-0.42 * (row - fy) * (row - fy))
				local from = r * side + i + 1
				for column = -2, 2 do
					local c = i + column
					if c >= 0 and c < side then
						local id = cells[from + column]
						if id > 0 then
							votes[id] += wy * across[column + 3]
						end
					end
				end
			end
		end
		local best, much, next, second = 0, 0, 0, 0
		for n = 1, #tones do
			local own = votes[n]
			if own > much then
				best, much, next, second = n, own, best, much
			elseif own > second then
				next, second = n, own
			end
		end
		return best, (much - second) / max(much + second, 0.01), next
	end

	local function put(at: number, r: number, g: number, b: number, a: number)
		writeu8(pixels, at, floor(clamp(r) * 255 + 0.5))
		writeu8(pixels, at + 1, floor(clamp(g) * 255 + 0.5))
		writeu8(pixels, at + 2, floor(clamp(b) * 255 + 0.5))
		writeu8(pixels, at + 3, floor(clamp(a) * 255 + 0.5))
	end

	if not chalk and kind ~= "thread" then
		for row = 0, height - 1 do
			local y = (row + 0.5) / k - AIR
			local weaveRow = floor((y + 64) * 2) % SIDE * SIDE
			for column = 0, width - 1 do
				local x = (column + 0.5) / k - AIR
				local d, gx, gy = dist(x, y)
				if d > AIR + 4 then
					continue
				end
				local t = if abs(gx) > abs(gy) then y else x
				if shape.round then
					t = math.atan2(gy, gx) * shape.w * 0.5
				end
				local e = -d
				if cut and e < 6 then
					e -= cut(t, x, y, abs(gx)) * (if kind == "cut"
						then 0.35
						elseif kind == "tag" then 0.4
						else 1)
				end
				local cover = clamp(e * k + 0.5)
				local r, g, b, a = sr, sg, sb, 0

				-- what it throws on the world below: a tight dark line and a soft wide one
				if cover < 1 then
					local low = dist(x - 0.6 * lift, y - 2.2 * lift)
					local wide = dist(x - 1.2 * lift, y - 4.2 * lift)
					local tight = 0.42 * (1 - smooth(-1, 1.6 * lift + 0.4, low))
					local soft = 0.3 * (1 - smooth(-3, 7 * lift, wide))
					a = 1 - (1 - tight) * (1 - soft)
					if ink then -- an old comic has no soft shadow: it is printed, a little beside the line
						a = 0.9 * clamp(0.5 - dist(x - 2.4 * lift, y - 3 * lift) * k)
					elseif stuff.glow then
						local glow = stuff.glow
						local much = 0.55 * (1 - smooth(-1, 8, d)) ^ 1.6
						r, g, b =
							sr + (glow.R - sr) * 0.75, sg + (glow.G - sg) * 0.75, sb + (glow.B - sb) * 0.75
						a = max(much, a * 0.4)
						if a > much then
							r, g, b = sr, sg, sb
						end
					end
				end

				if cover > 0 then
					local cr, cg, cb, ca = br, bg, bb, clear
					local ix, iy = -gx, -gy -- into the shape
					if picture and e > rim then
						local id, clear1, other = piece(x, y)
						local own = tones[id]
						if own then
							cr, cg, cb = own[1], own[2], own[3]
							local beside = tones[other]
							if beside and clear1 < step1 then
								local mix = 0.5 - 0.5 * clear1 / step1
								cr, cg, cb =
									cr + (beside[1] - cr) * mix,
									cg + (beside[2] - cg) * mix,
									cb + (beside[3] - cb) * mix
							end
							if clear1 < 0.45 then -- where two pieces meet
								local dark = 0.22 * (1 - clear1 / 0.45)
								cr, cg, cb =
									cr + (sr - cr) * dark, cg + (sg - cg) * dark, cb + (sb - cb) * dark
							end
						end
					end
					local light = 0
					if rim > 0 and e < rim and e > rim - 2.4 then -- the figure throws a little shadow on its felt
						light = -0.42 * (1 - (rim - e) / 2.4) * (if gx + gy > 0 then 1 else 0.4)
					end
					local grainHere = readi8(weave, weaveRow + floor((x + 64) * 2) % SIDE) / 127 * grain

					if e < deep then
						-- The height of the stuffing: how steeply it rises towards the middle.
						local rise = 0
						if isButton then
							if e < 3.4 then
								rise = 1.5 * (1 - e / 3.4)
							elseif e > 5 and e < 8.4 then
								rise = -1.1 * sin((e - 5) / 3.4 * 3.1416)
							end
						else
							if e < thick then
								rise = 1.15 * (1 - e / thick) * max(puff, 0.5)
							elseif rim > 0 and e >= rim and e < rim + 2.6 then
								rise = 1.3 * (1 - (e - rim) / 2.6) * max(puff, 0.6)
							end
							if puff > 0 and e > inset - 3.2 and e < inset then
								rise -= 0.55 * puff * ((e - inset + 3.2) / 3.2)
							elseif e >= inset and e < inset + 12 then
								rise += 0.6 * puff * (1 - (e - inset) / 12) ^ 2
							end
						end
						if rise ~= 0 and not ink then
							local nx, ny = -rise * ix, -rise * iy
							local long = sqrt(nx * nx + ny * ny + 1)
							local lit = (nx * LX + ny * LY + LZ) / long
							light = (lit - LZ) * 0.95
							if shine > 0 then
								light += max(0, lit) ^ 22 * shine * 0.75
							end
						end
					end

					if ink then
						-- colour and line are two printings, and the colour never sits quite right
						local line = (if kind == "cut" then 1.5 else 2.1) * small
							+ ripple(t * 0.12, seed) * 0.55 * small
						local shift = -dist(x + 1.1, y + 0.9)
						local under = -dist(x + 3.6, y + 4.6)
						local dark = 0
						if under < line + 2.4 and not isButton then
							dark = 0.13
						end
						-- half-tone: the dots grow towards the lower right
						local far = clamp((x / shape.w + y / shape.h) / 2 - 0.42)
						local u, v = (x + y) / 4.4, (x - y) / 4.4
						local du, dv = u - floor(u) - 0.5, v - floor(v) - 0.5
						local dot = sqrt(du * du + dv * dv) * 4.4
						local size = far * (if isButton then 3.2 else 2.5)
						local spots = clamp((size - dot) * k + 0.5)
							* (if look.tone == "page" then 0.1 else 0.2)
						dark = max(dark, spots)
						if isButton then
							local dish = abs(e - 6.2) - 0.55
							dark = max(dark, 0.85 * clamp(0.5 - dish * k) * clamp(0.62 + (gx + gy) * 0.55))
							if e > 2.4 and e < 5.6 and gx + gy < -0.95 then
								light += 0.5
							end
						end
						if rim > 0 and abs(e - rim) < 0.55 then
							dark = max(dark, 0.95)
						end
						if shift < line * 0.5 and not picture then -- where the colour does not reach, the paper is bare
							cr, cg, cb = 1, 0.96, 0.86
						end
						cr += (tr - cr) * dark
						cg += (tg - cg) * dark
						cb += (tb - cb) * dark
						local lineHere = clamp((line - e) * k + 0.5)
						local lr, lg, lb = sr, sg, sb
						if look.tone == "tag" then
							lr, lg, lb = 1, 0.95, 0.83
							lineHere *= clamp((e - 1.4) * k + 0.5) * 0.9
						end
						cr += (lr - cr) * lineHere
						cg += (lg - cg) * lineHere
						cb += (lb - cb) * lineHere
						if lineHere > 0.5 then
							grainHere *= 0.4
						end
					elseif edge == "gum" then
						-- light goes in at the top and gathers at the bottom
						local low = clamp(y / shape.h)
						light += (low - 0.35) * 0.2
						local rim = smooth(4.5, 0.5, e)
						cr += (cr * -0.28 + sr * 0.2) * rim * 0.5
						cg += (cg * -0.28 + sg * 0.2) * rim * 0.5
						cb += (cb * -0.2 + sb * 0.2) * rim * 0.5
						ca = clear + (1 - clear) * rim
						if gy > 0.35 and e > 1.2 and e < 3.4 then
							light += 0.42 * (gy - 0.35)
						end
						-- the window in every sweet
						local gloss = clamp(
							0.5
								- (
										abs(e - (if isButton then 5.2 else 4.4))
										- (if kind == "cut" then 0.5 else 1.1)
									)
									* k
						)
						local face = -(gx * 0.55 + gy * 0.83)
						light += gloss * smooth(0.72, 0.95, face) * 0.62
					elseif edge == "crimp" then
						local hem = if frame > 0 then frame else 7
						if frame > 0 and e >= frame then -- the paper
							grainHere *= 0.16
							light -= 0.24 * exp(-(e - frame) / 2.2)
						else
							if frame > 0 then
								local gold = stuff.bit.base
								cr, cg, cb = gold.R, gold.G, gold.B
							end
							if not isButton and e < hem then
								light += sin(t / 4.6 * 6.2832) * 0.13 * (1 - e / hem)
							end
							-- foil shows a little of every colour
							local hue = sin((x * 0.6 + y) * 0.05 + grainHere * 9)
							cr += 0.05 * hue
							cb += 0.07 * sin((x - y) * 0.04 + 2)
							cg -= 0.03 * hue
							grainHere *= 1.25
						end
					elseif edge == "brush" then
						local ridge = smooth(3, 0.6, e)
						light -= ridge * 0.1
						local wander = readi8(weave, weaveRow + floor(x * 0.7 + 640) % SIDE) / 127
						-- the brush was not washed: some of the last colour is still in it
						local last = clamp((wander - 0.055) * 9) * (if look.tone == "page" then 0.22 else 0.3)
						cr += (tr - cr) * last
						cg += (tg - cg) * last
						cb += (tb - cb) * last
						if look.tone == "page" and e < 11 then
							local rim = smooth(11, 7, e + ripple(t * 0.35, 4) * 2.2)
							local paint = stuff.bit.base
							cr += (paint.R - cr) * rim
							cg += (paint.G - cg) * rim
							cb += (paint.B - cb) * rim
							light += rim * grainHere * 0.9
						end
					elseif edge == "reel" then
						if frame > 0 and e < frame then
							cr, cg, cb = 0.125, 0.11, 0.1
							grainHere *= 0.5
							light += 0.1 * smooth(1.2, 0, abs(e - 1.6))
						elseif frame > 0 then
							local far =
								sqrt(((x / shape.w - 0.5) * 1.5) ^ 2 + ((y / shape.h - 0.5) * 1.5) ^ 2)
							light += 0.05 - far * far * 0.2 - 0.3 * exp(-(e - frame) / 1.5)
						end
					elseif edge == "tuft" then
						light += smooth(5, 0, e) * (if gy > 0 then -0.16 else 0.1)
						light -= 0.06 * abs(cos(t * 0.36 + 0.5)) * smooth(6, 1, e)
					elseif edge == "halo" then
						local face = -(gx * 0.6 + gy * 0.8)
						local rim = smooth(2.6, 0.7, e) * smooth(-0.35, 0.9, face)
						local moon = stuff.main.base
						if look.tone == "main" then
							moon = Color3.new(1, 1, 0.95)
							-- craters
							for i = 1, 4 do
								local ox, oy =
									sin(i * 2.4 + seed) * shape.w * 0.33, cos(i * 3.7 + seed) * shape.h * 0.3
								local far = sqrt((x - shape.w / 2 - ox) ^ 2 + (y - shape.h / 2 - oy) ^ 2)
									- 2
									- i % 3 * 1.3
								light -= 0.1 * clamp(0.5 - far)
								light += 0.12 * clamp(1 - abs(far - 0.6)) * (if (y - shape.h / 2 - oy)
										> 0
									then 1
									else -0.5)
							end
						end
						cr += (moon.R - cr) * rim * 0.8
						cg += (moon.G - cg) * rim * 0.8
						cb += (moon.B - cb) * rim * 0.8
					elseif edge == "hem" and not isButton then
						light -= 0.05 * smooth(1.4, 0, abs(e - inset - 3.4)) -- where the cloth is folded under
					end

					if kind == "tag" and not ink then -- woven: a thread over, a thread under
						light += sin(x * 3.1) * sin(y * 3.1) * 0.035
					end

					light += grainHere
					if light > 0 then
						light = min(light, 0.85)
						cr += (1 - cr) * light
						cg += (1 - cg) * light
						cb += (1 - cb) * light
					else
						-- darker is not greyer: it goes towards the shade of this stuff
						local much = min(-light * 1.25, 0.8)
						cr += (sr * 0.55 + cr * 0.35 - cr) * much
						cg += (sg * 0.55 + cg * 0.35 - cg) * much
						cb += (sb * 0.55 + cb * 0.35 - cb) * much
					end
					if dim > 0 then
						local mean = cr * 0.3 + cg * 0.59 + cb * 0.11
						cr += (mean * 0.45 + sr * 0.55 - cr) * dim
						cg += (mean * 0.45 + sg * 0.55 - cg) * dim
						cb += (mean * 0.45 + sb * 0.55 - cb) * dim
					end
					local ac = cover * ca
					local all = ac + a * (1 - ac)
					r = (cr * ac + r * a * (1 - ac)) / all
					g = (cg * ac + g * a * (1 - ac)) / all
					b = (cb * ac + b * a * (1 - ac)) / all
					a = all
				end
				if a > 0.002 then
					put((row * width + column) * 4, r, g, b, a)
				end
			end
			if pause and row % 8 == 7 then
				pause()
			end
		end
	end

	-- ─── The seam ────────────────────────────────────────────────────────────────

	-- Paints over one place: colour with cover a; erase = the world is seen through it.
	local function over(
		column: number,
		row: number,
		r: number,
		g: number,
		b: number,
		a: number,
		erase: boolean?
	)
		if column < 0 or row < 0 or column >= width or row >= height or a <= 0.003 then
			return
		end
		local at = (row * width + column) * 4
		local pr, pg, pb, pa =
			readu8(pixels, at) / 255,
			readu8(pixels, at + 1) / 255,
			readu8(pixels, at + 2) / 255,
			readu8(pixels, at + 3) / 255
		if erase then
			put(at, pr, pg, pb, pa * (1 - a))
			return
		end
		local all = a + pa * (1 - a)
		put(
			at,
			(r * a + pr * pa * (1 - a)) / all,
			(g * a + pg * pa * (1 - a)) / all,
			(b * a + pb * pa * (1 - a)) / all,
			all
		)
	end

	-- Calls paint(along 0..1, across in points, column, row) for all pixels near the line from a to b.
	local function near(
		ax: number,
		ay: number,
		bx: number,
		by: number,
		reach: number,
		paint: (number, number, number, number) -> ()
	)
		local dx, dy = bx - ax, by - ay
		local long2 = max(dx * dx + dy * dy, 1e-6)
		local long = sqrt(long2)
		for row = floor((min(ay, by) - reach + AIR) * k), floor((max(ay, by) + reach + AIR) * k) do
			for column = floor((min(ax, bx) - reach + AIR) * k), floor((max(ax, bx) + reach + AIR) * k) do
				local x, y = (column + 0.5) / k - AIR - ax, (row + 0.5) / k - AIR - ay
				paint((x * dx + y * dy) / long2, (x * dy - y * dx) / long, column, row)
			end
		end
	end

	-- One capsule with light on it: a thread, a sweet, a wire.
	local function capsule(ax: number, ay: number, bx: number, by: number, half: number, o: any)
		local long = sqrt((bx - ax) ^ 2 + (by - ay) ^ 2)
		local nx, ny = (by - ay) / long, -(bx - ax) / long
		local facing = nx * LX + ny * LY
		local function away(u: number, v: number): number
			local past = if u < 0 then -u * long elseif u > 1 then (u - 1) * long else 0
			return sqrt(past * past + v * v)
		end
		if o.shadow then
			near(ax + 0.5, ay + 1.1, bx + 0.5, by + 1.1, half + 2, function(u, v, column, row)
				over(column, row, sr, sg, sb, o.shadow * (1 - smooth(half - 0.6, half + 1.2, away(u, v))))
			end)
		end
		near(ax, ay, bx, by, half + 1, function(u, v, column, row)
			local far = away(u, v)
			local cover = clamp((half - far) * k + 0.5)
			if cover <= 0 then
				return
			end
			local s = clamp(far / half)
			local lit = v / half * facing * (o.round or 0.5) + (o.up or 0.08) * (1 - s)
			if o.ply then -- two strands turned around each other
				lit += sin((u * long * 1.0 + v * 1.5) * o.ply) * 0.15
			end
			if o.gloss then
				lit += o.gloss * clamp(1 - abs(v / half * (if facing > 0 then 1 else -1) - 0.42) * 4) * clamp(
					1.15 - abs(u - 0.4) * 2.2
				)
			end
			local r, g, b = o.r or tr, o.g or tg, o.b or tb
			if lit > 0 then
				r, g, b = r + (1 - r) * lit, g + (1 - g) * lit, b + (1 - b) * lit
			else
				r, g, b = r + (sr - r) * -lit, g + (sg - g) * -lit, b + (sb - b) * -lit
			end
			over(column, row, r, g, b, cover * (o.a or 1))
		end)
	end

	-- The cloth is drawn together where the needle went in.
	local function hole(x: number, y: number, ix: number, iy: number, much: number)
		near(x, y, x + ix * 0.01, y + iy * 0.01, 2.2, function(_, _, column, row)
			local dx, dy = (column + 0.5) / k - AIR - x, (row + 0.5) / k - AIR - y
			over(column, row, sr, sg, sb, 0.5 * much * (1 - smooth(0.3, 1.9, sqrt(dx * dx + dy * dy))))
		end)
		if much > 0.6 then
			for _, way in { 1, -1 } do
				local long = if way > 0 then 6 else 3
				near(x, y, x + ix * long * way, y + iy * long * way, 1.6, function(u, v, column, row)
					if u > 0 and u < 1 then
						local fold = v / 1.3
						local power = (1 - u) * much * max(0, 1 - fold * fold)
						if fold > 0 then
							over(column, row, 1, 1, 1, power * 0.2 * fold * 2)
						else
							over(column, row, sr, sg, sb, power * 0.24 * -fold * 2)
						end
					end
				end)
			end
		end
	end

	local SEAMS: { [string]: (number, number, number, number, number, number, number) -> () } = {
		ink = function(ax, ay, bx, by, _, _, i)
			local w = 0.75 + 0.2 * rough(i, 3)
			capsule(ax, ay, bx, by, w * (if kind == "cut" then 0.75 else 1), { round = 0, up = 0 })
		end,
		candy = function(ax, ay, bx, by)
			capsule(
				ax,
				ay,
				bx,
				by,
				if kind == "cut" then 0.9 else 1.35,
				{ shadow = 0.3, round = 0.5, up = 0.1, gloss = 0.75 }
			)
		end,
		groove = function(ax, ay, bx, by)
			local half = if kind == "cut" then 0.9 else 1.6
			capsule(ax, ay, bx, by, half, {
				round = -0.9,
				up = -0.42,
				r = br * 0.72 + sr * 0.1,
				g = bg * 0.72 + sg * 0.1,
				b = bb * 0.72 + sb * 0.1,
			})
			capsule(
				ax + 0.5,
				ay + half + 0.2,
				bx + 0.5,
				by + half + 0.2,
				0.5,
				{ r = 1, g = 0.95, b = 0.86, a = 0.42, round = 0, up = 0 }
			)
		end,
		yarn = function(ax, ay, bx, by, ix, iy)
			local half = if kind == "cut" then 0.85 else 1.3
			hole(ax, ay, ix, iy, if kind == "cut" then 0.4 else 1)
			hole(bx, by, ix, iy, if kind == "cut" then 0.4 else 1)
			capsule(ax, ay, bx, by, half, { shadow = 0.4, round = 0.55, up = 0.1, ply = 3.4 })
		end,
		wire = function(ax, ay, bx, by, ix, iy)
			hole(ax, ay, ix, iy, 0.45)
			hole(bx, by, ix, iy, 0.45)
			capsule(
				ax,
				ay,
				bx,
				by,
				if kind == "cut" then 0.6 else 0.85,
				{ shadow = 0.5, round = 0.8, up = 0.15, gloss = 0.9 }
			)
		end,
		dab = function(ax, ay, bx, by, ix, iy, i)
			local w = (if kind == "cut" then 0.9 else 1.5) * (1 + 0.25 * rough(i, 7))
			local wobble = rough(i, 9) * 0.7
			capsule(
				ax + ix * wobble,
				ay + iy * wobble,
				bx - ix * wobble,
				by - iy * wobble,
				w,
				{ shadow = 0.28, round = 0.35, up = 0.05, ply = 0.9, gloss = 0.3 }
			)
		end,
		ribbon = function(ax, ay, bx, by, ix, iy)
			hole(ax, ay, ix, iy, 0.7)
			hole(bx, by, ix, iy, 0.7)
			capsule(
				ax,
				ay,
				bx,
				by,
				if kind == "cut" then 0.9 else 1.6,
				{ shadow = 0.3, round = 0.4, up = 0.16 }
			)
		end,
		star = function(ax, ay, bx, by, _, _, i)
			capsule(ax, ay, bx, by, if kind == "cut" then 0.45 else 0.6, { round = 0.2, up = 0.25 })
			if i % 4 == 0 and kind ~= "cut" then
				local x, y = bx + (bx - ax) * 0.3, by + (by - ay) * 0.3
				for turn = 0, 3 do
					local dx, dy = cos(turn * 0.785), sin(turn * 0.785)
					local long = if turn % 2 == 0 then 3 else 1.6
					capsule(
						x - dx * long,
						y - dy * long,
						x + dx * long,
						y + dy * long,
						0.4,
						{ round = 0, up = 0.55 }
					)
				end
			end
		end,
	}

	local function stitches(
		line: { number },
		pitch: number,
		share: number,
		sew: (number, number, number, number, number, number, number) -> ()
	)
		local count = #line // 2
		if count < 4 then
			return
		end
		local total, lengths = 0, {}
		for i = 0, count - (if shape.open then 2 else 1) do
			local j = (i + 1) % count
			lengths[i] =
				sqrt((line[j * 2 + 1] - line[i * 2 + 1]) ^ 2 + (line[j * 2 + 2] - line[i * 2 + 2]) ^ 2)
			total += lengths[i]
		end
		local number = max(3, floor(total / pitch + 0.5))
		local each = total / number
		local i, gone = 0, 0
		local function at(far: number): (number, number)
			while far > gone + lengths[i] and i < count - (if shape.open then 2 else 1) do
				gone += lengths[i]
				i += 1
			end
			local j = (i + 1) % count
			local u = clamp((far - gone) / max(lengths[i], 1e-6))
			return line[i * 2 + 1] + (line[j * 2 + 1] - line[i * 2 + 1]) * u,
				line[i * 2 + 2] + (line[j * 2 + 2] - line[i * 2 + 2]) * u
		end
		for n = 0, number - 1 do
			-- by hand: not two stitches are the same
			local from = (n + 0.5 - share / 2 + rough(n, seed) * 0.04) * each
			local ax, ay = at(from)
			local bx, by = at(from + each * share * (1 + rough(n, seed + 5) * 0.06))
			local mx, my = (ax + bx) / 2, (ay + by) / 2
			local _, gx, gy = dist(mx, my)
			sew(ax, ay, bx, by, -gx, -gy, n)
			if pause and n % 6 == 5 then
				pause()
			end
		end
	end

	-- The eyes of a cloth animal: two beads of glass, sewn on. A little larger than they were, for they must be seen.
	local function bead(eye: any)
		local x, y = eye[1] * shape.w, eye[2] * shape.h
		local least = 1.9
		local rx, ry = max(eye[3] * shape.w * 1.06, least * 0.85), max(eye[4] * shape.h * 1.06, least)
		local iris: Color3 = eye[5]
		local long = max(rx, ry)
		local shadow = clamp(long / 3)
		if eye[6] then -- asleep: a lash, bowed down
			local wide, thin = max(rx, 1.6), max(0.75, rx * 0.24)
			near(x, y, x + 0.01, y, wide + 2, function(_, _, column, row)
				local dx, dy = (column + 0.5) / k - AIR - x, (row + 0.5) / k - AIR - y
				local bow = wide * 0.55 * (1 - (dx / wide) ^ 2)
				if abs(dx) <= wide then
					over(
						column,
						row,
						sr * 0.6,
						sg * 0.6,
						sb * 0.6,
						clamp((thin - abs(dy - bow + wide * 0.2)) * k + 0.5)
					)
				end
			end)
			return
		end
		near(x, y, x + 0.01, y, long + 2.5, function(_, _, column, row)
			local dx, dy = (column + 0.5) / k - AIR - x, (row + 0.5) / k - AIR - y
			local u, v = dx / rx, dy / ry
			local far = sqrt(u * u + v * v)
			local short = min(rx, ry)
			-- the dent it makes, then the glass
			over(column, row, sr * 0.6, sg * 0.6, sb * 0.6, 0.5 * shadow * (1 - smooth(1, 1.35, far)))
			local cover = clamp((1 - far) * short * k + 0.5)
			if cover <= 0 then
				return
			end
			local low = smooth(-0.1, 0.95, v) * smooth(1, 0.6, far) -- light gathers at the bottom of the glass
			local r, g, b = 0.09, 0.05, 0.12
			r, g, b = r + (iris.R * 1.1 - r) * low, g + (iris.G * 1.1 - g) * low, b + (iris.B * 1.1 - b) * low
			local pupil = smooth(0.62, 0.42, far) * 0.75
			r, g, b = r * (1 - pupil), g * (1 - pupil), b * (1 - pupil)
			over(column, row, r, g, b, cover)
			local gx, gy = u + 0.32, v + 0.4
			over(column, row, 1, 1, 1, cover * clamp((0.34 - sqrt(gx * gx + gy * gy)) * short * k + 0.5))
			gx, gy = u - 0.36, v - 0.4
			over(
				column,
				row,
				1,
				1,
				1,
				cover * 0.7 * clamp((0.17 - sqrt(gx * gx + gy * gy)) * short * k + 0.5)
			)
		end)
	end
	if picture and picture.eyes then
		for _, eye in picture.eyes do
			bead(eye)
		end
	end

	if chalk then
		-- Tailor's chalk: dry, broken by the weave below it, twice where the hand went over it again.
		local line = shape.walk(0.8)
		local cr, cg, cb = 1, 0.98, 0.92
		stitches(line, 5.2, 0.62, function(ax, ay, bx, by, _, _, i)
			near(ax + 0.4, ay + 0.8, bx + 0.4, by + 0.8, 2.6, function(u, v, column, row)
				if u > -0.1 and u < 1.1 then
					over(column, row, sr, sg, sb, 0.34 * (1 - smooth(0.5, 2.2, abs(v))))
				end
			end)
			near(ax, ay, bx, by, 1.6, function(u, v, column, row)
				if u > -0.05 and u < 1.05 then
					local dry = 0.75 + 0.25 * rough(column // 2, row // 2)
					over(column, row, cr, cg, cb, clamp((0.95 + 0.12 * rough(i, 1) - abs(v)) * k + 0.5) * dry)
				end
			end)
		end)
		return pixels, width, height
	end

	if kind == "thread" and stuff.seam == "holes" then
		stitches(shape.walk(0), look.pitch or 8, 0.62, function(ax, ay, bx, by)
			capsule(ax, ay, bx, by, 1.2, { shadow = 0.4, r = 0.95, g = 0.86, b = 0.66, round = 0.3, up = 0 })
		end)
	elseif look.sewn ~= false and kind ~= "button" then
		if stuff.seam == "holes" then
			-- The holes of a film: along the two long sides.
			if kind == "patch" then
				local pitch = 9.4
				for _, y in { 6.3, shape.h - 6.3 } do
					local number = floor((shape.w - 22) / pitch)
					local from = (shape.w - (number - 1) * pitch) / 2
					for i = 0, number - 1 do
						local x = from + i * pitch
						near(x, y, x + 0.01, y, 5, function(_, _, column, row)
							local px, py =
								abs((column + 0.5) / k - AIR - x) - 1.5, abs((row + 0.5) / k - AIR - y) - 1.3
							local far = sqrt(max(px, 0) ^ 2 + max(py, 0) ^ 2) + min(max(px, py), 0) - 1.1
							over(column, row, 0, 0, 0, clamp(0.5 - far * k) * 0.94, true)
							over(column, row, 0.55, 0.5, 0.45, clamp(1 - abs(far - 0.45) * k * 0.8) * 0.5)
						end)
					end
				end
			else
				stitches(shape.walk(inset), 5.4, 0.42, function(ax, ay, bx, by)
					capsule(ax, ay, bx, by, 0.55, { r = 0.95, g = 0.86, b = 0.66, round = 0, up = 0 })
				end)
			end
		else
			local pitch = look.pitch or (if kind == "cut" then 5.4 elseif kind == "tag" then 6 else 9)
			stitches(shape.walk(inset), pitch, 0.6, SEAMS[stuff.seam])
		end
	elseif isButton and look.sewn ~= false then
		-- Sewn on over its rim, at four places: that is what makes it a button.
		local cx, cy = shape.w / 2, shape.h / 2
		local long = shape.w > shape.h * 1.3
		for i = 0, 3 do
			local x, y, dx, dy
			if long then
				-- a toggle hangs on both ends
				local side = if i < 2 then -1 else 1
				dx, dy = side, (if i % 2 == 0 then -0.42 else 0.42)
				x, y = cx + side * (shape.w / 2 - 8.5), cy + (if i % 2 == 0 then -1 else 1) * shape.h * 0.15
			else
				local turn = 0.785 + i * 1.5708
				dx, dy = cos(turn), sin(turn)
				x, y = cx + dx * (shape.w / 2 - 8.2), cy + dy * (shape.h / 2 - 8.2)
			end
			local out = if long then 10 else 9.4
			near(x, y, x + 0.01, y, 2.4, function(_, _, column, row)
				local far = sqrt(((column + 0.5) / k - AIR - x) ^ 2 + ((row + 0.5) / k - AIR - y) ^ 2)
				over(column, row, sr, sg, sb, 0.85 * clamp((1.7 - far) * k + 0.5))
			end)
			for _, side in { -1, 1 } do
				local ox, oy = -dy * side * 0.95, dx * side * 0.95
				local options: any = if ink
					then { round = 0, up = 0, r = sr, g = sg, b = sb }
					else {
						shadow = 0.45,
						round = 0.5,
						up = 0.12,
						ply = 3.4,
						gloss = if shine > 0.5 then 0.6 else nil,
					}
				capsule(
					x + ox,
					y + oy,
					x + dx * out + ox * 1.25,
					y + dy * out + oy * 1.25,
					if ink then 0.7 else 0.95,
					options
				)
			end
		end
	end
	return pixels, width, height
end

--[[
	A light, 1 Big, drawn as the one in the world is: a white core, warm gold around it, a halo. glow 0 to 1: 1 = free, it
	shines; 0 = it sits in a body: a golden button without core and halo.
	hollow = true: the place of one that is not there, a ring of thread.
]]
function Painter.bead(size: number, look: any, density: number): (buffer, number, number)
	local k, air = density, size * 0.55
	local side = math.ceil((size + air * 2) * k)
	local pixels = buffer.create(side * side * 4)
	local r0 = size / 2
	local glow = look.glow or 0
	for row = 0, side - 1 do
		for column = 0, side - 1 do
			local x, y = (column + 0.5) / k - air - r0, (row + 0.5) / k - air - r0
			local d = sqrt(x * x + y * y)
			local r, g, b, a = 1, 0.8, 0.2, 0
			if look.dark then -- a light that is missing: a hole burnt in the cloth, with a thin rim of thread
				local hole = clamp((r0 - d) * k + 0.5)
				local rim = clamp((1 - abs(d - r0)) * k + 0.5)
				a = max(hole, rim, 0.35 * clamp(1 - (d - r0) / 2.4))
				local deep = 0.5 + 0.5 * clamp((y + r0) / size)
				r, g, b = 0.17 * deep, 0.07 * deep, 0.2 * deep
				r, g, b = r + (1 - r) * rim, g + (0.95 - g) * rim, b + (0.84 - b) * rim
			elseif look.hollow then
				local ring = clamp((0.8 - abs(d - r0 + 1.2)) * k + 0.5)
				local turn = math.atan2(y, x)
				a = ring * (if sin(turn * 7) > -0.35 then 0.9 else 0)
				local under = clamp((1.4 - abs(sqrt(x * x + (y - 0.8) ^ 2) - r0 + 1.2)) * 0.8) * 0.4
				r, g, b = 1, 0.97, 0.88
				if a < 0.05 then
					r, g, b, a = 0.1, 0.06, 0.16, under
				end
			else
				local cover = clamp((r0 - d) * k + 0.5)
				-- outside: its light, or its shadow
				if glow > 0 then
					-- the light of the world itself (content/Light), its halo drawn in to the air a bead has
					local reach = 1 + (d / r0 - 1) * (Light.HALO_WIDE - 1) * r0 / air
					local far = (if d > r0 then reach / (d / r0) else 1) / (r0 * Light.HALO_WIDE)
					r, g, b, a = Light.glow(x * far, -y * far)
					a *= glow
					local lr, lg, lb, la = Light.orb(x / r0 * Light.ORB, -y / r0 * Light.ORB)
					local all = la + a * (1 - la)
					if all > 0 then
						r = (lr * la + r * a * (1 - la)) / all
						g = (lg * la + g * a * (1 - la)) / all
						b = (lb * la + b * a * (1 - la)) / all
					end
					a = all
				else
					a = 0.4 * clamp(1 - (sqrt(x * x + (y - 1.2) ^ 2) - r0 + 0.6) / 1.8)
					r, g, b = 0.16, 0.08, 0.16
				end
				if cover > 0 and glow <= 0 then -- sewn in: a button of its gold, without the fire
					local u = d / r0
					local nz = sqrt(max(0, 1 - u * u))
					local v = 0.62 + 0.42 * (x / r0 * LX + y / r0 * LY + nz * LZ)
					local gold, deep = Light.AMBER, Light.RIM
					local br, bg, bb = min(1, gold.R * v + 0.08), gold.G * v, gold.B * v
					local under = max(0, y / r0) * (1 - nz) * 0.5
					br, bg, bb = br + (1 - br) * under, bg + (0.86 - bg) * under, bb + (0.4 - bb) * under
					local gloss = clamp((r0 * 0.3 - sqrt((x + r0 * 0.34) ^ 2 + (y + r0 * 0.4) ^ 2)) * k * 0.7)
					br, bg, bb = br + (1 - br) * gloss, bg + (1 - bg) * gloss, bb + (0.94 - bb) * gloss
					local rim = clamp((0.9 - (r0 - d)) * k + 0.5) * 0.7
					br, bg, bb =
						br + (deep.R * 0.6 - br) * rim,
						bg + (deep.G * 0.5 - bg) * rim,
						bb + (deep.B - bb) * rim
					local all = cover + a * (1 - cover)
					r, g, b =
						(br * cover + r * a * (1 - cover)) / all,
						(bg * cover + g * a * (1 - cover)) / all,
						(bb * cover + b * a * (1 - cover)) / all
					a = all
				end
			end
			if a > 0.003 then
				local at = (row * side + column) * 4
				writeu8(pixels, at, floor(clamp(r) * 255 + 0.5))
				writeu8(pixels, at + 1, floor(clamp(g) * 255 + 0.5))
				writeu8(pixels, at + 2, floor(clamp(b) * 255 + 0.5))
				writeu8(pixels, at + 3, floor(clamp(a) * 255 + 0.5))
			end
		end
	end
	return pixels, side, side
end

--[[
	Light without a thing. "halo": a glow, and around it stitches that point outward, as a child sews a sun.
	"finger": the tip of a finger, its light thinning out downward. size = across the glow; for the finger from its tip down.
	Both have an ink line, so that they also show before a white sky.
]]
function Painter.light(size: number, look: any, density: number): (buffer, number, number)
	local k, air = density, 10
	local finger = look.kind == "finger"
	local wide = if finger then size * 0.44 else size
	local width, height = math.ceil((wide + air * 2) * k), math.ceil((size + air * 2) * k)
	local pixels = buffer.create(width * height * 4)
	local r0 = size / 2
	local fat = wide / 2
	for row = 0, height - 1 do
		for column = 0, width - 1 do
			local x, y = (column + 0.5) / k - air, (row + 0.5) / k - air
			local r, g, b, a = 1, 0.8, 0.3, 0
			local function lay(cr: number, cg: number, cb: number, c: number)
				local all = c + a * (1 - c)
				if all > 0 then
					r = (cr * c + r * a * (1 - c)) / all
					g = (cg * c + g * a * (1 - c)) / all
					b = (cb * c + b * a * (1 - c)) / all
					a = all
				end
			end
			if finger then
				local along = clamp(y / size)
				local thin = 1 - smooth(0.42, 1, along)
				local px, py = x - wide / 2, y - max(fat, y)
				local half = fat * (0.9 + 0.1 * smooth(0.1, 0.5, along))
				local d = half - sqrt(px * px + py * py)
				lay(1, 0.76, 0.24, 0.75 * clamp(1 + d / 9) ^ 2 * thin)
				lay(0.23, 0.1, 0.16, clamp((d + 1.6) * k + 0.5) * thin)
				local cover = clamp(d * k + 0.5)
				if cover > 0 then
					local core = clamp(d / fat)
					lay(1, 0.72 + 0.24 * core, 0.24 + 0.52 * core, cover * thin)
					-- the nail
					local nx, ny = px / (fat * 0.56), (y - fat * 0.92) / (fat * 0.68)
					local nail = 1 - sqrt(nx * nx + ny * ny)
					lay(1, 0.99, 0.9, clamp(nail * fat * 0.6 * k + 0.5) * 0.9 * thin)
					lay(0.8, 0.42, 0.1, clamp((0.7 - abs(nail) * fat * 0.6) * k + 0.4) * 0.75 * thin)
					-- the bend of the joint
					local bend = abs(y - size * 0.5 - px * px * 0.02) - 0.6
					lay(
						0.8,
						0.42,
						0.1,
						clamp(0.5 - bend * k) * 0.6 * thin * clamp((fat * 0.55 - abs(px)) * k)
					)
				end
			else
				local dx, dy = x - r0, y - r0
				local d = sqrt(dx * dx + dy * dy)
				lay(Light.HALO.R, Light.HALO.G, Light.HALO.B, 0.95 * clamp(1.35 * (1 - d / (r0 * 0.9))))
				local n = 14
				local turn = math.atan2(dy, dx) / (2 * math.pi) * n
				local which = floor(turn + 0.5)
				local ray = which / n * 2 * math.pi
				local cx, cy = math.cos(ray), sin(ray)
				local along, across = dx * cx + dy * cy, abs(dy * cx - dx * cy)
				local from = r0 * (if which % 2 == 0 then 0.74 else 0.8)
				local to = r0 * (if which % 2 == 0 then 1 else 0.93)
				local past = max(0, from + 1.7 - along, along - to + 1.7)
				local dist = 1.7 - sqrt(across * across + past * past)
				lay(0.23, 0.1, 0.16, clamp((dist + 1.2) * k + 0.5))
				lay(1, 0.84, 0.34, clamp(dist * k + 0.5))
			end
			if a > 0.003 then
				local at = (row * width + column) * 4
				writeu8(pixels, at, floor(clamp(r) * 255 + 0.5))
				writeu8(pixels, at + 1, floor(clamp(g) * 255 + 0.5))
				writeu8(pixels, at + 2, floor(clamp(b) * 255 + 0.5))
				writeu8(pixels, at + 3, floor(clamp(a) * 255 + 0.5))
			end
		end
	end
	return pixels, width, height
end

--[[
	Things of steel, in the needle's own direction. head = nil: a sewing needle, lying, its eye on the left.
	head = Color3: a dressmaker's pin, standing, its point below in the middle and a glass head on top.
]]
function Painter.steel(size: number, look: any, density: number): (buffer, number, number)
	local k, air = density, 3
	local head: Color3? = look.head
	local wide = if head then size * 0.5 else size
	local high = if head then size else 6
	local width, height = math.ceil((wide + air * 2) * k), math.ceil((high + air * 2) * k)
	local pixels = buffer.create(width * height * 4)
	local ball = if head then wide * 0.44 else 0
	for row = 0, height - 1 do
		for column = 0, width - 1 do
			local x, y = (column + 0.5) / k - air, (row + 0.5) / k - air
			local function metal(px: number, py: number): (number, number, number)
				local along, across
				if head then
					along, across = clamp((py - ball) / (high - ball)), px - wide / 2
				else
					along, across = clamp(px / wide), py - high / 2
				end
				local half = if head
					then 1.15 * (1 - smooth(0.6, 1, along) * 0.85)
					else 1.5 * (1 - smooth(0.35, 1, along) * 0.9)
				local past = if head
					then max(0, py - high) + max(0, ball - py)
					else max(0, -px) + max(0, px - wide)
				return half - sqrt(across * across + past * past), across / max(half, 0.1), along
			end
			local r, g, b, a = 0.12, 0.08, 0.18, 0
			local under = metal(x - 0.8, y - 1.4)
			a = 0.38 * clamp(under * 0.9 + 0.7)
			local d, v, along = metal(x, y)
			local cover = clamp(d * k + 0.5)
			if not head and along > 0.05 and along < 0.17 and abs(y - high / 2) < 0.55 then
				cover *= 0.25 -- the eye
			end
			local function lay(cr: number, cg: number, cb: number, c: number)
				local all = c + a * (1 - c)
				if all > 0 then
					r, g, b =
						(cr * c + r * a * (1 - c)) / all,
						(cg * c + g * a * (1 - c)) / all,
						(cb * c + b * a * (1 - c)) / all
					a = all
				end
			end
			if cover > 0 then
				local lit = 0.78 - v * 0.26 + 0.35 * clamp(1 - abs(v + 0.35) * 3)
				lay(min(1, lit * 0.96), min(1, lit * 0.98), min(1, lit * 1.06), cover)
			end
			if head then
				local bx, by = x - wide / 2, y - ball
				local far = sqrt(bx * bx + by * by)
				lay(0.12, 0.08, 0.18, 0.3 * clamp(1 - (sqrt((bx - 0.6) ^ 2 + (by - 1.4) ^ 2) - ball) / 1.6))
				local c = clamp((ball - far) * k + 0.5)
				if c > 0 then
					local u = far / ball
					local lit = 0.62 + 0.42 * (bx / ball * LX + by / ball * LY + sqrt(max(0, 1 - u * u)) * LZ)
					local glow = max(0, by / ball) * u * 0.35
					local gloss = clamp(
						(ball * 0.27 - sqrt((bx + ball * 0.36) ^ 2 + (by + ball * 0.42) ^ 2)) * k * 0.7
					) * 0.9
					local more = glow + gloss - glow * gloss
					local cr, cg, cb = head.R * lit, head.G * lit, head.B * lit
					lay(cr + (1 - cr) * more, cg + (1 - cg) * more, cb + (1 - cb) * more, c)
				end
			end
			if a > 0.003 then
				local at = (row * width + column) * 4
				writeu8(pixels, at, floor(clamp(r) * 255 + 0.5))
				writeu8(pixels, at + 1, floor(clamp(g) * 255 + 0.5))
				writeu8(pixels, at + 2, floor(clamp(b) * 255 + 0.5))
				writeu8(pixels, at + 3, floor(clamp(a) * 255 + 0.5))
			end
		end
	end
	return pixels, width, height
end

--[[
	An embroidery hoop: two rings of bent wood with the cloth of this land held between them, and its brass screw on top.
	The picture has Painter.AIR points around it.
]]
function Painter.hoop(size: number, look: any, density: number, pause: (() -> ())?): (buffer, number, number)
	local stuff = look.stuff
	local k, r0, ring = density, size / 2, max(4, size * 0.075)
	local side = math.ceil((size + AIR * 2) * k)
	local pixels = buffer.create(side * side * 4)
	local weave = Weave.get(stuff.weave)
	local cloth, shade = (look.tone and stuff[look.tone] or stuff.soft).base, stuff.shade
	local ink = stuff.edge == "ink"
	local wood = { { 0.93, 0.7, 0.42 }, { 0.8, 0.53, 0.28 } }
	for row = 0, side - 1 do
		for column = 0, side - 1 do
			local x, y = (column + 0.5) / k - AIR - r0, (row + 0.5) / k - AIR - r0
			local d = sqrt(x * x + y * y)
			local r, g, b, a = shade.R, shade.G, shade.B, 0
			local function lay(cr: number, cg: number, cb: number, c: number)
				if c <= 0 then
					return
				end
				local all = c + a * (1 - c)
				r, g, b =
					(cr * c + r * a * (1 - c)) / all,
					(cg * c + g * a * (1 - c)) / all,
					(cb * c + b * a * (1 - c)) / all
				a = all
			end
			-- shadow on the world
			if ink then
				a = 0.9 * clamp((r0 - sqrt((x - 2.4) ^ 2 + (y - 3) ^ 2)) * k + 0.5)
			else
				a = 0.42 * (1 - smooth(-1, 2, sqrt((x - 0.6) ^ 2 + (y - 2.4) ^ 2) - r0))
				a = 1 - (1 - a) * (1 - 0.3 * (1 - smooth(-3, 7, sqrt((x - 1.2) ^ 2 + (y - 4.4) ^ 2) - r0)))
			end
			-- the cloth, drawn tight
			if d < r0 then
				local grain = readi8(weave, floor((y + 90) * 2) % SIDE * SIDE + floor((x + 90) * 2) % SIDE)
					/ 127
					* stuff.grain
					* 0.7
				local far = d / (r0 - ring)
				local light = grain
					+ 0.1 * (1 - far)
					- 0.34 * smooth(0.8, 1.02, far) * (if y < 0 then 1 else 0.5)
				local cr, cg, cb = cloth.R, cloth.G, cloth.B
				if light > 0 then
					cr, cg, cb = cr + (1 - cr) * light, cg + (1 - cg) * light, cb + (1 - cb) * light
				else
					cr, cg, cb =
						cr + (shade.R - cr) * -light,
						cg + (shade.G - cg) * -light,
						cb + (shade.B - cb) * -light
				end
				lay(cr, cg, cb, 1)
			end
			-- two rings, one in the other
			local turn = math.atan2(y, x)
			for which = 2, 1, -1 do
				local half = ring * 0.27
				local middle = r0 - half - (if which == 1 then 0 else half * 2)
				local off = d - middle
				local cover = clamp((half - abs(off)) * k + 0.5)
				if cover > 0 then
					local own = wood[which]
					local grain = sin(turn * 46 + sin(turn * 9) * 3 + off * 2.4) * 0.035
						+ sin(turn * 131 + off * 5) * 0.025
					local lit = 0.92 + grain + (off / half) * (x / d * LX + y / d * LY) * 0.3
					local gloss = clamp(
						1 - abs(off / half * (if x * LX + y * LY > 0 then 1 else -1) - 0.35) * 3
					) * 0.24 * clamp(abs(x * LX + y * LY) / r0 * 1.6)
					if ink then
						lit, gloss = 1, 0
					end
					local cr, cg, cb = own[1] * lit, own[2] * lit, own[3] * lit
					cr, cg, cb = cr + (1 - cr) * gloss, cg + (1 - cg) * gloss, cb + (1 - cb) * gloss
					local rim = clamp((0.9 - (half - abs(off))) * k + 0.5) * (if ink then 1 else 0.38)
					cr, cg, cb =
						cr + (shade.R - cr) * rim, cg + (shade.G - cg) * rim, cb + (shade.B - cb) * rim
					lay(cr, cg, cb, cover)
				end
			end
			-- the screw
			local px, py = abs(x), y + r0 + 1.4
			local screw = max(px - ring * 0.95, abs(py) - ring * 0.42)
			local cover = clamp((0.8 - screw) * k + 0.5)
			if cover > 0 then
				local lit = 0.95
					- py / ring * 0.5
					+ (if floor(x * 1.4) % 2 == 0 and px > ring * 0.4 then 0.1 else 0)
				local rim = clamp((0.2 + screw) * k + 0.5) * 0.5
				lay(
					min(1, 0.98 * lit) * (1 - rim) + shade.R * rim,
					0.76 * lit * (1 - rim) + shade.G * rim,
					0.3 * lit * (1 - rim) + shade.B * rim,
					cover
				)
			end
			if a > 0.003 then
				local at = (row * side + column) * 4
				writeu8(pixels, at, floor(clamp(r) * 255 + 0.5))
				writeu8(pixels, at + 1, floor(clamp(g) * 255 + 0.5))
				writeu8(pixels, at + 2, floor(clamp(b) * 255 + 0.5))
				writeu8(pixels, at + 3, floor(clamp(a) * 255 + 0.5))
			end
		end
		if pause and row % 8 == 7 then
			pause()
		end
	end
	return pixels, side, side
end

return Painter
