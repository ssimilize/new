--!native
-- A summer cloud that rests on the head, lilac below, with one white roll over the forehead and one at each cheek.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Act = require(Build.Act)
local Mane = require(Build.Mane)
local Puff = require(Build.Puff)
local Shell = require(Build.Shell)
local Snail = require(Build.Snail)
local Tone = require(Build.Tone)

local OWN = 0xFFFBF6 -- the hair it was drawn in

local LINE = Shell.line({
	{ 0, 0.54 },
	{ 28, 0.52 },
	{ 46, 0.38 },
	{ 58, 0.06 },
	{ 66, -0.4 },
	{ 78, -0.7 },
	{ 120, -0.76 },
	{ 180, -0.78 },
})
local MIDDLE = V(0, 0.62, 0.3)

-- What rests on a head is still made of air: it breathes, swells when she falls, and comes to rest late.
local ACTS = {
	{
		"air",
		V(0, 0.5, 0.3),
		function(s, own)
			local x = Act.spring(
				own,
				"x",
				math.clamp(s.jolt.X * 0.05 - s.turn * 0.035 + s.air.X * 0.25, -12, 12),
				6,
				0.2,
				s.dt
			)
			local z =
				Act.spring(own, "z", math.clamp(s.jolt.Z * 0.05 + s.air.Z * 0.36, -8, 14), 6, 0.22, s.dt)
			local y = Act.spring(
				own,
				"y",
				math.clamp(s.air.Y * 0.008 - s.jolt.Y * 0.0008, -0.14, 0.22),
				7,
				0.18,
				s.dt
			)
			y += 0.035 * math.sin(s.time * 1.2) + s.lift * 0.1 * math.sin(s.time * 3.1)
			return CFrame.new(0, y, 0)
				* CFrame.Angles(math.rad(z + 1.2 * math.sin(s.time * 0.8)), 0, math.rad(x))
		end,
	},
}
local function above(_: number, b: number, c: number): number
	return Act.soft((b - 0.5) / 0.95) * (0.55 + 0.45 * Act.soft((c + 0.7) / 1))
end

local function start(w: any, hair: any): any
	local c = w.colours
	local low = Tone.under(w, OWN, c.tip, 0.74)
	Mane.begin(w, hair, {
		own = OWN,
		line = Tone.mix(w, OWN, low, 0x3A2468, 0.62),
		shade = w.Colour.mix(c.hair, low, 0.9),
		deep = Tone.mix(w, OWN, low, 0x7A54B8, 0.3),
	})
	return {
		colour = w.Colour.mix(c.hair, low, 0.3),
		lit = c.hair,
		deep = low,
		cloud = 0.42,
		domes = 15,
		fine = 5,
		middle = MIDDLE,
	}
end

return {
	id = "cloudhair",
	slot = "hair",
	name = "Cumulus",
	tier = 3,
	channels = { "hair", "tip" },
	live = require(Live.Cloud),
	line = { front = 0.64, side = 0.16, shade = 0.12 },
	cap = { back = -0.6, lift = 0.1, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local o = start(w, hair)
		o.name = "cloud"
		o.bind = Act.new(w, ACTS).with("air", above)
		for i = 0, 6 do
			local a = math.rad(66 + i * 38)
			w:Spot(
				"wisp",
				"neck",
				w.M.head + V(math.sin(a) * 1.85, 0.5 + 0.8 * (i % 3) / 2, -math.cos(a) * 1.75 + 0.2)
			)
			w:Spot("under", "neck", w.M.head + V(math.sin(a) * 1.35, -0.62, -math.cos(a) * 1.2 + 0.1))
		end
		-- Few and large, as clouds are: x, y, z, how large.
		o.balls = {
			{ 0.06, 1.36, 0.34, 0.94 },
			{ 0.96, 1.06, 0.2, 0.7 },
			{ -0.92, 1.1, 0.16, 0.7 },
			{ 1.3, 0.34, 0.36, 0.76 },
			{ -1.32, 0.34, 0.32, 0.76 },
			{ 1.12, -0.22, 0.62, 0.58 },
			{ -1.14, -0.22, 0.6, 0.58 },
			{ 1.1, -0.1, 0.06, 0.4 },
			{ -1.1, -0.1, 0.04, 0.4 },
			{ 0.16, 0.86, 1.02, 0.98 },
			{ -0.82, 0.66, 0.98, 0.76 },
			{ 0.92, 0.5, 1.0, 0.72 },
			{ 0.62, -0.06, 1.12, 0.7 },
			{ -0.5, 0.0, 1.22, 0.76 },
			{ -1.0, -0.12, 0.96, 0.58 },
		}
		o.form = Puff.egg(MIDDLE, 1.5, 1.16, 1.34)
		o.line = LINE
		o.step, o.back, o.rows, o.soft = 9, 14, 7, 0.45
		Puff.head(w, hair, o)
	end,
	front = function(w, hair)
		local o = start(w, hair)
		o.name, o.balls, o.form, o.at = "brim", {}, false, Vector3.zero
		o.middle = V(0, 0.3, 0)
		o.domes, o.fine = 13, 4
		o.cloud = 0.3
		for _, one in
			{
				{ 0, 1.06, -0.52, 0.5 },
				{ 0.6, 0.94, -0.54, 0.48 },
				{ -0.6, 0.94, -0.54, 0.48 },
				{ 0.98, 0.48, -0.34, 0.46 },
				{ -0.98, 0.48, -0.34, 0.46 },
				{ 1.1, 0.02, -0.24, 0.36 },
				{ -1.1, 0.02, -0.24, 0.36 },
			}
		do
			table.insert(o.balls, one)
		end
		Puff.free(w, hair, o)
		local c, head = w.colours, w.M.head
		Snail.put(w, hair, {
			name = "roll",
			at = head + V(0.02, 0.76, -0.98),
			out = V(0.05, 0.22, -1),
			r = 0.42,
			long = 1.12,
			flat = 0.8,
			turns = 1.7,
			hand = -1,
			colour = c.hair,
			lit = 0xFFFFFF,
			line = Tone.mix(w, OWN, Tone.under(w, OWN, c.tip, 0.74), 0x7A54B8, 0.4),
			stroke = 0.028,
			sides = 18,
			rows = 8,
			round = 160,
		})
		for s = -1, 1, 2 do
			Snail.put(w, hair, {
				name = "roll",
				at = head + V(0.98 * s, -0.4, -0.52),
				out = V(0.55 * s, 0, -1),
				r = 0.3,
				long = 1.05,
				flat = 0.8,
				turns = 1.6,
				hand = s,
				colour = c.hair,
				lit = 0xFFFFFF,
				line = Tone.mix(w, OWN, Tone.under(w, OWN, c.tip, 0.74), 0x7A54B8, 0.4),
				stroke = 0.026,
				sides = 15,
				rows = 7,
				round = 160,
			})
		end
	end,
}
