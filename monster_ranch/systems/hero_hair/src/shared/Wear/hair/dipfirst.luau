--!native
--[[
	Dip First: her hair is one brush. A band of tin holds it, high at the back, and behind it the bristles swell, as thick as her head,
	dipped in coral from the middle on; from the end it drips. The fringe is another one, a flat brush, and has been in the yellow.
	Page: design/hero/lands/painted.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tail = require(Build.Tail)
local Tone = require(Build.Tone)
local Paint = require(Systems.HeroWear.Build.Paint)
local V = Vector3.new

local OWN = 0xA8602F -- the hair it was drawn in
local KNOT, WAY = V(0.05, 0.98, 0.72), V(0.06, 0.7, 0.66).Unit
local END = V(0.5, -0.16, 2.36)

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		glint = Tone.glint(w, OWN, 0xF2C07A),
		line = Tone.line(w, OWN, c.hair, 0x35160C, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x4A1D14, 0.4),
		deep = Tone.mix(w, OWN, c.hair, 0x4A1D14, 0.6),
	}, { tipMuch = 0 })
end

return {
	id = "dipfirst",
	slot = "hair",
	name = "Dip First",
	set = "nearlydone",
	tier = 4,
	channels = { "hair", "tip", "metal", "second" },
	line = { front = 0.76, side = 0.18, shade = 0.1 },
	cap = { back = -0.5, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local head = w.M.head
		Slick.put(w, hair, {
			lift = 0.13,
			knots = { { 176, 53 } },
			lit = Tone.glint(w, OWN, 0xF2C07A),
			many = 34,
			both = true,
			from = { { 24, 58 }, { 60, 24 }, { 80, 4 }, { 104, -4 }, { 124, -24 }, { 150, -36 } },
		})
		-- ── The band: tin, pressed on in two rings, one bright side ──
		local frame = CFrame.fromMatrix(head + KNOT, WAY:Cross(Vector3.zAxis).Unit, WAY)
		local put = Small.on(w, frame, "neck")
		put.name, put.finish, put.line, put.far = "band", "satin", 0.032, true
		local band = w.Loft.make({
			{ -0.06, 0.24 },
			{ 0.02, 0.33 },
			{ 0.09, 0.33 },
			{ 0.13, 0.29 },
			{ 0.2, 0.3 },
			{ 0.24, 0.345 },
			{ 0.31, 0.345 },
			{ 0.35, 0.31 },
			{ 0.52, 0.36 },
			{ 0.55, 0.34 },
		}, { sides = if far then 7 else 16, crisp = 60, colour = c.metal, bottom = false, top = false })
		if not far then
			local function ring(at: number): any
				return function(_: number, y: number): number
					return 0.014 - math.abs(y - at)
				end
			end
			for _, at in { 0.13, 0.35 } do
				w.Cut.split(band, ring(at), mix(c.metal, w.ink, 0.75))
			end
			w.Cut.split(band, function(x, _, z)
				return math.cos(math.atan2(x, z) - 0.5) - 0.94
			end, 0xFFFFFF)
			w.Cut.split(band, function(x, _, z)
				return math.cos(math.atan2(x, z) + 1.2) - 0.86
			end, mix(c.metal, w.ink, 0.36))
		end
		w:Put(band, put)

		-- ── The bristles ──
		local chain = Tail.put(w, hair, {
			path = {
				KNOT + WAY * 0.42,
				KNOT + WAY * 0.72,
				V(0.14, 1.76, 1.52),
				V(0.24, 1.74, 1.98),
				V(0.36, 1.38, 2.34),
				V(0.46, 0.84, 2.5),
				V(0.52, 0.3, 2.48),
				END,
			},
			-- (Thin where it leaves the band: thicker than the tin, its strands stood through it like teeth.)
			wide = { 0.24, 0.5, 0.64, 0.74, 0.76, 0.66, 0.4, 0.03 },
			up = V(0.6, 0.3, 0.8),
			flat = 0.9,
			sides = 18,
			rings = 40,
			bones = 4,
			stiff = 0.42,
			strands = 17,
			lit = Tone.glint(w, OWN, 0xF2C07A),
			tipFrom = 1,
			dip = { c.tip, 0.5, 0.42, Paint.tone(c.tip) },
			locks = {
				{ 0.16, 0.62, 0.95, 0.14, 0.2 },
				{ 0.12, 0.56, -0.95, 0.12, 0.18 },
			},
		})
		if not far then
			-- What was too much for it.
			local at = Small.on(w, CFrame.new(head + END), w.Hair.pin(chain, 4))
			at.name, at.line, at.thin, at.tones = "drip", 0.024, false, false
			w:Put(Paint.drop(w, V(0, 0.08, -0.02), 0.34, 0.075, c.tip), at)
		end
	end,
	front = function(w, hair)
		start(w, hair)
		local c = w.colours
		-- Cut straight across: six bundles of bristles, one a little shorter than the next.
		Fan.put(w, hair, {
			name = "fringe",
			part = { -8, 78 },
			cuts = {
				{ -80, 0.0 },
				{ -52, 0.4 },
				{ -30, 0.36 },
				{ -7, 0.42 },
				{ 16, 0.37 },
				{ 38, 0.42 },
				{ 80, 0.02 },
			},
			tips = {
				{ -68, -0.2, 0, 0.55 },
				{ -41, 0.24, 0, 0.5 },
				{ -18, 0.2, 0, 0.5 },
				{ 5, 0.26, 0, 0.5 },
				{ 27, 0.2, 0, 0.5 },
				{ 66, -0.24, 0, 0.55 },
			},
			lift = 0.18,
			puff = 0.05,
			step = 0.03,
			hug = 0.45,
			close = 0.3,
			across = 7,
			rows = 8,
			lines = 1.4,
			shine = Tone.glint(w, OWN, 0xF2C07A),
			shineAt = 0.62,
			shade = hair.shadeOf,
			dark = 0.2,
			dip = { c.second, 0.13, 0.09 },
		})
	end,
}
