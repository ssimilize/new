--!native
-- Twirl Beat: a short pleated skirt with glitter along its hem, over dark leggings that go down into the boots.
-- Places are read off the sheet (tools/cells.py encore front:12,16,17,19,21 side:7).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Pleat = require(script.Parent.Parent.Parent.Build.Pleat)
local Skirt = require(script.Parent.Parent.Parent.Build.Skirt)

local INK = 0.034

return {
	id = "twirlbeat",
	slot = "bottom",
	name = "Twirl Beat Skirt",
	set = "encore",
	tier = 3,
	channels = { "second", "tip", "main", "metal" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local cloth = w.Colour.mix(c.second, c.tip or c.second, 0.5)
		local pale = w.Colour.mix(cloth, c.main, 0.4)

		local HEM = 1.455
		local ROWS = {
			{ 2.13, 0.46, 0.43, 0.345 },
			{ 2.08, 0.5, 0.465, 0.38 },
			{ 1.94, 0.595, 0.53, 0.475 },
			{ 1.74, 0.7, 0.61, 0.565 },
			{ HEM, 0.765, 0.67, 0.625 },
		}
		-- The hem hangs a little lower in front and behind than at her sides.
		local function rise(degrees: number): number
			return 0.09 * math.sin(math.rad(degrees)) ^ 2
		end
		local skirt, over, fold = Pleat.make(w, {
			rows = ROWS,
			many = 14,
			deep = 0.02,
			up = 0.022,
			inner = if w.far then { 5 } else { 3, 5 },
			colour = cloth,
			inside = Lay.tone(Lay.tone(cloth)),
			thick = 0.03,
			lift = function(degrees, i)
				return rise(degrees) * math.clamp((2.08 - ROWS[i][1]) / (2.08 - HEM), 0, 1)
			end,
		})
		local function outer(x: number, _: number, z: number, a: number?, _: number?, k: number?): boolean
			return not Skirt.inside(x, z, a, k)
		end
		local function up(x: number, y: number, z: number): number
			return y - HEM - rise(math.deg(math.atan2(x, -z)))
		end
		local GLITTER = 0.205
		Cut.split(skirt, function(x, y, z, a, b, k)
			return if outer(x, y, z, a, b, k) then GLITTER - up(x, y, z) else -0.3
		end, pale)
		if not w.far then
			-- Glitter: soft flakes in half the colour, bright round grains; thrown by hand, another throw on every pleat.
			local function throw(salt: number, count: number, small: number, big: number): any
				local faces = {}
				for face = -7, 7 do
					local list = {}
					local dice = (face % 14) * 7919 + salt
					local function roll(): number
						dice = (dice * 16807 + 11) % 2147483647
						return dice / 2147483647
					end
					roll()
					for i = 1, count do
						-- Of five throws the one that lies farthest from the others.
						local best, much = nil :: any, -1
						for _ = 1, 5 do
							local p, q = (roll() - 0.5) * 0.23, 0.03 + roll() * (GLITTER - 0.045)
							local near = 1
							for _, o in list do
								near = math.min(near, math.sqrt((o[1] - p) ^ 2 + (o[2] - q) ^ 2))
							end
							if near > much then
								best, much = { p, q, small + (big - small) * roll() ^ 2 }, near
							end
						end
						list[i] = best
					end
					faces[face] = list
				end
				return function(x, y, z, a, b, k)
					local high = up(x, y, z)
					if high > GLITTER + 0.02 or not outer(x, y, z, a, b, k) then
						return -0.1
					end
					local off, face = fold.at(x, y, z)
					-- From the middle of the face.
					local u = if off > 0 then off - 0.165 else off + 0.165
					local best = -0.1
					for _, o in faces[face] do
						local dx, dy = u - o[1], high - o[2]
						if dx * dx + dy * dy < 0.01 then
							best = math.max(best, o[3] - math.sqrt(dx * dx + dy * dy))
						end
					end
					return best
				end
			end
			Cut.split(skirt, throw(3, 7, 0.013, 0.028), w.Colour.mix(pale, c.main, 0.3))
			Cut.split(skirt, throw(11, 11, 0.008, 0.018), c.main)
		end
		fold.paint(w, skirt, { shade = Lay.tone, line = 0.024, wide = 0.056, on = outer })
		w:Put(skirt, {
			name = "skirt",
			thin = 1.2,
			line = INK,
			bind = Skirt.hang(w, nil, 0.42),
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number, a: number?, _: number?, k: number?): number
					-- Under the belt, and the inside.
					return if Skirt.inside(x, z, a, k) then -1 else y - 2.035
				end,
			},
		})
		w:Cover(Field.both(0, Field.grow(over, 0.05), Field.plane(0, -1, 0, -1.55)))

		-- The leggings.
		local X = 0.31
		local tights = w.Colour.mix(c.metal, c.second, 0.16)
		local hips = Field.column({
			{ 1.42, 0.42, 0.33, 0.29 },
			{ 1.6, 0.47, 0.35, 0.33 },
			{ 1.8, 0.46, 0.35, 0.33 },
			{ 1.98, 0.42, 0.34, 0.32 },
			{ 2.06, 0.38, 0.31, 0.29 },
		}, 0.1)
		local leg = Field.column({
			{ 0.76, 0.232, 0.265, 0.262, X },
			{ 1.0, 0.24, 0.28, 0.255, X },
			{ 1.2, 0.25, 0.31, 0.262, X },
			{ 1.42, 0.26, 0.34, 0.275, X },
			{ 1.55, 0.25, 0.32, 0.26, X },
			{ 1.65, 0.24, 0.3, 0.24, X },
		}, 0.05)
		local half = Field.both(0.03, Field.join(0.06, hips, leg), Field.plane(-1, 0, 0, 0.002))
		local cloth2 = w.Skin.over(half, { -0.06, 0.7, -0.5, 0.75, 2.2, 0.5 }, 0.135, { colour = tights })
		w:Put(cloth2, {
			name = "trousers",
			pair = true,
			bind = "half",
			line = INK,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, _: number): number
					return math.max(y - 1.375, 0.1 - x + 0.05 * (y - 1.0))
				end,
			},
		})
		w:Cover(Field.grow(Field.join(0.06, hips, Field.pair(leg)), 0.06))
		-- The legs of the shorts are wider than hers.
		w:Cover(
			Field.pair(Field.column({ { 1.0, 0.42, 0.42, 0.42, X }, { 1.7, 0.42, 0.42, 0.42, X } }, 0.02))
		)
		-- A shirt is tucked in.
		w:Cover(Field.both(0, Field.grow(hips, 0.14), Field.plane(0, 1, 0, 2.05)))
	end,
}
