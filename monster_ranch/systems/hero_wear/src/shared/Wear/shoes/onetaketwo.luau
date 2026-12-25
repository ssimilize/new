--!native
--[[
	Take One, Take Two: patent leather with a white spat, and on each toe lies a clapper with a bow at its hinge. It opens while the
	foot is in the air and bites shut when it comes down. Behind, on the spat, stands which one it is: 1 on the right, 2 on the left;
	and under the soles, for everybody who flies behind her: THE END.
	Page: design/hero/lands/film.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Film = require(Build.Film)
local Foot = require(Build.Foot)
local Slab = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, abs, max, min, sqrt, clamp, floor =
	math.rad, math.sin, math.abs, math.max, math.min, math.sqrt, math.clamp, math.floor

local X = 0.375
local HINGE = V(X, 0.5, -0.24)
local LONG, HALF = 0.56, 0.285 -- the clapper: how long, half as wide
local LEAN = -21 -- degrees it slopes down to the toe
local CLAPS = { star = 1, cheer = 1.6, laugh = 1.4, use = 0.8, gift = 1.2, bump = 0.4 }

-- Figures as strokes, one unit high.
local ONE = { { -0.16, 0.28, 0.04, 0.5 }, { 0.04, 0.5, 0.04, -0.5 }, { -0.18, -0.5, 0.24, -0.5 } }
local TWO = {
	{ -0.26, 0.24, -0.1, 0.46 },
	{ -0.1, 0.46, 0.14, 0.46 },
	{ 0.14, 0.46, 0.25, 0.22 },
	{ 0.25, 0.22, -0.26, -0.5 },
	{ -0.26, -0.5, 0.28, -0.5 },
}
-- Letters from -1 to 1.
local LETTERS = {
	T = { { -1, 1, 1, 1 }, { 0, 1, 0, -1 } },
	H = { { -1, 1, -1, -1 }, { 1, 1, 1, -1 }, { -1, 0, 1, 0 } },
	E = { { -1, 1, -1, -1 }, { -1, 1, 1, 1 }, { -1, 0, 0.7, 0 }, { -1, -1, 1, -1 } },
	N = { { -1, -1, -1, 1 }, { -1, 1, 1, -1 }, { 1, -1, 1, 1 } },
	D = {
		{ -1, 1, -1, -1 },
		{ -1, 1, 0.4, 1 },
		{ 0.4, 1, 1, 0.4 },
		{ 1, 0.4, 1, -0.4 },
		{ 1, -0.4, 0.4, -1 },
		{ 0.4, -1, -1, -1 },
	},
}
local function stroke(rows: { { number } }, u: number, v: number): number
	local best = 9
	for _, o in rows do
		local dx, dy = o[3] - o[1], o[4] - o[2]
		local t = clamp(((u - o[1]) * dx + (v - o[2]) * dy) / (dx * dx + dy * dy), 0, 1)
		best = min(best, (u - o[1] - dx * t) ^ 2 + (v - o[2] - dy * t) ^ 2)
	end
	return sqrt(best)
end

return {
	id = "onetaketwo",
	slot = "shoes",
	name = "Take One, Take Two",
	set = "taketwo",
	tier = 3,
	sound = "clap",
	channels = { "main", "second", "accent", "metal" },
	make = function(w)
		local Cut, Move = w.Cut, w.Move
		local c, far = w.colours, w.far
		local here = w.Figure.bind("waist"):Inverse()
		local tones = { tint = Film.tone }
		local SPAT = 0.33
		local STICK = CFrame.new(HINGE) * CFrame.Angles(rad(LEAN), 0, 0) -- -Z runs down to the toe

		for side = 1, -1, -2 do
			local cx = X * side
			local ankle = (if side > 0 then "right" else "left") .. "ankle"

			-- ── The shoe ──
			local rows = {
				{ 0.02, 0.26, 0.5, 0.31, cx, 0 },
				{ 0.05, 0.305, 0.6, 0.35, cx, 0 },
				{ 0.1, 0.305, 0.6, 0.35, cx, 0 },
				{ 0.115, 0.29, 0.57, 0.335, cx, 0 },
				{ 0.24, 0.3, 0.56, 0.335, cx, 0 },
				{ 0.36, 0.28, 0.44, 0.315, cx, 0 },
				{ 0.47, 0.245, 0.31, 0.29, cx, 0 },
				{ 0.62, 0.225, 0.25, 0.26, cx, 0 },
				{ 0.74, 0.24, 0.255, 0.265, cx, 0 },
				{ 0.76, 0.2, 0.21, 0.22, cx, 0 },
			}
			if far then
				rows = { rows[1], rows[2], rows[5], rows[7], rows[9], rows[10] }
			end
			local shoe =
				w.Loft.make(rows, { sides = if far then 8 else 20, crisp = 60, colour = c.main, top = false })
			-- The spat: white, from the ankle down to a bent edge.
			local function spat(grow: number): any
				return function(_: number, y: number, z: number): number
					return y - (SPAT - 0.1 * clamp((z + 0.05) / 0.3, -1, 1)) + grow
				end
			end
			Cut.split(shoe, function(_, y)
				return 0.108 - y
			end, c.accent)
			Cut.split(shoe, function(_, y)
				return 0.036 - y
			end, c.main)
			Film.satin(w, shoe, c.main, { at = 20 })
			Cut.split(shoe, spat(0.017), w.ink)
			Cut.split(shoe, spat(0), c.second)
			if not far then
				-- Three buttons on the outside, and the fold they close.
				Cut.split(shoe, function(x, y, z)
					return if (x - cx) * side < 0.05 or y < 0.36 then -0.2 else 0.007 - abs(z + 0.085)
				end, Film.tone(c.second))
				Cut.split(shoe, function(x, y, z)
					if (x - cx) * side < 0.1 then
						return -0.2
					end
					local best = -0.2
					for i = 0, 2 do
						best = max(best, 0.03 - sqrt((y - 0.42 - i * 0.12) ^ 2 + (z + 0.02 - 0.02 * i) ^ 2))
					end
					return best
				end, w.ink)
				-- Behind: which one it is. (Seen from behind, her right is at the right.)
				local figure = if side > 0 then ONE else TWO
				Cut.split(shoe, function(x, y, z)
					return if z < 0.1
						then -0.2
						else 0.032 - stroke(figure, (x - cx) / 0.3, (y - 0.51) / 0.3) * 0.3
				end, w.ink)
			end
			w:Put(shoe, {
				name = "shoe" .. side,
				on = "waist",
				at = here,
				bind = Foot.bind(w, { ankle = 0.5, soft = 0.1, toe = 0.2 }),
				line = 0.034,
				thin = false,
				far = true,
				finish = "satin",
				tones = tones,
			})

			-- Under it, for all who fly behind her: THE on the left, END on the right, letters below each other as before a cinema.
			if not far then
				local under = {
					name = "end" .. side,
					on = "waist",
					at = here,
					bind = Foot.bind(w, { ankle = 0.5, soft = 0.1, toe = 0.2 }),
					line = false,
					thin = false,
					tones = false,
				}
				local strokes = {}
				for i, letter in if side > 0 then { "E", "N", "D" } else { "T", "H", "E" } do
					for _, one in LETTERS[letter] do
						local z = 0.17 - (i - 1) * 0.265
						table.insert(
							strokes,
							{ one[1] * 0.115, z + one[2] * 0.09, one[3] * 0.115, z + one[4] * 0.09 }
						)
					end
				end
				w:Put(
					Foot.mark(w, { at = cx, y = 0.02, colour = c.second, wide = 0.05, strokes = strokes }),
					under
				)
			end

			-- ── The clapper: the lower stick lies on the toe, the upper one bites ──
			local place = CFrame.new(cx - X, 0, 0) * STICK
			local hinge = place.Position
			local chain = w:Chain({
				name = "clap" .. side,
				kind = "own",
				above = ankle,
				points = { hinge, place * V(0, 0, -LONG) },
				move = function(_, s)
					local own, t = s.own, s.time
					local walk = clamp(s.speed / 12, 0, 1.2) * (1 - s.flat)
					-- Open while this foot is in the air; at rest it yawns once in a while; flying it chatters.
					local wide = 40 * walk * max(sin(t * 6.75 + (if side > 0 then 0 else math.pi)), 0)
					local yawn = (t * 0.17 + (if side > 0 then 0 else 0.13)) % 1
					if yawn > 0.9 then
						wide = max(wide, 34 * sin((yawn - 0.9) / 0.1 * math.pi) ^ 0.7)
					end
					if s.flat > 0.5 then
						wide =
							max(wide, if floor(t * 3 + (if side > 0 then 0 else 0.5)) % 4 == 0 then 30 else 6)
					end
					local joy = CLAPS[s.event]
					if joy and s.since < joy then
						wide = 38 * max(sin(s.since * 19 + (if side > 0 then 0 else math.pi)), 0)
					end
					-- (Slow to open, and shut at once.)
					local now = own.now or 0
					own.now = if wide < now
						then max(wide, now - 520 * s.dt)
						else Move.spring(own, "o", wide, 18, 0.9, s.dt)
					return CFrame.Angles(rad(max(own.now, 0)), 0, 0)
				end,
			})
			local function stick(turned: number): any
				local out = Slab.slab(w, {
					{ -HALF, -LONG, true },
					{ HALF, -LONG, true },
					{ HALF, 0.03, true },
					{ -HALF, 0.03, true },
				}, {
					thick = 0.075,
					rim = 0.1,
					side = c.second,
					border = c.second,
					face = c.second,
					middle = { 0, -LONG / 2 },
				})
				local wide = if far then 0.2 else 0.15
				Film.on(w, out, function(x, y)
					local k = (y + x * 0.62 * turned) / wide
					return if (k - floor(k)) < 0.5 then w.ink else c.second
				end)
				return out
			end
			-- (A slab looks to its -Z: laid down, that is up.)
			local flat = CFrame.Angles(rad(-90), 0, 0)
			local function put(shape: any, name: string, at: CFrame, bind: any, more: any?)
				local own = {
					name = name,
					on = "waist",
					at = here * at,
					bind = bind,
					line = 0.03,
					thin = false,
					far = true,
				}
				for k, v in more or {} do
					(own :: any)[k] = v
				end
				w:Put(shape, own)
			end
			put(stick(-1), "stick", place * CFrame.new(0, 0, 0) * flat, ankle, { tones = false })
			local upper = w.Hair.pin(chain, 1)
			put(stick(1), "stick", place * CFrame.new(0, 0.08, 0) * flat, upper, { tones = false })
			put(
				Film.bow(w, { size = 0.62, colour = c.accent }),
				"bow",
				place * CFrame.new(0, 0.17, -0.02) * CFrame.Angles(rad(38), 0, 0),
				upper,
				{ line = 0.026, finish = "satin", tones = tones }
			)
		end
		w:Cover(w.Field.pair(w.Field.column({
			{ -0.1, 0.27, 0.5, 0.3, X, 0 },
			{ 0.36, 0.25, 0.4, 0.28, X, 0 },
			{ 0.72, 0.2, 0.21, 0.22, X, 0 },
		}, 0.02)))
	end,
}
