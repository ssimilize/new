--!native
-- Sparkle Steps: round magenta shoes, open on the instep, a square cut stone as a buckle.
-- All places are read off the sheet (tools/cells.py gemqueen grid 3.4 0).
local Build = script.Parent.Parent.Parent.Build
local Foot = require(Build.Foot)
local Lay = require(Build.Lay)
local Gem = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Gem)

local INK = 0.034
local X = 0.335

return {
	id = "sparklesteps",
	slot = "shoes",
	name = "Sparkle Steps",
	set = "gemqueen",
	tier = 3,
	channels = { "main", "metal", "skin" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local hide, done = Lay.night(w, c.main)
		local deep = Lay.tone(hide)
		-- lift: how much of the rise from the toes to the heel a row has.
		local ROWS = {
			{ 0.012, 0.16, 0.4, 0.22, 2.4, 0 },
			{ 0.012, 0.25, 0.52, 0.33, 2.4, 0 },
			{ 0.05, 0.282, 0.595, 0.375, 2.4, 0 },
			{ 0.13, 0.288, 0.635, 0.39, 2.3, 0 },
			{ 0.22, 0.288, 0.62, 0.385, 2.2, 0 },
			{ 0.31, 0.282, 0.555, 0.375, 2.15, 0.25 },
			{ 0.375, 0.272, 0.46, 0.36, 2.1, 0.7 },
			{ 0.415, 0.262, 0.37, 0.345, 2.1, 1 },
			{ 0.42, 0.24, 0.32, 0.32, 2.1, 1 },
			{ 0.46, 0.21, 0.25, 0.24, 2, 0.5 },
		}
		if w.far then
			ROWS = { ROWS[2], ROWS[4], ROWS[6], ROWS[8], ROWS[10] }
		end
		local rows = {}
		for i, r in ROWS do
			rows[i] = { r[1], r[2], r[3], r[4], X, 0, r[5] }
		end
		local last = #rows - 1
		local shoe = w.Loft.make(rows, {
			sides = if w.far then 10 else 24,
			crisp = 60,
			colour = function(row)
				return if row == last then c.skin else hide
			end,
			lift = function(degrees, i)
				local back = (1 - math.cos(math.rad(degrees))) / 2
				return ROWS[i][6] * 0.1 * back
			end,
		})
		local function sole(_: number, y: number, z: number): number
			return 0.145 + 0.03 * math.clamp((z + 0.4) / 0.6, 0, 1) - y
		end
		Cut.split(shoe, sole, Lay.tone(deep))
		if not w.far then
			Cut.line(shoe, sole, INK * 0.9, w.ink)
			-- Under it, seen in the flight: a cut stone in lines.
			local stone =
				Cut.poly({ { -0.13, 0.02 }, { 0, -0.15 }, { 0.13, 0.02 }, { 0.075, 0.1 }, { -0.075, 0.1 } })
			local function under(x: number, y: number, z: number): number
				return if y > 0.03 then -0.3 else stone(x - X, -z - 0.2)
			end
			Lay.on(w, shoe, under, c.metal, INK * 0.8)
		end
		if not w.far then
			-- The edge of the shoe on her foot: p is the row.
			local sides = 24
			local p, none = {}, {}
			for i = 1, #shoe.x do
				p[i], none[i] = math.min(math.floor((i - 1) / sides) + 1, #rows), 0
			end
			shoe.p, shoe.q, shoe.h = p, none, table.clone(none)
			Cut.line(shoe, function(_, y, _, _, _, _, row): number
				return if row and y > 0.3 then (row - last - 0.12) * 0.1 else -1
			end, INK, w.ink)
		end
		w:Put(shoe, {
			name = "shoe",
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = Foot.bind(w),
			line = INK,
			far = true,
			tones = {
				tint = function(colour: number): number
					return if colour == c.skin then Cut.skin(colour) else Lay.tone(colour)
				end,
				drawn = function(x: number, y: number, z: number): number
					if y < 0.03 then
						return -1
					elseif sole(x, y, z) > 0 then
						return 0.05 - y
					end
					-- Its lower edge, the heel, the side away from the light.
					return math.max(0.2 - y, z - 0.12 - 0.25 * y, X - 0.215 - x - 0.1 * (y - 0.2))
				end,
			},
		})
		Gem.put(w, {
			square = true,
			wide = 0.155,
			up = 0.1,
			down = 0.1,
			deep = 0.06,
			spark = true,
			at = CFrame.new(X, 0.405, -0.475)
				* CFrame.Angles(0, math.pi, 0)
				* CFrame.Angles(math.rad(-48), 0, 0),
		}, {
			on = "leg",
			at = w.Figure.bind("righthip"):Inverse(),
			bind = Foot.bind(w),
			line = 0.028,
			far = true,
			name = "buckle",
		})
		w:Cover(
			Field.pair(Field.column({ { -0.1, 0.33, 0.66, 0.44, X }, { 0.5, 0.33, 0.6, 0.44, X } }, 0.01))
		)
		done()
	end,
}
