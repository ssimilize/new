--!native
-- One side shaved with two lines in it, all the rest thrown over to the other in long bright spikes with dark roots.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Shell = require(Build.Shell)
local Slick = require(Build.Slick)
local Tone = require(Build.Tone)

local OWN = 0x1FC4C4 -- the hair it was drawn in

-- A spike that starts at the ridge over her left temple, lies over the crown and leaves the head on her right side.
-- z: where across the head; leave: degrees from straight up where it lets go; long: so far on; rise: studs it goes up there
local function over(
	w: any,
	lock: any,
	z: number,
	leave: number,
	long: number,
	rise: number,
	size: number,
	lift: number
)
	local head = w.M.head
	local round = math.sqrt(math.max(1 - z * z, 0.05))
	local function at(angle: number, up: number): Vector3
		local a = math.rad(angle)
		local way = V(math.sin(a) * round, math.cos(a) * round, z)
		return Mane.on(w, math.deg(math.atan2(way.X, -way.Z)), math.deg(math.asin(way.Y)), up)
	end
	local a = math.rad(leave)
	local last = at(leave, lift + 0.06)
	local on = V(math.cos(a), -math.sin(a), 0)
	local out = V(math.sin(a), math.cos(a), z * 0.5)
	lock("spike", { size * 0.3, size * 0.8, size, size * 1.08, size * 0.8, 0 }, {
		at(-22, -0.14),
		at(-24 + (leave + 24) * 0.34, lift),
		at(-24 + (leave + 24) * 0.7, lift + 0.04),
		last,
		last + on * long * 0.55 + out * (0.16 + rise * 0.3),
		last + on * long + out * (0.1 + rise) + V(0, 0, z * 0.16),
	}, {
		bones = 1,
		rings = 11,
		hold = 0.62,
		out = V(0.2, 0.8, if z < 0.1 then -0.9 else 0.35 + z * 0.5),
		thick = 0.6,
	})
	return head
end

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x04223A, 0.6),
		shade = Tone.mix(w, OWN, c.hair, 0x064A66, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0x05405A, 0.66),
		light = Tone.glint(w, OWN),
		glint = Tone.glint(w, OWN),
	}, {
		base = Tone.dark(w, OWN, 0x123048, 0.5),
		tip = c.hair,
		tipFrom = 0.06,
		tipMuch = 1.25,
		thick = 0.42,
	})
end

return {
	id = "sideshave",
	slot = "hair",
	name = "Lightning Shave",
	tier = 2,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.18, shade = 0.1 },
	cap = { back = -0.5, lift = 0.0, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		local c, head = w.colours, w.M.head
		local near = w.Head.near
		-- Shaved: a skin of short hair, darker than her skin, and two lines cut into it that rise to the front.
		local stubble = w.Colour.mix(c.skin, Tone.dark(w, OWN, 0x123048), 0.62)
		local function form(a: number, b: number, z: number): number
			return near(a, b, z) - 0.055
		end
		Shell.put(
			w,
			Shell.make(w, {
				form = form,
				line = Slick.LINE,
				edge = 0.02,
				thin = 0.6,
				soft = 0.3,
				step = 9,
				back = 12,
				rows = 8,
			}),
			{
				name = "shaved",
				colour = stubble,
				ink = false,
				form = form,
				tones = false,
				shapes = {
					{
						colour = w.Colour.mix(stubble, Tone.dark(w, OWN, 0x123048), 0.35),
						field = function(_, b, _, _, ny)
							return (-0.95 * ny - 0.42 - math.max(b, 0) * 0.5) * 0.8
						end,
					},
					{
						colour = c.skin,
						field = function(a, b, z)
							if a > 0.1 then
								return -0.2
							end
							local far = 0.0
							for i = 0, 1 do
								local at = 0.34
									+ 0.2 * i
									- 0.14 * math.max(z, -0.2)
									- 0.1 * math.max(z - 0.6, 0)
								far = math.max(far, 0.026 - math.abs(b - at))
							end
							return if far > 0 then math.min(far, z + 0.72) else -0.02
						end,
					},
				},
			}
		)
		-- Four rows, the lowest first; the last ones stand up on the ridge.
		for _, row in
			{
				{
					leave = 112,
					long = 0.62,
					rise = 0.1,
					size = 0.6,
					lift = 0.1,
					at = { 0.86, 0.56, 0.24, -0.08, -0.36 },
				},
				{
					leave = 80,
					long = 0.8,
					rise = 0.16,
					size = 0.62,
					lift = 0.17,
					at = { 0.74, 0.4, 0.06, -0.24 },
				},
				{
					leave = 50,
					long = 0.94,
					rise = 0.24,
					size = 0.62,
					lift = 0.24,
					at = { 0.84, 0.54, 0.2, -0.12 },
				},
				{ leave = 20, long = 0.98, rise = 0.4, size = 0.6, lift = 0.3, at = { 0.62, 0.3, -0.02 } },
			}
		do
			for i, z in row.at do
				over(
					w,
					lock,
					z,
					row.leave - 6 * (i % 2),
					row.long + 0.08 * (i % 2),
					row.rise,
					row.size,
					row.lift
				)
			end
		end
		for _, one in
			{
				{ V(-0.36, 0.98, 0.5), V(0.0, 1.8, 0.86) },
				{ V(-0.36, 1.02, 0.14), V(0.16, 1.98, 0.3) },
				{ V(-0.34, 1.0, -0.2), V(-0.16, 1.7, -0.16) },
			}
		do
			lock("crest", { 0.2, 0.46, 0.5, 0.3, 0 }, {
				head + one[1],
				head + one[1]:Lerp(one[2], 0.4) + V(-0.12, 0.06, 0),
				head + one[1]:Lerp(one[2], 0.75) + V(-0.1, 0.08, 0),
				head + one[2] + V(0.24, 0, 0),
			}, { bones = 1, rings = 9, flat = true, out = V(0, 0.3, -1), thick = 0.4 })
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local c = w.colours
		Fan.put(w, hair, {
			name = "fringe",
			part = { -30, 78 },
			cuts = {
				{ -36, 0.62 },
				{ -20, 0.6 },
				{ -2, 0.56 },
				{ 16, 0.5 },
				{ 36, 0.42 },
				{ 58, 0.24 },
				{ 84, 0.0 },
			},
			tips = {
				{ -30, 0.46, 4, 1 },
				{ -10, 0.24, 8, 1.1 },
				{ 8, 0.2, 8, 1.1 },
				{ 28, 0.1, 8, 1.1 },
				{ 49, -0.16, 8, 1.05 },
				{ 74, -0.6, 6, 1 },
			},
			lift = 0.18,
			puff = 0.09,
			step = 0.04,
			hug = 0.4,
			sweep = 5,
			close = 0.3,
			across = 7,
			rows = 7,
			fade = 5,
			colour = function(_, p)
				return if p > 0.72 then Tone.dark(w, OWN, 0x123048, 0.5) else c.hair
			end,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.4,
			shade = hair.shadeOf,
			dark = 0.26,
		})
		for _, one in
			{
				{ -0.62, 100, 0.72, 0.1, 0.5, 0.2 },
				{ -0.44, 76, 0.8, 0.16, 0.56, 0.24 },
				{ -0.66, 54, 0.74, 0.2, 0.5, 0.26 },
				{ -0.42, 34, 0.9, 0.3, 0.56, 0.3 },
			}
		do
			over(w, lock, one[1], one[2], one[3], one[4], one[5], one[6])
		end
	end,
}
