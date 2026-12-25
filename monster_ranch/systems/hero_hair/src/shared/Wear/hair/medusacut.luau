--!native
--[[
	Jellyfish Cut: a bell of clear jelly around a smooth cap, its hem in scallops; from under it hang thin arms, two frilled ribbons,
	and nothing else. The outline is that of a jellyfish, and so is the way it moves: the bell first, the arms when they feel like it.
	Page: design/hero/lands/jelly.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Curl = require(Build.Curl)
local Tone = require(Build.Tone)
local Jelly = require(Systems.HeroWear.Build.Jelly)
local V = Vector3.new
local rad, sin, cos, abs, min, max, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.min, math.max, math.sqrt

local OWN = 0x58DCD0 -- the hair it was drawn in

-- The arms: { turn, how far down (from the middle of the head), how thick }
local ARMS = {
	{ 74, -1.9, 0.075 },
	{ 112, -2.5, 0.085 },
	{ 158, -2.15, 0.08 },
	{ -166, -2.7, 0.085 },
	{ -116, -2.2, 0.08 },
	{ -76, -1.7, 0.07 },
}
local RIBBONS = { { 136, -2.95, 1 }, { -142, -2.75, -1 } }

local function w01(t: number): number
	t = math.clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- The hem of the cap over the brow: three scallops, the middle one a little to the side.
local function brow(a: number, b: number, c: number): number
	local turn = math.deg(math.atan2(a, -c))
	local t = abs(turn)
	local line = if t < 62 then 0.5 - 0.2 * abs(sin(rad((turn - 8) * 3.1))) ^ 0.75 else 0.32 - (t - 62) * 0.05
	-- (Behind down into the neck: a bare strip of nape looked as if somebody had slipped with the scissors.)
	return max(line, -0.72) - 0.3 * w01((t - 112) / 34) - b
end

local function under(turn: number, y: number, out: number): Vector3
	return V(sin(rad(turn)) * out, y, -cos(rad(turn)) * out + 0.08)
end

return {
	id = "medusacut",
	slot = "hair",
	name = "Jellyfish Cut",
	set = "wobble",
	tier = 4,
	channels = { "hair", "tip", "glow" },
	line = { front = 0.74, side = 0.3, shade = 0.08 },
	cap = { back = -0.8, lift = 0.04, cell = 0.3, ink = false, ring = 200, ears = false },
	back = function(w, hair)
		local c, mix, HEAD, Cut = w.colours, w.Colour.mix, w.M.head, w.Cut
		local far, near = w.far, w.Head.near
		local deep = Tone.mix(w, OWN, c.hair, w.ink, 0.3)
		local bind = Act.heap(w, { quick = 7, much = 1.3 })

		-- ── The cap: solid, close to the head; it is what one sees through the bell ──
		local cap = w.Skin.over(
			function(x: number, y: number, z: number): number
				local a, b, k = x - HEAD.X, y - HEAD.Y, z - HEAD.Z
				return max(near(a, b, k) - 0.085, brow(a, b, k) * 0.7)
			end,
			{
				HEAD.X - 1.15,
				HEAD.Y - 1.12,
				HEAD.Z - 1.15,
				HEAD.X + 1.15,
				HEAD.Y + 1.15,
				HEAD.Z + 1.2,
			},
			if far then 0.27 else 0.17,
			{
				colour = deep,
				rim = 1.3,
				keep = function(x: number, y: number, z: number): boolean
					return near(x - HEAD.X, y - HEAD.Y, z - HEAD.Z) > 0.01
				end,
			}
		)
		if not far then
			-- A ring of light around it, and what the glow of the bell does to its edge.
			Cut.split(cap, function(x, y, z)
				local a, b, k = x - HEAD.X, y - HEAD.Y, z - HEAD.Z
				return 0.055 - abs(-brow(a, b, k) - 0.055)
			end, Tone.mix(w, OWN, c.hair, c.glow, 0.5))
			Cut.split(cap, function(x, y, z)
				local a, b, k = x - HEAD.X, y - HEAD.Y, z - HEAD.Z
				local turn, high = math.deg(math.atan2(a, -k)), math.deg(math.atan2(b, sqrt(a * a + k * k)))
				return (2.6 + 1.2 * sin(rad(turn * 7)) - abs(high - 50)) * 0.017
			end, mix(c.hair, 0xFFFFFF, 0.4))
			-- What one looks for in a jellyfish: four rings around its crown, open towards the middle. They shine through the bell.
			local inside, pale = Tone.mix(w, OWN, c.hair, c.tip, 0.86), mix(c.tip, 0xFFFFFF, 0.55)
			local function rings(grow: number): any
				return function(x: number, y: number, z: number): number
					local way = V(x - HEAD.X, y - HEAD.Y, z - HEAD.Z).Unit
					local best = -0.1
					for turn = 45, 315, 90 do
						local m =
							V(sin(rad(turn)) * cos(rad(46)), sin(rad(46)), -cos(rad(turn)) * cos(rad(46)))
						local d = math.acos(math.clamp(way:Dot(m), -1, 1))
						-- (Open above: the gap looks at the crown.)
						local up = (way - m * way:Dot(m)):Dot((V(0, 1, 0) - m * m.Y).Unit)
						local side = sqrt(max(0, d * d - up * up))
						local gap = if up > 0 then side - 0.075 else 1
						best = max(best, min(0.07 + grow - abs(d - 0.2), gap + grow))
					end
					return best
				end
			end
			Cut.split(cap, rings(0.035), inside)
			Cut.split(cap, rings(0), pale)
		end
		w:Put(cap, { name = "cap", bind = "neck", finish = "satin", tones = false, line = 0.026, far = true })

		-- ── The bell ──
		local bell = Jelly.bell(w, {
			place = CFrame.new(HEAD),
			rows = {
				{ 1.25, 0.05, 0.05, 0.05, 0.06 },
				{ 1.21, 0.62, 0.54, 0.6, 0.06 },
				{ 0.96, 1.12, 0.98, 1.1, 0.07 },
				{ 0.55, 1.36, 1.17, 1.34, 0.09 },
				{ 0.1, 1.46, 1.24, 1.44, 0.1 },
				{ -0.3, 1.4, 1.2, 1.4, 0.1 },
			},
			flutes = { many = 10, deep = 0.13, from = 0.35, turn = 0 },
			-- High over the face: what is clear may not lie before her eyes either.
			lift = function(degrees: number): number
				local t = math.clamp((abs((degrees + 180) % 360 - 180) - 38) / 40, 0, 1)
				local scallop = 0.13 * abs(sin(rad(degrees * 5))) ^ 0.8
				return 0.98 * (1 - t * t * (3 - 2 * t)) - scallop + 0.04
			end,
		})
		local own = { name = "bell", bind = bind, home = "neck", far = true }
		bell:Shell(own, { colour = c.hair, rows = 7, each = 4 })
		own.name = "hem"
		bell:Lip(own, { colour = c.hair, tone = mix(c.tip, 0xFFFFFF, 0.25), r = 0.05, each = 4 })
		own.name = "light"
		bell:Light(own, {
			{ 36, 0.24, 0.5, 0.06, 8 },
			{ 48, 0.57, 0.63, 0.045, 0 },
			{ -40, 0.27, 0.42, 0.034, -6 },
			{ 128, 0.24, 0.55, 0.055, 8 },
			{ 140, 0.62, 0.68, 0.04, 0 },
			{ -140, 0.27, 0.5, 0.045, -8 },
		})
		own.name = "bubble"
		local list = {}
		for i, p in
			{
				{ 0.72, 0.86, -0.42, 0.05 },
				{ 0.95, 0.62, -0.5, 0.034 },
				{ -0.86, 0.72, -0.44, 0.042 },
				{ -1.16, 0.25, -0.1, 0.05 },
				{ 0.5, 0.85, 0.75, 0.05 },
				{ -0.35, 0.55, 1.14, 0.06 },
				{ 0.8, 0.2, 0.95, 0.04 },
			}
		do
			list[i] = { HEAD.X + p[1], HEAD.Y + p[2], HEAD.Z + p[3], p[4] }
		end
		Jelly.bubbles(w, own, list)

		-- ── The arms: a bead at the end of each ──
		local blush = Tone.mix(w, OWN, c.hair, c.tip, 0.9)
		for i, one in ARMS do
			local turn, low, r = one[1], one[2], one[3]
			local path = {}
			for k = 0, 5 do
				local t = k / 5
				local wave = 0.12 * sin(t * 6.5 + i * 1.7) * t
				-- They grow out of the cap, high in the bell, thin as a thread there.
				local root = max(0, 1 - t * 5)
				path[k + 1] = HEAD
					+ under(
						turn + wave * 40,
						-0.1 + 0.42 * root + (low + 0.1) * t,
						1.08 + 0.1 * t + wave * 0.6 - 0.17 * root
					)
			end
			Curl.put(hair, {
				name = "arm",
				path = path,
				wide = { r * 0.3, r * 0.85, r * 0.75, r * 0.62, r * 0.85, r * 1.55, r * 1.3, 0.01 },
				rings = if far then 5 else 12,
				sides = if far then 3 else 5,
				strands = false,
				lines = {},
				base = blush,
				tip = mix(c.glow, 0xFFFFFF, 0.25),
				tipFrom = 0.72,
				deep = 0.05,
				glow = 0xFFFFFF,
				bones = if far then 1 else 3,
				stiff = 0.42,
				damp = 0.3,
				heavy = 0.4,
				wind = 0.6,
				rise = false,
				far = i % 2 == 1,
			})
		end

		-- ── The ribbons: a strip whose both edges are too long for it ──
		for _, one in RIBBONS do
			local turn, low, side = one[1], one[2], one[3]
			local spine = {}
			for k = 0, 6 do
				local t = k / 6
				local root = max(0, 1 - t * 6)
				spine[k + 1] = HEAD
					+ under(
						turn + 9 * side * sin(t * 5),
						-0.05 + 0.36 * root + (low + 0.05) * t,
						1.12 + 0.16 * sin(t * 3.2) - 0.2 * root
					)
			end
			local chain: any = "neck"
			if not far then
				chain = w:Chain({
					name = "ribbon",
					above = "neck",
					points = w.Lock.along(w.Lock.soft(spine, 6), 5),
					stiff = 0.42,
					damp = 0.3,
					heavy = 0.42,
					wind = 0.55,
					kind = "tail",
				})
			end
			local ROWS = if far then 5 else 21
			local curve = w.Lock.along(w.Lock.soft(spine, 8), ROWS + 1)
			local out = V(sin(rad(turn)), 0, -cos(rad(turn)))
			local across = V(0, 1, 0):Cross(out)
			local ACROSS = if far then { -1, 1 } else { -1, -0.45, 0.45, 1 }
			local n = #ACROSS
			local shape = w.Shape.new()
			local owner = shape:Part("box")
			local pale, dark = mix(c.tip, 0xFFFFFF, 0.42), mix(c.tip, w.ink, 0.2)
			-- (Two faces, so that it is seen from both sides; the ink lies between them at the edges.)
			for face = 0, 1 do
				local first = #shape.x
				for i = 0, ROWS do
					local t = i / ROWS
					local wide = 0.23 * (0.12 + 0.88 * sin(min(t * 4, 1.57))) * (1 - max(0, t - 0.8) * 4.2)
					for _, q in ACROSS do
						-- (Slow waves, more than five rows each: quicker ones came out as torn paper.)
						local ruffle = 0.1
							* sin(t * 23.9 + (if q > 0 then 0 else 2.2))
							* q
							* q
							* min(1, t * 5)
						local p = curve[i + 1]
							+ across * (q * wide)
							+ out * (ruffle + (if face == 0 then 0.016 else -0.016))
						shape:Vertex(p.X, p.Y, p.Z)
					end
				end
				for i = 0, ROWS - 1 do
					for k = 1, n - 1 do
						local a = first + i * n + k
						local b, d = a + 1, a + n
						local e = d + 1
						local tone = if far
							then c.tip
							elseif k == 2 then c.tip
							elseif i % 6 < 3 then pale
							else dark
						if face == 1 then
							shape:Quad(a, b, e, d, tone, 0.6, owner)
						else
							shape:Quad(a, d, e, b, tone, 0.6, owner)
						end
					end
				end
			end
			w:Put(shape, {
				name = "ribbon",
				bind = chain,
				home = "neck",
				finish = "satin",
				tones = false,
				line = 0.024,
				thin = false,
				far = true,
			})
		end
	end,
	front = function() end, -- (all of it is one bell)
}
