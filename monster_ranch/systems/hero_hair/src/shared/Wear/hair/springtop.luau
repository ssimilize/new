--!native
-- Short springy coils: broad bands that come out of the head, roll over and in, and swing; close-cropped below.
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Curl = require(Build.Curl)
local Mane = require(Build.Mane)
local Puff = require(Build.Puff)
local Shell = require(Build.Shell)
local Small = require(Build.Small)
local Tone = require(Build.Tone)

local OWN = 0xA83238 -- the hair it was drawn in

local LINE = Shell.line({
	{ 0, 0.52 },
	{ 34, 0.48 },
	{ 50, 0.32 },
	{ 60, 0.06 },
	{ 68, -0.28 },
	{ 75, -0.26 },
	{ 84, -0.06 },
	{ 97, -0.08 },
	{ 112, -0.34 },
	{ 130, -0.62 },
	{ 180, -0.72 },
})

local function start(w: any, hair: any): any
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, w.colours.hair, 0x30060E, 0.7),
		dusk = 0x4A0C18,
		much = 0.5,
		lines = 0,
	})
end

-- One curl: a broad band that comes out of the head and rolls over and in. Every other one swings by itself, the rest wobbles
-- with the whole head of hair.
local function spring(hair: any, whole: any, i: number, turn: number, height: number, size: number)
	Curl.roll(hair, {
		name = "curl",
		turn = turn + 5 * math.sin(i * 2.7),
		height = height + 4 * math.sin(i * 1.9),
		lift = 0.09,
		r = 0.2 * size,
		long = 1.3,
		wide = (0.15 + 0.025 * math.sin(i * 2.9)) * size,
		thick = 0.44,
		turns = 1.25,
		small = 0.52,
		reach = 0.2 + 0.1 * math.sin(i * 1.3),
		lean = 40 * math.sin(i * 2.1),
		drift = 0.14 * math.sin(i * 1.7),
		rings = 10,
		sides = 4,
		bones = if i % 2 == 0 then 1 else 0,
		whole = whole,
		stiff = 0.46,
		damp = 0.26,
		heavy = 0.22,
		lines = {},
		deep = 0,
		tipMuch = 0.6,
		tipFrom = 0.1,
	})
end

-- Rows around the head: { height, from, to, how many, size }.
local function rows(w: any, hair: any, list: any, first: number)
	local _, whole = Act.heap(w, { quick = 11, much = 1.1 })
	local i = first
	if w.far then
		-- From afar a coil is a dot: round ones, or the whole head is confetti.
		local shape, c = w.Shape.new(), w.colours
		for _, one in list do
			for n = 0, one[4] - 1 do
				local turn = one[2] + (one[3] - one[2]) * (n + 0.5) / one[4] + 5 * math.sin(i * 2.7)
				local foot = w.Hair.at(turn, one[1] + 4 * math.sin(i * 1.9), 0.09)
				local out = (foot - w.M.head).Unit
				local tone = w.Colour.mix(c.hair, c.tip, 0.25 + 0.25 * math.sin(i * 2.1))
				shape:Add(
					Small.bead(w, (0.33 + 0.04 * math.sin(i * 2.9)) * one[5], tone),
					CFrame.new(foot + out * (0.14 + 0.06 * math.sin(i * 1.3)))
				)
				i += 1
			end
		end
		w:Put(shape, {
			name = "curl",
			finish = hair.finish,
			bind = "neck",
			home = "neck",
			tones = false,
			line = 0.03,
			thin = false,
			far = true,
		})
		return
	end
	for _, one in list do
		local many = one[4]
		for n = 0, many - 1 do
			spring(hair, whole, i, one[2] + (one[3] - one[2]) * (n + 0.5) / many, one[1], one[5])
			i += 1
		end
	end
end

local BACK = {
	{ 78, 90, 270, 3, 1 },
	{ 57, 78, 282, 7, 1.08 },
	{ 33, 76, 284, 9, 1.06 },
	{ 10, 88, 272, 9, 1 },
	{ -14, 118, 242, 6, 0.82 },
}
local FRONT = {
	{ 74, -80, 80, 3, 1 },
	{ 53, -76, 76, 5, 1.06 },
	{ 31, -76, 76, 7, 1 },
}

return {
	id = "springtop",
	slot = "hair",
	name = "Springy Coils",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.62, side = 0.2, shade = 0.1 },
	cap = { back = -0.5, lift = 0.06, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local c = w.colours
		-- Close to the head: small curls that are only drawn.
		local balls = Puff.around(90, {
			r = 1.08,
			size = 0.24,
			flat = { 1, 1.06, 1 },
			middle = Vector3.new(0, 0.08, 0.02),
			vary = 0.12,
			keep = function(way)
				return way.Z > -0.55 or way.Y > 0.35
			end,
		})
		table.insert(balls, { 0, 0.1, 0.02, 1.16 })
		Puff.head(w, hair, {
			name = "short",
			balls = balls,
			line = LINE,
			colour = Tone.mix(w, OWN, c.hair, 0x30060E, 0.5),
			lit = Tone.mix(w, OWN, c.hair, 0x30060E, 0.32),
			deep = Tone.mix(w, OWN, c.hair, 0x24040A, 0.68),
			middle = Vector3.zero,
			ink = 0.018,
			step = 11,
			back = 15,
			rows = 6,
			thin = 0.3,
			soft = 0.5,
		})
		rows(w, hair, BACK, 1)
	end,
	front = function(w, hair)
		start(w, hair)
		-- Down to the ears with a clean edge, for the backs of others.
		local function near(a: number, b: number, z: number): number
			return w.Head.near(a, b, z) - 0.12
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
				from = -100,
				to = 100,
				top = 66,
			}),
			{
				name = "temple",
				form = near,
				colour = Tone.mix(w, OWN, w.colours.hair, 0x30060E, 0.5),
				tones = false,
				ink = false,
				finish = hair.finish,
			}
		)
		rows(w, hair, FRONT, 4)
	end,
}
