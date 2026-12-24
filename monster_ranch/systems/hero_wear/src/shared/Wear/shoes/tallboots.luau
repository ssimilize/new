--!native
--[[
	Tall Order: high boots of rubber for whoever stands in the bath water of a giant. A broad glint runs down the outside, seven soap
	bubbles are printed beside it, the sole has blocks as deep as a tyre and leaves paws behind.
	Places come from the shape sketch of the set (design/hero/anime/pawcorps.md).
]]
local Build = script.Parent.Parent.Parent.Build
local Foot = require(Build.Foot)
local Lay = require(Build.Lay)
local Paw = require(Build.Paw)
local Tint = require(game:GetService("ReplicatedStorage").Systems.HeroWings.Build.Tint)
local V = Vector3.new

local INK = 0.034
local X = 0.345
local abs, max, min, sqrt = math.abs, math.max, math.min, math.sqrt

return {
	id = "tallboots",
	slot = "shoes",
	name = "Tall Order",
	set = "pawcorps",
	tier = 2,
	channels = { "metal", "second", "glow", "accent" },
	make = function(w)
		local Field, Cut, Loft, mix, far = w.Field, w.Cut, w.Loft, w.Colour.mix, w.far
		local c = w.colours
		local rubber, done = Lay.night(w, mix(mix(c.metal, 0x6A3A22, 0.74), w.ink, 0.06))
		local cream = c.second
		local form = Field.column({
			{ 0.1, 0.235, 0.52, 0.29, X, 0, 2.3 },
			{ 0.2, 0.262, 0.565, 0.31, X, 0, 2.3 },
			{ 0.32, 0.262, 0.54, 0.31, X, 0, 2.25 },
			{ 0.41, 0.246, 0.42, 0.285, X, 0, 2.15 },
			{ 0.49, 0.225, 0.275, 0.26, X, 0, 2.05 },
			{ 0.6, 0.22, 0.238, 0.25, X },
			{ 0.76, 0.24, 0.252, 0.266, X },
			{ 0.9, 0.256, 0.27, 0.282, X },
		}, 0.06)
		local boot = w.Skin.over(
			form,
			{ X - 0.36, 0.04, -0.66, X + 0.36, 0.95, 0.4 },
			if far then 0.2 else 0.13,
			{ colour = rubber }
		)
		if not far then
			-- A cap at the toe, a welt above the sole, two creases where the ankle bends.
			local folds = Cut.strokes({
				{
					{ V(X - 0.17, 0.5, 0), V(X - 0.02, 0.455, 0), V(X + 0.13, 0.49, 0) },
					{ 0.003, 0.014, 0.003 },
					true,
				},
				{
					{ V(X - 0.1, 0.565, 0), V(X + 0.04, 0.53, 0), V(X + 0.17, 0.57, 0) },
					{ 0.003, 0.012, 0.003 },
					true,
				},
			})
			Cut.split(boot, function(x, y, z)
				local best = if z < -0.05 then folds(x, y, 0) else -0.3
				return max(best, if z < -0.2 then 0.008 - abs(z + 0.4 - 0.9 * (x - X) ^ 2) else -0.3)
			end, w.ink)
			-- The glint: one broad, one narrow.
			local light = mix(rubber, 0xFFE9C8, 0.5)
			Cut.split(boot, function(x, y, z)
				if x < X then
					return -0.3
				end
				local lean = z + 0.03 + 0.12 * (y - 0.6)
				local broad = min(0.032 - abs(lean), 0.155 - abs(y - 0.665))
				local thin = min(0.009 - abs(lean - 0.06), 0.1 - abs(y - 0.69))
				local toe =
					min(0.022 - abs(y - 0.4 - 0.5 * (z + 0.35) ^ 2 - 0.3 * (z + 0.35)), 0.07 - abs(z + 0.35))
				return max(broad, thin, toe)
			end, light)
			-- Seven bubbles.
			local BUBBLES = {
				{ -0.155, 0.76, 0.04 },
				{ -0.13, 0.62, 0.026 },
				{ 0.14, 0.7, 0.05 },
				{ 0.11, 0.55, 0.032 },
				{ 0.19, 0.42, 0.042 },
				{ 0.04, 0.38, 0.026 },
				{ -0.1, 0.27, 0.046 },
			}
			local ring = Tint.seen(c.glow, rubber, 0.3)
			Cut.split(boot, function(x, y, z)
				if x < X + 0.03 then
					return -0.3
				end
				local best = -0.3
				for _, one in BUBBLES do
					local dz, dy = z - one[1], y - one[2]
					local r = sqrt(dz * dz + dy * dy)
					best = max(
						best,
						0.0085 - abs(r - one[3]),
						one[3] * 0.24 - sqrt((dz + one[3] * 0.4) ^ 2 + (dy - one[3] * 0.4) ^ 2)
					)
				end
				return best
			end, ring)
		end
		local at = w.Figure.bind("righthip"):Inverse()
		local bind = Foot.bind(w, { ankle = 0.45 })
		w:Put(boot, {
			name = "boot",
			thin = if far then false else nil, -- thinned again its line would come through the cloth
			on = "leg",
			at = at,
			bind = bind,
			line = INK,
			far = true,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					return max(
						X - 0.16 - x,
						0.2 - y,
						y - 0.84,
						if z > -0.3 and y < 0.5 then 0.05 - abs(y - 0.45 - 0.1 * z) else -1
					)
				end,
			},
		})

		-- ── The sole, cut into blocks ──
		local MANY = 13
		local sole = Loft.make({
			{ 0, 0.21, 0.5, 0.28, X, 0, 2.3 },
			{ 0.014, 0.238, 0.545, 0.312, X, 0, 2.3 },
			{ 0.14, 0.262, 0.585, 0.335, X, 0, 2.3 },
			{ 0.162, 0.245, 0.56, 0.315, X, 0, 2.3 },
		}, { sides = if far then 9 else 18, crisp = 60, colour = cream })
		if not far then
			local gap = mix(mix(rubber, w.ink, 0.45), cream, 0.12)
			Cut.split(sole, function(x, y, z)
				if y < 0.006 then
					return -0.3
				end
				-- By the way along the edge, so that all blocks are of one size.
				local s = (
					if abs(z + 0.12) < 0.33 then z else z + math.sign(z + 0.12) * 0.6 * (0.26 - abs(x - X))
				)
					* MANY
					/ 1.5
				local off = abs(s - math.floor(s) - 0.5) / MANY * 1.5
				return min(0.02 - off, 0.092 - y)
			end, gap)
			Cut.split(sole, function(_, y)
				return 0.007 - abs(y - 0.118)
			end, mix(cream, w.ink, 0.45))
			-- Below: the print she leaves.
			local paw = Paw.print(0.42)
			local red = Tint.seen(c.accent, cream, 0.25)
			Cut.split(sole, function(x, y, z)
				return if y > 0.006 then -0.3 else paw(x - X, -(z + 0.12))
			end, red)
		end
		w:Put(sole, {
			name = "sole",
			on = "leg",
			at = at,
			bind = bind,
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return if y < 0.006 then -1 else X - 0.2 - x
				end,
			},
		})

		-- ── The edge, rolled over ──
		local roll = Loft.make(
			if far
				then {
					{ 0.85, 0.27, 0.285, 0.297, X },
					{ 0.965, 0.285, 0.3, 0.312, X },
					{ 0.985, 0.2, 0.22, 0.225, X },
				}
				else {
					{ 0.846, 0.25, 0.265, 0.277, X },
					{ 0.858, 0.284, 0.3, 0.312, X },
					{ 0.915, 0.294, 0.31, 0.322, X },
					{ 0.965, 0.28, 0.296, 0.308, X },
					{ 0.982, 0.235, 0.25, 0.262, X },
					{ 0.95, 0.19, 0.2, 0.212, X },
				},
			{
				sides = if far then 8 else 14,
				bottom = false,
				top = false,
				crisp = 70,
				colour = if far then cream else { cream, cream, cream, cream, Lay.tone(Lay.tone(cream)) },
			}
		)
		w:Put(roll, {
			name = "roll",
			on = "leg",
			at = at,
			bind = bind,
			line = INK,
			far = true,
			thin = false,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number): number
					return max(0.878 - y, X - 0.17 - x)
				end,
			},
		})
		w:Cover(Field.pair(Field.grow(form, 0.06)))
		w:Cover(Field.pair(Field.box(X, 0.05, -0.1, 0.3, 0.14, 0.62, 0.02)))
		done()
	end,
}
