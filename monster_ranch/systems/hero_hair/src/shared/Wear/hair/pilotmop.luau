--!native
-- Short, orange and ragged, made to stick out under a helmet: points over the forehead, before the ears and in the neck.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xF9731A -- the hair it was drawn in
local wide = Mane.wide

local function start(w: any, hair: any): any
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, w.colours.hair, 0x6A1A10, 0.62),
		dusk = 0xB0300C,
		much = 0.42,
		glint = Tone.glint(w, OWN, w.Colour.mix(w.colours.hair, 0xFFE0A0, 0.4)),
	}, { stiff = 0.8, tipMuch = 0, thick = 0.46 })
end

return {
	id = "pilotmop",
	slot = "hair",
	name = "Helmet Hair",
	set = "cometunit",
	tier = 1,
	channels = { "hair", "tip" },
	line = { front = 0.78, side = 0.16, shade = 0.1 },
	cap = { back = -0.5, lift = 0.12, cell = 0.24, ring = 200 },
	back = function(w, hair)
		local lock = start(w, hair)
		-- Two layers of points, the lower one in the shade.
		local function layer(name: string, n: number, low: number, deep: number, o: any)
			local cuts, tips = {}, {}
			for i = 0, n do
				local t = 82 + 196 * i / n
				cuts[i + 1] = { t, low }
				if i < n then
					local m = 82 + 196 * (i + 0.5) / n
					tips[i + 1] =
						{ m, low - deep * (0.8 + 0.2 * ((i * 2) % 3)), if m < 180 then -6 else 6, 1.15 }
				end
			end
			o.name, o.part, o.cuts, o.tips, o.throw = name, { 180, 88 }, cuts, tips, false
			Fan.put(w, hair, o)
		end
		layer("under", 9, -0.6, 0.46, {
			lift = 0.13,
			puff = 0.06,
			step = 0.03,
			fade = 6,
			rows = 4,
			top = 10,
			shade = hair.shadeOf,
			colour = hair.shadeOf(w.colours.hair),
		})
		layer(
			"over",
			8,
			-0.3,
			0.46,
			{ lift = 0.24, puff = 0.1, step = 0.05, fade = 6, rows = 7, shade = hair.shadeOf, dark = 0.28 }
		)
		-- One clean row of large points in the neck, standing off it.
		local head = w.M.head
		for i, t in { 106, 254, 130, 230, 155, 205, 180 } do
			local a = math.rad(t)
			local x, z = math.sin(a), -math.cos(a)
			local out, low = if i < 3 then 1.34 else 1.2, if i < 3 then -0.86 else -1.0 + 0.06 * (i % 2)
			lock("nape", { 0.4, 0.62, 0.68, 0.62, 0.46, 0 }, {
				{ t, 14, 0.14 },
				{ t, -10, 0.2 },
				head + V(x * 1.08, -0.5, z * 1.08),
				head + V(x * 1.14, -0.74, z * 1.14),
				head + V(x * out, low, z * out),
			}, { bones = 1, hold = 0.5, thick = 0.4, rings = 8 })
		end
		for s = -1, 1, 2 do
			Mane.flick(
				lock,
				w,
				{ turn = 180 - s * 64, high = 22, reach = 0.44, up = 0.16, size = 0.96, lift = 0.2 }
			)
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		for s = -1, 1, 2 do
			lock("side", wide("leaf", 0.84), {
				{ 66 * s, 44, 0.06 },
				{ 74 * s, 20, 0.18 },
				{ 76 * s, -6, 0.18 },
				{ 75 * s, -28, 0.12 },
				head + V(0.86 * s, -0.84, -0.42),
				head + V(0.66 * s, -1.06, -0.56),
			}, { bones = 1, hold = 0.5 })
		end
		Fan.put(w, hair, {
			cuts = {
				{ -90, 0.1 },
				{ -66, 0.3 },
				{ -40, 0.46 },
				{ -14, 0.58 },
				{ 6, 0.62 },
				{ 33, 0.48 },
				{ 62, 0.3 },
				{ 90, 0.1 },
			},
			tips = {
				{ -76, -0.36, 0, 1.2 },
				{ -54, -0.02, -2, 1.05 },
				{ -30, 0.18, -5, 1.05 },
				{ -4, 0.06, -3, 1.05 },
				{ 23, 0.18, 5, 1.05 },
				{ 51, 0, 2, 1.05 },
				{ 76, -0.36, 0, 1.2 },
			},
			across = 6,
			lift = 0.19,
			puff = 0.08,
			step = 0.05,
			shade = hair.shadeOf,
			shine = Tone.glint(w, OWN, w.Colour.mix(w.colours.hair, 0xFFE0A0, 0.4)),
			shineAt = 0.6,
		})
	end,
}
