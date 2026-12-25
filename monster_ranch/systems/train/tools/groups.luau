-- What look.luau puts together. put(name, x, y, z, turn?, scale?, tilt?); eyes = { from, to, field of view }
local function train(put)
	put("train/engine", 0, 1.6, 0)
	put("train/funnel", 0, 18, 6.5)
	for _, z in { -10.5, -2.5, 5.5 } do
		put("train/axle", 0, 5.1, z)
	end
	put("train/rod", 0, 4.4, -2.5)
	for n, at in { 34, 63, 92 } do
		put("train/car_" .. n, 0, 1.6, -at)
		for side = -1, 1, 2 do
			put("train/axle", 0, 5.1, -at + side * 8)
		end
	end
	for n = -16, 6 do
		put("train/rail", 0, 1.6, n * 8)
	end
end

local function room(put)
	for n = 0, 1 do
		for side = -1, 1, 2 do
			put("train/in_wall", side * 11, 0, 11.5 + n * 23, if side < 0 then 0 else 180)
		end
		put("train/in_floor", 0, 0, 11.5 + n * 23)
		put("train/in_ceil", 0, 17, 11.5 + n * 23)
	end
	put("train/in_gate", 0, 0, 0)
	put("train/in_gate", 0, 0, 46)
	put("train/in_door", 0, 0, 46, 180)
	put("train/in_lamp", 0, 17, 14)
	put("train/in_lamp", 0, 17, 32)
	for side = -1, 1, 2 do
		put("train/in_sky", side * 80, 10, 23, if side < 0 then 0 else 180)
		put("train/in_hill", side * 40, 0, 0, if side < 0 then 0 else 180)
		put("train/in_hill", side * 40, 0, 60, if side < 0 then 0 else 180)
	end
end

local INSIDE = { { { 0, 11, 1 }, { 0, 5, 30 }, 72 }, { { 7, 7, 12 }, { -4, 4, 34 }, 72 } }

return {
	train = {
		put = train,
		eyes = {
			{ { 105, 40, 30 }, { 0, 12, -42 }, 58 },
			{ { 24, 12, 50 }, { 0, 14, 4 }, 48 },
			{ { 40, 26, -140 }, { 0, 11, -72 }, 46 },
			{ { 46, 6, 4 }, { 0, 13, -4 }, 50 },
		},
	},
	boards = {
		put = function(put)
			put("train/tunnel", 0, 0, 0)
			put("train/handcar", 34, 0, 20, 40, 2)
			put("train/leg", -40, 10, 10, 20)
			put("train/patch", 44, 8, 0)
			put("train/matchbox", -34, 0, 30, 30, 2)
		end,
		eyes = { { { 12, 16, 84 }, { 0, 18, 0 }, 50 }, { { -60, 22, 60 }, { -30, 3, 24 }, 36 } },
	},
	sleep = {
		floor = false,
		put = function(put)
			room(put)
			for n = 1, 4 do
				put(if n % 2 == 1 then "train/creak" else "train/ducks", 0, 0, 7 + 3.5 + (n - 1) * 9)
				put(
					"train/guard",
					if n % 2 == 1 then -7.6 else 7.6,
					5,
					11 + (n - 1) * 8,
					if n % 2 == 1 then 0 else 180
				)
			end
		end,
		eyes = INSIDE,
	},
	jars = {
		floor = false,
		put = function(put)
			room(put)
			for n = -1, 1 do
				put("train/stand", n * 6.6, 0, if n == 0 then 29 else 25)
				put("train/jar", n * 6.6, 0.6, if n == 0 then 29 else 25, 180, ({ 0.6, 1.15, 2 })[n + 2])
				put("train/hoop", n * 6.6, 8.5, if n == 0 then 29 else 25)
				put("train/in_eye", n * 3.4, 13, 44.6, 180)
			end
		end,
		eyes = INSIDE,
	},
	loot = {
		floor = false,
		put = function(put)
			room(put)
			for i, at in { { -7, 11 }, { 6, 14 }, { -2, 19 }, { 7.5, 24 }, { -7.5, 27 }, { 1.5, 32 } } do
				put(
					(if i % 2 == 0 then "train/small_" else "train/large_") .. (i + 1) // 2,
					at[1],
					0,
					at[2],
					180 + i * 20
				)
			end
			put("train/drawer", -6.5, 0, 40)
			put("train/trunk", 6, 0, 39.5)
		end,
		eyes = INSIDE,
	},
	engine = {
		floor = false,
		put = function(put)
			room(put)
			put("train/machine", 0, 0, 40, 180)
			put("train/lips", 0, 6.4, 33.4, 180, 1)
			put("train/tank", -8.4, 0, 26)
			put("train/tank", 8.4, 0, 26)
			put("train/stool", 7.6, 0, 18)
			put("train/lever", 5, 0, 16)
		end,
		eyes = INSIDE,
	},
	upside = {
		floor = false,
		put = function(put)
			for n = 0, 1 do
				for side = -1, 1, 2 do
					put("train/in_wall", side * 11, 17, 11.5 + n * 23, if side < 0 then 180 else 0, 1, 180)
				end
				put("train/in_floor", 0, 17, 11.5 + n * 23, 0, 1, 180)
				put("train/in_ceil", 0, 0, 11.5 + n * 23, 0, 1, 180)
			end
			put("train/in_gate", 0, 0, 46)
			put("train/in_door", 0, 9.5, 46, 0, 1, 180)
			put("train/table", 0, 17, 12)
			put("train/skylight", 0, 0, 22.4)
			put("train/table", 0, 17, 32.8)
			put("train/cake", 4, 17, 21)
		end,
		eyes = INSIDE,
	},
	kitchen = {
		floor = false,
		put = function(put)
			room(put)
			put("train/stove", -7.4, 0, 41, 180)
			put("train/rack", 0, 11.6, 44.4, 180)
			put("train/cup", -4, 6, 20)
			put("train/pan", 5, 6, 26)
			put("train/hoop", -4, 0.3, 20, 0, 0.8)
			put("train/hoop", 5, 0.3, 26, 0, 1.4)
		end,
		eyes = INSIDE,
	},
	stoker = {
		floor = false,
		put = function(put)
			room(put)
			put("train/coal", -8, 0, 40)
			put("train/coal", 8, 0, 38)
			put("train/stoker", 0, 0.6, 26, 180)
			put("train/fist", 5, 3, 24, 180)
			put("train/fist", -5, 3, 24, 180)
		end,
		eyes = { INSIDE[2], { { 4, 6, 11 }, { 0, 5, 26 }, 60 } },
	},
}
