--!native
-- Short springy coils: broad bands that come out of the head, roll over and in, and swing; close-cropped below.
local Build = script.Parent.Parent.Parent.Build
local Curl = require(Build.Curl)
local Mane = require(Build.Mane)
local Puff = require(Build.Puff)
local Shell = require(Build.Shell)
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

-- One curl: { turn, height, size, lean?, reach? }: a broad band that comes out of the head, rolls over and in, and swings.
local function spring(hair: any, one: any, i: number)
	local size = one[3]
	Curl.roll(hair, {
		name = "curl",
		turn = one[1],
		height = one[2],
		lift = 0.1,
		r = 0.27 * size,
		long = 1.32,
		wide = (0.16 + 0.03 * math.sin(i * 2.9)) * size,
		thick = 0.42,
		turns = 1.2,
		small = 0.52,
		reach = one[5] or (0.34 + 0.14 * math.sin(i * 1.3)),
		lean = one[4] or 42 * math.sin(i * 2.1),
		drift = 0.16 * math.sin(i * 1.7),
		rings = 14,
		sides = 5,
		bones = 1,
		stiff = 0.5,
		damp = 0.3,
		heavy = 0.2,
		lines = {},
		deep = 0,
		tipMuch = 0.6,
		tipFrom = 0.1,
	})
end

local BACK = {
	-- the crown
	{ 110, 76, 0.95 },
	{ 250, 76, 0.95 },
	{ 88, 52, 1.05 },
	{ 128, 50, 1.05 },
	{ 162, 48, 1.05 },
	{ 198, 48, 1.05 },
	{ 232, 50, 1.05 },
	{ 272, 52, 1.05 },
	-- around
	{ 86, 25, 1 },
	{ 113, 22, 1 },
	{ 146, 18, 1 },
	{ 180, 19, 1 },
	{ 214, 18, 1 },
	{ 247, 22, 1 },
	{ 274, 25, 1 },
	-- the neck
	{ 130, -8, 0.78, 20, 0.12 },
	{ 162, -10, 0.78, -10, 0.12 },
	{ 198, -10, 0.78, 10, 0.12 },
	{ 230, -8, 0.78, -20, 0.12 },
}
local FRONT = {
	{ -64, 36, 0.95, 20, 0.16 },
	{ -44, 36, 1, 14, 0.06 },
	{ -16, 38, 1.06, -10, 0.02 },
	{ 13, 40, 0.98, 12, 0.02 },
	{ 40, 36, 1.04, -14, 0.06 },
	{ 64, 36, 0.95, -20, 0.16 },
	{ -30, 72, 0.95 },
	{ 26, 72, 0.95 },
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
		for i, one in BACK do
			spring(hair, one, i)
		end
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
		for i, one in FRONT do
			spring(hair, one, i + 3)
		end
	end,
}
