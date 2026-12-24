--!native
-- Down, not hair: short and full, in small petals from the crown to the jaw, and every end of it turns out.
local V = Vector3.new
local Build = script.Parent.Parent.Parent.Build
local Live = script.Parent.Parent.Parent.Live
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Tone = require(Build.Tone)

local OWN = 0xFDDE0E -- the hair it was drawn in

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		line = Tone.line(w, OWN, c.hair, 0x7A3A04, 0.62),
		shade = function(before)
			return Tone.mix(w, OWN, before, 0xE07A08, 0.5)
		end,
		deep = function(before)
			return Tone.mix(w, OWN, before, 0xCC6006, 0.62)
		end,
		glint = Tone.glint(w, OWN, 0xFFF08A),
	}, { stiff = 0.8, tipMuch = 0, thick = 0.5 })
end

-- An end that turns out. Before the ear its broad side looks forwards, behind it backwards; its lower edge lies in the shade.
local function petal(lock: any, w: any, s: number, one: any)
	local behind = one[1] > 98
	Mane.flick(lock, w, {
		name = "petal",
		turn = 180 - s * (180 - one[1]),
		high = one[2],
		reach = one[3],
		up = one[4],
		size = one[5],
		root = 28,
		lift = 0.24,
		twist = if behind then -46 else 58,
		lit = if behind then -s else s,
		bones = if one[2] > 20 or one[1] > 140 then 0 else 1,
		rings = 8,
		fine = 0,
	})
end

return {
	id = "chickfluff",
	slot = "hair",
	name = "Chick Fluff",
	set = "hatched",
	tier = 2,
	channels = { "hair", "tip" },
	-- She has only just hatched: down comes loose, a handful when she is petted or bumps into something.
	live = require(Live.Dust)({
		spot = "down",
		sprite = "feather",
		colour = "hair",
		rate = 0.12,
		fast = 4,
		awake = 12,
		size = 0.34,
		gravity = 0.3,
		turn = 80,
		life = { 1.4, 2.6 },
		felt = { "pet", "love", "gift", "bump" },
		throw = 8,
	}),
	line = { front = 0.76, side = 0.18, shade = 0.1 },
	cap = { back = -0.5, lift = 0.12, cell = 0.26, ink = false, ring = 200 },
	back = function(w, hair)
		-- Where it comes loose: all along the lower edge.
		for i = 0, 6 do
			local a = math.rad(90 + i * 30.0)
			w:Spot("down", "neck", w.M.head + V(math.sin(a) * 1.25, -0.6, -math.cos(a) * 1.25 + 0.1))
		end
		local lock = start(w, hair)
		local deep = hair.shadeOf(w.colours.hair)
		-- Rows of petals. What the row above covers lies in its shade, down to an edge like the points of that row.
		local function layer(name: string, n: number, low: number, long: number, o: any)
			local cuts, tips = {}, {}
			for i = 0, n do
				local t = 80 + 200 * i / n
				cuts[i + 1] = { t, low + 0.05 * math.sin(i * 2.1) }
				if i < n then
					local m = 80 + 200 * (i + 0.5) / n
					tips[i + 1] = {
						m,
						low - long * (0.82 + 0.18 * math.sin(i * 2.6 + low * 9)),
						if m < 176 then -6 else 6,
						0.8,
					}
				end
			end
			local from = o.shaded
			if from then
				o.colour = function(q, p)
					return if p > from + 0.05 * math.abs((q * 1.3) % 1 * 2 - 1) then deep else w.colours.hair
				end
			end
			o.name, o.part, o.cuts, o.tips, o.throw = name, { 180, 88 }, cuts, tips, false
			o.fade, o.shade, o.lines, o.hug, o.across = 6, hair.shadeOf, 0, 0.4, 4
			Fan.put(w, hair, o)
		end
		layer("under", 9, -0.74, 0.32, {
			lift = 0.17,
			puff = 0.1,
			step = 0.05,
			rows = 3,
			top = 0,
			dark = 0.2,
			shaded = 0.3,
			swing = { from = 0, many = 4, stiff = 0.6, wind = 0.6 },
		})
		layer("lower", 8, -0.45, 0.3, {
			lift = 0.24,
			puff = 0.12,
			step = 0.05,
			rows = 3,
			top = 14,
			dark = 0.18,
			shaded = 0.32,
			swing = { from = 0, many = 4, stiff = 0.6, wind = 0.6 },
		})
		layer("middle", 7, -0.1, 0.32, {
			lift = 0.29,
			puff = 0.13,
			step = 0.05,
			rows = 4,
			top = 36,
			dark = 0.16,
			shaded = 0.36,
		})
		layer("over", 6, 0.34, 0.36, {
			lift = 0.33,
			puff = 0.14,
			step = 0.05,
			rows = 7,
			crown = true,
			dark = 0.14,
			shine = Tone.glint(w, OWN, 0xFFF08A),
			shineAt = 0.62,
		})
		-- Ends that turn out all around, from the crown to the neck: broad petals, seen from before and from behind.
		for s = -1, 1, 2 do
			for _, one in
				{
					{ 94, 4, 0.62, 0.14, 0.9 },
					{ 100, -26, 0.56, 0.02, 0.98 },
					{ 126, -36, 0.36, 0, 0.8 },
					{ 116, 34, 0.52, 0.12, 1.02 },
					{ 152, -38, 0.32, 0.02, 0.76 },
				}
			do
				-- From afar the crown is round enough without its own.
				if w.far and (one[2] > 20 or one[1] > 140) then
					continue
				end
				petal(lock, w, s, one)
			end
		end
	end,
	front = function(w, hair)
		local lock = start(w, hair)
		local head = w.M.head
		for s = -1, 1, 2 do
			-- Round the cheek and in under it.
			lock("side", { 0.1, 0.5, 0.6, 0.56, 0.4, 0 }, {
				{ 58 * s, 40, 0.08 },
				{ 72 * s, 16, 0.2 },
				{ 77 * s, -10, 0.24 },
				{ 75 * s, -32, 0.18 },
				head + V(0.72 * s, -0.96, -0.52),
			}, { bones = 1, hold = 0.5, rings = 10 })
		end
		-- Over her left brow it stands off, over the right ear two small ones.
		petal(lock, w, -1, { 64, 32, 0.66, 0.08, 1 })
		petal(lock, w, -1, { 80, 2, 0.52, 0.06, 0.9 })
		petal(lock, w, 1, { 74, 10, 0.5, 0.02, 0.86 })
		Fan.put(w, hair, {
			name = "fringe",
			swing = true,
			cuts = {
				{ -84, 0.16 },
				{ -16, 0.68 },
				{ 20, 0.62 },
				{ 84, 0.12 },
			},
			tips = {
				{ -54, 0.06, -8, 1.1 },
				{ 1, 0, 0, 1.1 },
				{ 54, 0.04, 8, 1.1 },
			},
			lift = 0.21,
			puff = 0.1,
			step = 0.04,
			hug = 0.45,
			across = 9,
			rows = 7,
			shade = hair.shadeOf,
			dark = 0.2,
			shine = Tone.glint(w, OWN, 0xFFF08A),
			shineAt = 0.52,
			lines = 0,
			crown = true,
		})
	end,
}
