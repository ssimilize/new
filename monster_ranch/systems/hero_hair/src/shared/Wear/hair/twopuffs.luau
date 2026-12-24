--!native
-- Two big round puffs high on both sides in golden bands, the hair drawn smooth to them from a zigzag parting, small soft
-- curls along the hair line.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Mane = require(Build.Mane)
local Puff = require(Build.Puff)
local Shell = require(Build.Shell)
local Small = require(Build.Small)
local Tube = require(Build.Tube)
local Tone = require(Build.Tone)

local OWN = 0x2A2432 -- the hair it was drawn in

local LINE = Shell.line({
	{ 0, 0.5 },
	{ 26, 0.5 },
	{ 46, 0.36 },
	{ 58, 0.12 },
	{ 67, -0.26 },
	{ 74, -0.24 },
	{ 84, -0.06 },
	{ 97, -0.08 },
	{ 112, -0.36 },
	{ 135, -0.66 },
	{ 180, -0.74 },
})
local KNOT = { 104, 44 }

return {
	id = "twopuffs",
	slot = "hair",
	name = "Two Puffs",
	tier = 2,
	channels = { "hair", "tip", "metal" },
	line = { front = 0.6, side = 0.2, shade = 0.08 },
	cap = { back = -0.5, lift = 0.04, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		hair.ring = false
		local c, near = w.colours, w.Head.near
		local line = Tone.line(w, OWN, c.hair, 0x08060E, 0.6)
		local function form(a: number, b: number, z: number): number
			return near(a, b, z) - 0.1
		end
		local shell = Shell.make(
			w,
			{ form = form, line = LINE, edge = 0.05, thin = 0.3, soft = 0.5, step = 7, back = 10, rows = 9 }
		)
		-- Combed: fine lines and strokes of light that run from the hair line and the parting to the knots.
		local strands = {}
		for s = -1, 1, 2 do
			for i, from in
				{ { 30, 40 }, { 52, 22 }, { 100, 8 }, { 124, -20 }, { 150, -30 }, { 168, 6 }, { 170, 40 } }
			do
				table.insert(strands, {
					path = {
						{ from[1] * s, from[2], 0.1 },
						{ (from[1] * 0.5 + KNOT[1] * 0.5) * s, (from[2] + KNOT[2]) * 0.5 + 6, 0.1 },
						{ KNOT[1] * s, KNOT[2], 0.1 },
					},
					wide = if i % 3 == 0 then { 0, 0.04, 0.03, 0 } else { 0, 0.014, 0.012, 0.004 },
					colour = if i % 3 == 0 then Tone.glint(w, OWN) else line,
				})
			end
		end
		Shell.put(w, shell, {
			name = "smooth",
			colour = c.hair,
			strands = strands,
			form = form,
			shade = function(a, b, z, nx, ny, _)
				return (-0.3 * nx - 0.6 * ny - 0.42) * 0.5 + 0 * (a + b + z)
			end,
			shapes = {
				-- The parting: a zigzag from the forehead over the crown to the neck.
				{
					colour = w.Cut.skin(c.skin),
					field = function(a, b, z)
						local t = math.deg(math.atan2(b, -z)) / 17
						local saw = math.abs((t % 1) * 2 - 1) - 0.5
						return if b < 0.1 and z > 0
							then -0.1 - 0.2 * (0.1 - b)
							else (0.032 - math.abs(a - saw * 0.2)) * 0.6
					end,
				},
			},
		})
		for s = -1, 1, 2 do
			local place = Mane.on(w, KNOT[1] * s, KNOT[2], 0.12) - w.M.head
			local at = V(1.36 * s, 1.04, 0.74)
			local out = (at - place).Unit
			-- The hair that runs through the band.
			local root = w.M.head + place
			local stem = Tube.make(w, {
				path = { root - out * 0.2, root + out * 0.1, root + out * 0.5 },
				wide = { 0.46, 0.27, 0.42 },
				sides = 9,
				rings = 4,
				colour = c.hair,
			})
			w:Put(stem, {
				name = "stem",
				bind = "neck",
				home = "neck",
				finish = hair.finish,
				line = 0.02,
				far = false,
			})
			-- The band.
			local frame = CFrame.fromMatrix(place + out * 0.17, out:Cross(Vector3.zAxis).Unit, out)
			local band = Small.at(w, frame.Position, frame.Rotation)
			band.name, band.finish, band.line, band.far = "band", "gold", 0.028, true
			w:Put(Small.ring(w, 0.29, 0.085, c.metal, { sides = 18, high = 1.6, around = 6 }), band)
			local chain = hair:Chain({
				name = "puff",
				path = { w.M.head + place, w.M.head + at },
				bones = 2, -- the outer half comes after the inner one
				stiff = 0.62,
				damp = 0.3,
				heavy = 0.2,
				wind = 0.4,
			})
			chain.kind = "tail"
			Puff.free(w, hair, {
				name = "puff",
				at = at,
				balls = Puff.around(17, {
					r = 0.52,
					size = 0.38,
					vary = 0.1,
					seed = 1.3 * s,
					keep = function(way)
						return way:Dot(out) > -0.62 -- there it is held by the band
					end,
				}),
				core = 0.62,
				middle = Vector3.zero,
				chain = chain,
				colour = c.hair,
				lit = Tone.glint(w, OWN),
				deep = Tone.mix(w, OWN, c.hair, 0x08060E, 0.45),
				high = 0.42,
				low = -0.25,
			})
		end
	end,
	front = function(w, hair)
		hair.ring = false
		local c = w.colours
		-- Small wavy strands that fall from the hair line on the forehead and the temples.
		for s = -1, 1, 2 do
			for i, one in
				{ { 15, 37, 14, 0.8 }, { 31, 36, 19, 0.95 }, { 47, 29, 27, 1.05 }, { 60, 11, 36, 1.15 } }
			do
				local places = {}
				local turn, high, long, size = one[1], one[2], one[3], one[4]
				for k = 0, 10 do
					local t = k / 10
					local swing = math.sin(t * 11 + i * 2) * 3.4 * size * math.min(t * 4, 1)
					places[k + 1] = w.Hair.at((turn + 3 * t + swing) * s, high - long * t, 0.05)
				end
				w:Put(
					Tube.make(w, {
						path = places,
						wide = { 0.03 * size, 0.042 * size, 0.04 * size, 0.03 * size, 0.01 },
						sides = 4,
						rings = 13,
						colour = c.hair,
					}),
					{
						name = "strand",
						bind = "neck",
						home = "neck",
						finish = hair.finish,
						line = 0.012,
						tones = false,
					}
				)
			end
		end
	end,
}
