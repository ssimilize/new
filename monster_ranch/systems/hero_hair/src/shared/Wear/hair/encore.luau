--!native
-- An enormous high tail, coral into violet, in curls as thick as arms down to the hip, held by a bow with a loudspeaker.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Curl = require(Build.Curl)
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Small = require(Build.Small)
local Tone = require(Build.Tone)

local OWN = 0xF67E68 -- the hair it was drawn in
local wide = Mane.wide

local function start(w: any, hair: any): any
	local c = w.colours
	hair.line = Tone.line(w, OWN, c.hair, 0x7A1E5A, 0.5)
	hair.ring = false
	Mane.clean(hair, {
		shade = function(before)
			return Tone.mix(w, OWN, before, 0xA02A6A, 0.36)
		end,
		glint = Tone.glint(w, OWN, w.Colour.mix(w.colours.hair, 0xFFD8B0, 0.5)),
		lines = 1,
	})
	return Mane.set(hair, { stiff = 0.8, tipFrom = 0.6, tipMuch = 0.3, thick = 0.46 })
end

local BOW = {
	{ 0, 0.14 },
	{ 0.36, 0.34 },
	{ 1.02, 0.6, true },
	{ 0.94, 0.02 },
	{ 1, -0.54, true },
	{ 0.36, -0.3 },
	{ 0, -0.14 },
}

return {
	id = "encore",
	slot = "hair",
	name = "Encore Tail",
	set = "encore",
	tier = 3,
	channels = { "hair", "tip", "second", "glow", "metal" },
	line = { front = 0.72, side = 0.06, shade = 0.32 },
	cap = { back = -0.44, lift = 0.13, cell = 0.22, ring = 200 },
	back = function(w, hair)
		local c = w.colours
		local lock = start(w, hair)
		local KNOT = { 160, 62 }
		-- Combed up from the neck to the knot.
		for i = -4, 4 do
			local turn = 180 + i * 28
			local low = if math.abs(i) >= 3 then -4 else -26 + math.abs(i) * 5
			lock("comb", { 0.4, 0.62, 0.66, 0.6, 0.3 }, {
				{ KNOT[1] + i * 10, KNOT[2] + 4, 0.15 },
				{ turn - i * 4, 40 - math.abs(i) * 1.5, 0.16 },
				{ turn, 10, 0.14 },
				{ turn, low - 8, 0.09 },
				{ turn - i * 1.5, low - 24, 0.02 },
			}, { thick = 0.2, bones = 0, tipMuch = 0, ink = false })
		end
		-- The tail: up, over, and down beside her right shoulder in two big waves, so that it shows from the front too.
		-- Its curls lie around one row of bones.
		local knot = w.Hair.at(KNOT[1], KNOT[2], 0.16)
		local spine = {
			knot,
			knot + V(0.22, 0.52, 0.24),
			knot + V(0.6, 0.62, 0.74),
			knot + V(1.1, 0.06, 1.16), -- behind the shoulder: what she wears on her back stands before it
			knot + V(1.36, -0.8, 1.3),
			knot + V(1.04, -1.62, 1.32),
			knot + V(1.34, -2.44, 1.34),
			knot + V(1.02, -3.2, 1.4),
			knot + V(1.26, -3.86, 1.5),
		}
		local chain = hair:Chain({
			name = "tail",
			path = spine,
			bones = 6,
			stiff = 0.16,
			damp = 0.36,
			heavy = 0.6,
			wind = 1,
		})
		chain.kind = "tail"
		chain.most = 40 -- (degrees a bone may bend: the curls lie a whole stud around them, with 70 they were drawn out in a fall)
		-- Three thick curls around each other, as a rope is laid, and two that spring out of it.
		local function tone(p: number): any
			return w.Colour.mix(c.hair, c.tip, math.clamp((p - 0.2) * 1.55, 0, 1))
		end
		local function curl(
			name: string,
			from: number,
			to: number,
			turns: number,
			start_: number,
			r: any,
			size: any,
			line: any
		)
			local whole = w.Lock.along(w.Lock.soft(spine, 8), 41)
			local own = {}
			for i = math.floor(from * 40) + 1, math.floor(to * 40) + 1 do
				table.insert(own, whole[i])
			end
			Curl.put(hair, {
				name = name,
				path = Curl.helix(w, own, { r = r, turns = turns, from = start_, steps = 8 }),
				wide = size,
				rings = math.ceil(10 * turns) + 3,
				sides = 8,
				chain = chain,
				base = tone(from),
				tip = tone(to),
				tipFrom = 0,
				lines = line or { -0.3, 0.35 },
				deep = 0.22,
			})
		end
		local FAT = { 0.18, 0.38, 0.44, 0.4, 0.34, 0.31, 0.3, 0.29, 0.26, 0.17, 0.02 }
		curl("curl", 0, 1, 2.45, 0, { 0.1, 0.42, 0.46, 0.36, 0.28, 0.25, 0.25, 0.24, 0.2 }, FAT)
		curl("curl", 0, 0.92, 2.2, 120, { 0.1, 0.42, 0.46, 0.36, 0.28, 0.26, 0.28, 0.34 }, FAT)
		curl("curl", 0, 0.82, 1.95, 240, { 0.1, 0.42, 0.46, 0.36, 0.29, 0.28, 0.34, 0.46 }, FAT)
		curl("loose", 0.34, 0.7, 0.9, 20, { 0.3, 0.5, 0.56, 0.64 }, { 0.12, 0.22, 0.21, 0.15, 0.02 }, {})
		curl("loose", 0.52, 0.9, 0.9, 200, { 0.24, 0.44, 0.5, 0.6 }, { 0.12, 0.21, 0.2, 0.14, 0.02 }, {})

		-- The bow stands on the crown like a hair band, the loudspeaker in its middle.
		local stand = CFrame.Angles(math.rad(-8), 0, math.rad(-3))
		local where = V(0.12, 1.5, -0.1)
		for side = -1, 1, 2 do
			local line = {}
			for i, p in BOW do
				line[i] = { p[1] * side, p[2], p[3] }
			end
			local soft = Small.smooth(line, if w.far then 1 else 3)
			local wing = Small.plate(
				w,
				soft,
				{ thick = 0.3, colour = c.second, middle = { 0.56 * side, 0.01 }, rings = 5 }
			)
			w.Cut.split(wing, function(x, y)
				-- A line of light that runs along the edge, and the fold that comes out of the knot.
				local a = math.abs(x)
				local far = math.min(0.95 - a, (0.15 + a * 0.43 - math.abs(y - 0.01)) * 0.92, a - 0.24)
				return 0.032 - math.abs(far - 0.09)
			end, c.glow)
			w.Cut.split(wing, function(x, y)
				local a = math.abs(x)
				return 0.03 * (1 - a / 0.74) - math.abs(math.abs(y - 0.01) - a * 0.14)
			end, w.Colour.mix(c.second, 0x140A30, 0.5))
			local put = Small.at(w, where, stand * CFrame.Angles(0, math.rad(-14 * side), 0))
			put.name, put.finish, put.line, put.far = "bow", "matt", 0.03, true
			w:Put(wing, put)
		end
		local dark = c.metal
		local speaker = Small.disc(w, {
			{ 0.14, 0 },
			{ 0.14, 0.35 },
			{ -0.08, 0.38 },
			{ -0.16, 0.34 },
			{ -0.165, 0.3 },
			{ -0.165, 0.265 },
			{ -0.15, 0.24 },
			{ -0.06, 0.15 },
			{ -0.03, 0.115 },
			{ -0.09, 0.09 },
			{ -0.11, 0 },
		}, function(piece)
			return if piece == 5
				then c.glow
				elseif piece == 7 then 0xC9C6D6
				elseif piece == 8 then 0x8E8AA4
				elseif piece >= 9 then w.Colour.mix(dark, 0xFFFFFF, 0.14)
				else dark
		end, 24)
		local on = Small.at(w, where + V(0, 0.02, -0.16), stand)
		on.name, on.finish, on.line, on.far = "speaker", "shine", 0.025, true
		w:Put(speaker, on)
	end,
	front = function(w, hair)
		local c, head = w.colours, w.M.head
		local lock = start(w, hair)
		for s = -1, 1, 2 do
			lock("side", wide("leaf", 0.62), {
				{ 58 * s, 54, 0.1 },
				{ 68 * s, 30, 0.2 },
				{ 72 * s, 4, 0.18 },
				{ 72 * s, -22, 0.12 },
				head + V(0.88 * s, -0.86, -0.38),
				head + V(0.72 * s, -1.18, -0.46),
			}, { lines = { 0.2 * s }, bones = 2, hold = 0.5, stiff = 0.7 })
		end
		-- Swept from the crown over her left brow, and a shorter half over the right one.
		Fan.put(w, hair, {
			part = { -14, 88 },
			sweep = 9,
			cuts = {
				{ -80, -0.04 },
				{ -56, 0.22 },
				{ -38, 0.4 },
				{ -19, 0.56 },
				{ 2, 0.44 },
				{ 23, 0.34 },
				{ 42, 0.24 },
				{ 80, -0.04 },
			},
			tips = {
				{ -66, -0.5, 1, 1.2 },
				{ -49, 0, -3, 1.3 },
				{ -31, 0.2, -4, 1.3 },
				{ -4, 0.22, 7, 1.2 },
				{ 17, 0.12, 6, 1.3 },
				{ 36, 0.02, 5, 1.3 },
				{ 62, -0.42, 3, 1.2 },
			},
			lift = 0.16,
			puff = 0.07,
			step = -0.025,
			shade = hair.shadeOf,
			lines = 2,
			shine = Tone.glint(w, OWN, w.Colour.mix(c.hair, 0xFFD8B0, 0.5)),
			shineAt = 0.6,
		})
		lock("wisp", { 0.13, 0.18, 0.17, 0.12, 0 }, {
			{ -20, 84, 0.06 },
			head + V(-0.3, 1.52, -0.42),
			head + V(-0.66, 1.66, -0.6),
			head + V(-1.02, 1.56, -0.7),
			head + V(-1.24, 1.32, -0.72),
		}, { lines = {}, stiff = 0.7, rings = 9, thick = 0.6 })
	end,
}
