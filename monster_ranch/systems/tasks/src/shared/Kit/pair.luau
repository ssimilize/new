-- Two at once: the cushion in Plush Hills whose zip is stuck, and the tray in Jelly Lagoon on which a pudding slides about.
local GOLD, LINEN, LINING = 0xFFC93C, 0x8FB8F2, 0xFF9DB8
local LONG = 46

return {
	-- One lip of the cushion: 46 long along x, its edge with the teeth at z = 0, 16 deep to +z, 7 high. The other one is turned round.
	["plush/task_ziplip"] = function(make)
		local Shape = make.Shape
		local lip = Shape.ball(Vector3.new(LONG, 15, 19), 2, 3.4):Paint(LINEN):Move(0, 0, 9.5):Flat(-2)
		local pieces = make.Craft.plush(lip, { unit = 26, fine = 0.6, stitch = 0.05 })
		local rim = Shape.box(Vector3.new(LONG * 0.8, 1.3, 1.6), { colour = LINING }):Move(0, 6.4, 1.6)
		for n = -7, 7 do
			rim:Add(Shape.box(Vector3.new(1.3, 1.5, 1.8), { colour = GOLD }), n * 2.5 + 0.6, 6.7, 0.5)
		end
		return make.Craft.pieces(pieces, { make.Craft.piece(rim, "SmoothPlastic") })
	end,
	-- What one sees when it opens: warm light and small stars, 40 long, lying at 0.
	["plush/task_ziplight"] = function(make)
		local Shape = make.Shape
		local bed = Shape.box(Vector3.new(40, 0.6, 14), { colour = 0xFFE08A })
		return { make.Craft.piece(bed, "Neon") }
	end,
	-- The slider, over the teeth: 7 long, its ring to +x.
	["plush/task_slider"] = function(make)
		local Shape = make.Shape
		local slider = Shape.ball(Vector3.new(7, 3, 6), 2, 3.4):Paint(GOLD)
		slider:Add(Shape.box(Vector3.new(3.4, 1.8, 1.4), { colour = 0xE59A1F }), 0, 1.7, 0)
		slider:Add(
			Shape.tube(
				{ { 0, 0, 1.6 }, { 2.4, 0, 1.6 }, { 3, 0, 0 }, { 2.4, 0, -1.6 }, { 0, 0, -1.6 } },
				0.5,
				{
					sides = 6,
					smooth = 2,
					colour = 0xE59A1F,
				}
			),
			2.6,
			1.8,
			0
		)
		return make.Craft.toon(slider, { unit = 5, line = 0.16, strokes = 0, shade = 0.2 })
	end,
	-- The knot of thread that bit into the teeth, 4 wide.
	["plush/task_knot"] = function(make)
		local Shape = make.Shape
		local knot = Shape.new()
		for n = 0, 2 do
			local ring = {}
			for i = 0, 7 do
				local a = i * math.pi / 4
				ring[i + 1] = { math.cos(a) * 1.7, math.sin(a) * 1.3, math.sin(a * 2 + n) * 0.6 }
			end
			knot:Add(
				Shape.tube(ring, 0.42, { closed = true, sides = 5, colour = 0xE8476A })
					:Turn(20 * n, 60 * n, 35 * n)
			)
		end
		return { make.Craft.piece(knot, "Fabric") }
	end,

	-- 66 long along x, its top at 1: two broad handles, and in the middle a dish with a rim. It turns on task_ball.
	["jelly/task_tray"] = function(make)
		local Shape = make.Shape
		local tray = Shape.box(Vector3.new(66, 1.4, 11), { colour = 0xFFF1FA }):Move(0, 0.3, 0)
		tray:Split(function(x)
			return math.abs(x) - 15
		end, 0xFF8CC6)
		tray:Add(Shape.lathe({ { 0, -0.6 }, { 13, -0.4 }, { 15, 1.6 }, { 14, 1.7 }, { 12.4, 1 }, { 0, 1 } }, {
			sides = 24,
			smooth = 1,
			colour = 0xFFF1FA,
		}))
		return make.Craft.toon(tray, { unit = 9, line = 0.2, strokes = 0, shade = 0.18 })
	end,
	-- A gumdrop, 6 high; the tray lies on its top.
	["jelly/task_ball"] = function(make)
		local Shape = make.Shape
		local drop = Shape.lathe({ { 0, -2 }, { 6, -2 }, { 6.4, 0.4 }, { 5.4, 3.6 }, { 3, 5.6 }, { 0, 6 } }, {
			sides = 16,
			smooth = 2,
			colour = 0x7CE0C3,
		})
		return make.Craft.jelly(drop, { unit = 9, bubbles = 5, gloss = 1 })
	end,
	-- The pudding, 9 high, straight out of its mould: ten flutes, a cherry, a face to +z.
	["jelly/task_wobbler"] = function(make)
		local Shape = make.Shape
		local body = Shape.lathe(
			{ { 0, 0 }, { 5.6, 0 }, { 5.9, 0.8 }, { 5, 4 }, { 3.6, 6.4 }, { 2.4, 7 }, { 0, 6.7 } },
			{
				sides = 30,
				smooth = 1,
				colour = 0xFF5FA2,
				wave = function(a, t)
					return 1 + 0.07 * math.sin(a * 10) * math.sin(math.min(1, t * 1.6) * math.pi)
				end,
			}
		)
		local pieces = make.Craft.jelly(body, { unit = 9, bubbles = 6, gloss = 1 })
		local face = Shape.new()
		for _, side in { -1, 1 } do
			face:Add(Shape.ball(Vector3.new(1.5, 1.9, 0.8), 2):Paint(0x2E1A36), side * 1.7, 3.5, 5)
			face:Add(Shape.ball(0.55, 1):Paint(0xFFFFFF), side * 1.7 - 0.3, 4, 5.4)
			face:Add(Shape.ball(Vector3.new(1.3, 0.8, 0.5), 1):Paint(0xFFB3D2), side * 3.1, 2.4, 4.6)
		end
		face:Add(Shape.ball(Vector3.new(1.1, 0.8, 0.5), 1):Paint(0x7A1E45), 0, 2.4, 5.3)
		face:Add(Shape.ball(2.6, 2):Paint(0xE02B45), 0, 7.6, 0)
		return make.Craft.pieces(pieces, { make.Craft.piece(face, "SmoothPlastic") })
	end,
}
