--!native
-- A big round afro: soft bumps all around, light on the crown, two tiny curls before the ears.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Mane = require(Build.Mane)
local Puff = require(Build.Puff)
local Shell = require(Build.Shell)
local Tube = require(Build.Tube)
local Tone = require(Build.Tone)

local OWN = 0x4E261C -- the hair it was drawn in

-- Clean over the forehead, down before the ears, around the neck.
local LINE = Shell.line({
	{ 0, 0.54 },
	{ 28, 0.52 },
	{ 46, 0.38 },
	{ 58, 0.06 },
	{ 66, -0.4 },
	{ 78, -0.7 },
	{ 120, -0.84 },
	{ 180, -0.86 },
})

local MIDDLE = V(0, 0.52, 0.22)

local function look(w: any): any
	local c = w.colours
	return {
		colour = c.hair,
		lit = Tone.glint(w, OWN),
		deep = Tone.mix(w, OWN, c.hair, 0x140608, 0.42),
		high = 0.52,
		low = -0.32,
		middle = MIDDLE,
	}
end

return {
	id = "cloudcrown",
	slot = "hair",
	name = "Cloud Crown",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.64, side = 0.16, shade = 0.12 },
	cap = { back = -0.6, lift = 0.1, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		hair.ring = false
		local o = look(w)
		o.name, o.bind = "crown", Act.heap(w)
		o.balls = Puff.around(66, {
			r = 1,
			size = 0.47,
			vary = 0.12,
			flat = { 1.5, 1.14, 1.26 },
			middle = MIDDLE,
			-- Nothing before the face.
			keep = function(way)
				return (way.Z > -0.4 or way.Y > 0.4) and (way.Z > 0.1 or way.Y > -0.35)
			end,
		})
		o.form = Puff.egg(MIDDLE, 1.72, 1.36, 1.5)
		o.line = LINE
		o.step, o.back, o.rows, o.soft, o.domes = 9, 14, 7, 0.45, 11
		Puff.head(w, hair, o)
	end,
	front = function(w, hair)
		Mane.begin(w, hair, { own = OWN })
		local o = look(w)
		local head = w.M.head
		-- The row of curls over the forehead: one closed edge that sinks into the crown.
		o.balls = {}
		for i = -4, 4 do
			local p = w.Hair.at(i * 13, 50 - 1.0 * i * i, 0.06 - 0.012 * math.abs(i)) - head
			table.insert(o.balls, { p.X, p.Y, p.Z, 0.29 - 0.025 * math.abs(i) })
		end
		o.name, o.line, o.ticks = "fringe", LINE, false
		o.from, o.to, o.top, o.fade = -60, 60, 70, 24
		o.step, o.rows, o.high = 6, 6, 2
		Puff.head(w, hair, o)
		-- And a row of bumps over it, for the backs of others; under the crown they lie inside.
		local row = look(w)
		row.balls, row.form, row.name = {}, false, "row"
		for i = -3, 3 do
			local p = w.Hair.at(i * 21, 62 - 1.5 * i * i, 0.16) - head
			table.insert(row.balls, { p.X, p.Y, p.Z, 0.34 + 0.02 * math.sin(i * 2) })
		end
		row.bind = Act.heap(w)
		row.at, row.middle, row.high = Vector3.zero, Vector3.new(0, 0.1, 0.3), 0.78
		Puff.free(w, hair, row)
		-- Down to the ears with a clean edge, for the backs of others.
		local function near(a: number, b: number, z: number): number
			return w.Head.near(a, b, z) - 0.13
		end
		Shell.put(
			w,
			Shell.make(w, {
				form = near,
				line = LINE,
				edge = 0.05,
				thin = 0.4,
				soft = 0.3,
				step = 10,
				rows = 4,
				from = -104,
				to = 104,
				top = 66,
			}),
			{
				name = "temple",
				form = near,
				colour = o.deep,
				tones = false,
				ink = false,
				finish = hair.finish,
			}
		)
		for s = -1, 1, 2 do
			-- A tiny open curl on the temple.
			local path = {}
			for i = 0, 9 do
				local a = math.rad(100 - i * 42)
				local r = 0.2 * (1 - i / 13)
				path[i + 1] = { (61 + math.cos(a) * r * 55) * s, -27 + math.sin(a) * r * 55 - i * 0.6, 0.035 }
			end
			local places = {}
			for i, p in path do
				places[i] = w.Hair.at(p[1], p[2], p[3])
			end
			w:Put(
				Tube.make(w, {
					path = places,
					wide = { 0.04, 0.05, 0.045, 0.02 },
					sides = 5,
					rings = 14,
					colour = w.colours.hair,
				}),
				{
					name = "curl",
					bind = "neck",
					home = "neck",
					finish = hair.finish,
					line = 0.012,
					tones = false,
				}
			)
		end
	end,
}
