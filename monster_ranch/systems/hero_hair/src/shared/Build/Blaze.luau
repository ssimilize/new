--!native
--[[
	Blaze: hair that burns: tongues that start at the hair line, lie on the head and leave it upwards in an S with a hooked
	end. Three flat colours with ragged borders run along each: the core, the body, the end.

		local lick = Blaze.begin(w, hair, { root, body, tip = 0x.., line = 0x, first = 0.3, second = 0.68 (where they change), teeth = 0.1 })
		lick({ from = { turn, height }, to = Vector3 (where it begins to curl, from the middle of the head), curl = Vector3 (from
		       there to its end), size = 0.8, along = 0.42 (where on its way it lies on the head), name, bones = 1, first, second })
		Blaze.scalp(w, hair, { line, colour, lift })      what is seen between them
		Blaze.flame(w, { at = Vector3, out = Vector3, size = 1, turn = 1 | -1, root, body, tip })      a little flame that hangs
		Blaze.sparks(w, { { Vector3, size, lean } ... }, colour, core)      small flames that float
]]

local Shell = require(script.Parent.Shell)
local Small = require(script.Parent.Small)

local Blaze = {}

function Blaze.begin(w: any, hair: any, o: any): (any) -> any
	hair.ring = false
	hair.line = o.line
	hair.shadeOf = o.shade or w.Colour.mix(o.body, o.line, 0.3)
	local first, second, teeth = o.first or 0.3, o.second or 0.68, o.teeth or 0.1
	hair._strands = function(self, shape, _, options, _, _)
		local seed, long = self.count, shape.long
		self.count += 1
		local wide = options.wide
		local a, b = options.first or first, options.second or second
		local function half(p: number): number
			return w.Lock.pick(wide, math.clamp(p, 0, 1)) / 2
		end
		local function border(at: number, turn: number): any
			return function(_, _, _, _, _, _, p, q)
				local saw = math.abs(((q + 1) * 1.3 + turn) % 1 * 2 - 1)
				return (p - at - teeth * (saw * 2 - 1) * (0.6 + 0.4 * math.abs(q))) * long * 0.7
			end
		end
		shape.rules = {
			{ field = border(a, seed * 0.37), inside = o.body },
			{
				-- The core licks up into the body.
				field = function(_, _, _, _, _, _, p, q)
					local t = (p - a + 0.1) / (b - a)
					if t <= 0 or t >= 1 then
						return -0.05
					end
					return (
						0.3 * math.sin(math.pi * t ^ 0.6) * (1 - 0.5 * t)
						- math.abs(q - 0.24 * math.sin(seed * 2.1 + t * 3))
					) * half(p)
				end,
				inside = o.root,
			},
			{ field = border(b, seed * 0.61 + 0.3), inside = o.tip },
			{
				field = function(_, _, _, _, _, _, p, q)
					local t = (p - b + 0.12) / (0.96 - b)
					if t <= 0 or t >= 1 then
						return -0.05
					end
					return (
						0.34 * math.sin(math.pi * t ^ 0.6) * (1 - 0.6 * t)
						- math.abs(q + 0.2 * math.sin(seed * 1.3 + t * 3))
					) * half(p)
				end,
				inside = o.body,
			},
		}

		-- What one sees of it from behind.
		local h, f, c, pp = shape.h, shape.f, shape.c, shape.p
		for i = 1, #f, 3 do
			if h[f[i]] + h[f[i + 1]] + h[f[i + 2]] < -0.2 then
				for k = 0, 2 do
					local t = math.clamp((pp[f[i + k]] - a) / (b - a), 0, 1)
					c[i + k] = w.Colour.mix(w.Colour.mix(o.body, o.tip, 0.2 + 0.8 * t), o.line, 0.14)
				end
			end
		end
	end
	return function(one: any): any
		local head = w.M.head
		local root = w.Hair.at(one.from[1], one.from[2], -0.12) - head
		local to: Vector3 = one.to
		local on = root.Unit:Lerp(to.Unit, one.along or 0.42).Unit
		local lift = w.Hair.at(math.deg(math.atan2(on.X, -on.Z)), math.deg(math.asin(on.Y)), one.lift or 0.16)
			- head
		local way = to - lift
		local out = one.out or (root.Unit + to.Unit * 0.6).Unit
		local size = one.size or 0.8
		-- The end curls: the body leans the other way before it does.
		local curl: Vector3 = one.curl or Vector3.new(0, 0.2, 0)
		local bend = curl - way.Unit * curl:Dot(way.Unit)
		local much = curl.Magnitude
		bend = if bend.Magnitude < 0.02 then Vector3.xAxis * much else bend.Unit * much
		local chain = hair:Lock({
			name = one.name or "lick",
			path = {
				head + root,
				head + lift,
				head + lift + way * 0.4 + out * 0.1 - bend * 0.1,
				head + lift + way * 0.76 + out * 0.04 - bend * 0.2,
				head + to - bend * 0.06,
				head + to + bend * (one.hook or 0.5) + way.Unit * much * 0.95,
			},
			wide = { size * 0.3, size * 0.95, size, size * 0.8, size * 0.46, 0 },
			thick = one.thick or 0.5,
			out = out,
			flat = true,
			rings = one.rings or 9,
			bones = one.bones or 1,
			stiff = one.stiff or 0.55,
			damp = 0.32,
			heavy = 0.1,
			wind = 1.2,
			dance = o.dance,
			base = o.root,
			tip = o.root,
			first = one.first,
			second = one.second,
			across = one.across,
		})
		-- What burns or crackles there (Live) holds on to it.
		if type(chain) == "table" and chain.bones and #chain.bones > 0 then
			w:Spot("tip", chain, head + to + bend * 0.3)
		end
		return chain
	end
end

-- The scalp of a back: in front it stays behind the hairline of any front, whose own root colour shows there.
Blaze.BEHIND = Shell.line({
	{ 0, 0.86 },
	{ 60, 0.84 },
	{ 76, 0.6 },
	{ 86, 0.0 },
	{ 94, -0.6 },
	{ 108, -0.72 },
	{ 180, -0.78 },
})

function Blaze.scalp(w: any, hair: any, o: any)
	-- In front it has to cover the cap of any back.
	local near, lift = w.Head.near, o.lift or (if o.from then 0.15 else 0.07)
	local function form(a: number, b: number, z: number): number
		return near(a, b, z) - lift
	end
	Shell.put(
		w,
		Shell.make(w, {
			form = form,
			line = o.line,
			edge = 0.05,
			thin = 0.3,
			soft = 0.4,
			step = o.step or 8,
			back = 12,
			rows = o.rows or 7,
			from = o.from,
			to = o.to,
		}),
		{ name = "scalp", form = form, colour = o.colour, tones = false, ink = o.ink, finish = hair.finish }
	)
end

function Blaze.flame(w: any, o: any)
	local s, turn = o.size or 1, o.turn or 1
	local outline = {}
	for i, p in
		Small.smooth({
			{ 0.02, -0.46 },
			{ 0.32, -0.28 },
			{ 0.34, 0.06 },
			{ 0.16, 0.34 },
			{ 0.26, 0.74, true },
			{ -0.06, 0.52 },
			{ -0.14, 0.24 },
			{ -0.32, 0.12 },
			{ -0.31, -0.24 },
		}, if w.far then 1 else 3)
	do
		outline[i] = { p[1] * s * turn, p[2] * s }
	end
	local shape = Small.plate(w, outline, { rings = 3, thick = 0.34 * s, colour = o.tip })
	local function drop(high: number, r: number, lean: number): any
		return function(x, y)
			local b = y / s - high
			local a = x / s * turn - lean * math.max(b, 0)
			return (r - math.sqrt(a * a + (if b > 0 then b * 0.52 else b) ^ 2)) * s
		end
	end
	shape.rules = {
		{ field = drop(-0.12, 0.24, 0.22), inside = o.body },
		{ field = drop(-0.18, 0.13, 0.2), inside = o.root },
	}
	local at = w.M.head + o.at
	local put = Small.on(w, CFrame.lookAt(at, at + o.out), "neck")
	put.name, put.finish, put.tones = "flame", "matt", false
	w:Put(shape, put)
end

function Blaze.sparks(w: any, list: any, colour: any, core: any)
	local drop = Small.smooth(
		{ { 0, 0.5, true }, { 0.2, 0.12 }, { 0.2, -0.22 }, { 0, -0.4 }, { -0.2, -0.2 }, { -0.13, 0.12 } },
		2
	)
	for i, one in list do
		if w.far and i > 1 then
			break
		end
		local shape = Small.plate(w, drop, { rings = 2, thick = 0.16, colour = colour })
		shape.rules = {
			{
				field = function(x, y)
					return 0.1 - math.sqrt(x * x + ((y + 0.12) * 0.7) ^ 2)
				end,
				inside = core,
			},
		}
		local size = one[2]
		local whole = w.Shape.new()
		whole:Place(shape, size, w.Shape.components(CFrame.identity))
		whole.rules = {
			{
				field = function(x, y)
					return (0.11 - math.sqrt((x / size) ^ 2 + ((y / size + 0.12) * 0.7) ^ 2)) * size
				end,
				inside = core,
			},
		}
		local at = w.M.head + one[1]
		local look = CFrame.lookAt(at, at + one[1] * Vector3.new(1, 0, 1) + Vector3.new(0, 0, -0.01))
		local put = Small.on(w, look * CFrame.Angles(0, 0, math.rad(one[3] or 0)), "neck")
		put.name, put.finish, put.line, put.tones = "spark", "matt", 0.02, false
		w:Put(whole, put)
	end
end

return Blaze
