-- The tower of the Moon: every month the old moon is put on the pile, each in its cradle. 100 studs a pair.
local Stone = require(script.Parent.Parent.Stone)

-- An old moon, 78 across, its middle at the origin. The hares have polished one side; the other one is night.
local function old(mood: string, cap: boolean?)
	return {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local moon = Shape.ball(78, 6):Paint(0xFFF0C4)
			moon:Paint(0x7F88C4, function(x, y, z)
				return x * 0.7 - z * 0.9 + y * 0.25 > 16
			end)
			local pieces = make.Craft.moon(moon, {
				unit = 60,
				craters = 0,
				crater = 0.12,
				crystals = 0,
				veins = false,
				dust = false,
				seed = 6,
				facet = 14,
				fine = 0.3,
			})
			-- Its seas, where they do not get into its eyes.
			local body = pieces[1].shape
			local plain = body:Clone()
			for _, sea in
				{
					{ -22, 22, 11 },
					{ 12, 30, 7 },
					{ 30, 12, 6 },
					{ -31, -6, 6 },
					{ 8, -29, 10 },
					{ -14, -30, 6 },
					{ -2, 34, 4 },
				}
			do
				local x, y, size = sea[1], sea[2], sea[3]
				Stone.on(
					plain,
					Stone.disc(Shape, size * 1.24, size * 1.24, 0xFFFBEA, 10):Minor(),
					x,
					y,
					body,
					0.35
				)
				Stone.on(
					plain,
					Stone.disc(Shape, size, size, 0xD9BE8C, 10):Minor(),
					x + 0.3,
					y - 0.4,
					body,
					0.6
				)
			end
			local face = Stone.face(Shape, pieces[1].shape, 0, 2, 30, mood, { lift = 1, look = { 0, 0.4 } })
			if cap then
				-- A nightcap, and at its end a star that shines for those who go to bed.
				local hat = Shape.tube(
					{ { 0, 26, -4 }, { 0, 44, -4 }, { -10, 58, 0 }, { -28, 52, 6 }, { -34, 36, 8 } },
					function(t)
						return 27 * (1 - t) ^ 0.8 + 1.4
					end,
					{ sides = 12, smooth = 2, colour = 0x6C5BD6 }
				)
				hat:Split(function(x, y)
					return math.sin((y - x * 0.7) * 0.42)
				end, 0xF2EEFF)
				hat:Add(
					Shape.tube(
						Stone.ring(16, 28.5),
						4.4,
						{ closed = true, sides = 6, smooth = 1, colour = 0xFFFFFF }
					)
						:Turn(90, 0, 0),
					0,
					26,
					-4
				)
				pieces[1].shape:Add(hat:Shade({ fall = 0 }))
				local star = Shape.slab(
					Shape.Outline.star(5, 9, 5, 0.6),
					3,
					{ puff = 0.4, rings = 1, colour = Stone.GOLD }
				)
				return Stone.join(make, pieces, face, star:Move(-35, 28, 9))
			end
			return Stone.join(make, pieces, face)
		end,
	}
end

return {
	["moon/old_nap"] = old("nap"),
	["moon/old_wake"] = old("awake"),
	["moon/old_cap"] = old("nap", true),

	-- The cradle: a thin moon on its back, tips up, its inside lit. Its lowest point is at -46, the ball's middle at 0.
	["moon/cradle"] = {
		landmark = true,
		make = function(make)
			local Shape = make.Shape
			local bow = Stone.sickle(Shape, 50, 0.24, 0.86, 26, { colour = 0x8F98CE, steps = 14 })
				:Turn(0, 0, 90)
			-- Something to stand on, for the one below.
			bow:Add(
				Shape.lathe(
					{ { 0, 0 }, { 19, 0 }, { 22, -4 }, { 15, -9 }, { 0, -9 } },
					{ sides = 12, smooth = 1, colour = 0xC9A9F2 }
				),
				0,
				-46,
				0
			)
			local pieces = make.Craft.moon(bow, {
				unit = 60,
				craters = 3,
				crater = 0.09,
				crystals = 5,
				seed = 3,
				fine = 0.5,
				veins = false,
			})
			-- The row of lamps along its edge: one sees the whole tower at night.
			local light = Shape.new()
			for _, z in { -13.4, 13.4 } do
				for i = -4, 4 do
					local a = math.rad(-90 + i * 19)
					light:Add(
						Shape.ball(3.4, 1):Paint(if i % 2 == 0 then 0xFFE08A else 0x8FD0FF),
						math.cos(a) * 46,
						math.sin(a) * 46,
						z
					)
				end
			end
			return Stone.join(make, pieces, nil, light)
		end,
	},

	-- A rope ladder with somebody's washing, 60 long, hangs from the origin.
	["moon/ladder"] = function(make)
		local Shape = make.Shape
		local ladder = Shape.new()
		for _, side in { -1, 1 } do
			ladder:Add(
				Shape.tube({ { side * 2.4, 0, 0 }, { side * 2.6, -30, 1.5 }, { side * 2.2, -60, 0 } }, 0.34, {
					sides = 4,
					smooth = 2,
					colour = 0xF2DDB0,
				})
			)
		end
		for i = 1, 9 do
			ladder:Add(
				Shape.box(Vector3.new(5.6, 0.7, 0.9), { colour = 0xC98A5A }):Turn(0, 0, 5 * math.sin(i * 2)),
				0,
				-6 * i,
				1.4 * math.sin(i / 10 * math.pi)
			)
		end
		-- Ears need socks.
		for i, at in { { -2.2, -17, 0xFF8FB0 }, { 2, -32, 0x7CC4FF }, { -1.6, -47, 0xFFD75E } } do
			local sock = Shape.tube(
				{ { 0, 0, 0 }, { 0.2, -4, 0 }, { 0.6, -6, 0 }, { 2.6, -6.8, 0 } },
				1.05,
				{ sides = 6, smooth = 1, flat = 0.6, colour = at[3] }
			)
			sock:Split(function(_, y)
				return math.sin(y * 2.6 + i)
			end, 0xFFFFFF)
			ladder:Add(sock, at[1], at[2], 1.8)
		end
		return { make.Craft.piece(ladder:Shade(), "SmoothPlastic") }
	end,
}
