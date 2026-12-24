--!native
--[[
	Oh, Crumbs: the full moon on her back, half day and half night, and somebody has dropped it: it is in four pieces, and out of one of
	them a bite is missing. At rest the pieces fit together, with a gap that breathes; when she lands they jump apart and find their way
	back. In the air they are two pairs of wings, golden where they broke, and the crumbs fly between them.
	Page: design/hero/lands/moon.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Lunar = require(Systems.HeroWear.Build.Lunar)
local Slab = require(Systems.HeroHair.Build.Small)
local Small = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, abs, sqrt, clamp, max = math.rad, math.sin, math.abs, math.sqrt, math.clamp, math.max

local R = 1.24
-- Its middle; it leans back a little, so that her hair has room.
local SET = CFrame.new(0, 2.36, 0.94) * CFrame.Angles(rad(9), 0, rad(-7))
local THICK = 0.2

-- Where it broke: across, for every height. Down the middle, and once more through each half.
local function crack(y: number): number
	return 0.075 * sin(y * 5.2 + 0.7) + 0.045 * sin(y * 11 + 2)
end
local function split(y: number, side: number): number
	return 0.66 + 0.1 * sin(y * 4.1 + side) + 0.05 * sin(y * 9.7 + side * 2)
end
-- The bite: at the top of her left half, three teeth.
local BITE = { { -0.62, 1.2, 0.25 }, { -0.86, 1.0, 0.22 }, { -0.4, 1.3, 0.2 } }
local function eaten(x: number, y: number): boolean
	for _, one in BITE do
		if (x - one[1]) ^ 2 + (y - one[2]) ^ 2 < one[3] * one[3] then
			return true
		end
	end
	return false
end

-- One piece as an outline in the plane of the moon: the inner or the outer part of one half.
local function outline(side: number, outer: boolean, coarse: boolean): any
	local out = {}
	local function rim(y: number): number
		return sqrt(max(R * R - y * y, 0))
	end
	local steps = if coarse then 4 else 9
	local gap = 0.014
	-- Up along its inner edge, down along its outer one.
	local high
	if outer then
		-- Where the crack meets the rim.
		high = 1.24
		for _ = 1, 12 do
			high = rim(split(high, side)) * 0.5 + high * 0.5
		end
	else
		high = R - 0.02
	end
	for i = 0, steps do
		local y = -high + 2 * high * i / steps
		local x = if outer then split(y, side) + gap else crack(y) * side + gap
		table.insert(out, { math.min(x, rim(y) - 0.005) * side, y, true })
	end
	for i = 1, steps - 1 do
		local y
		if outer then
			-- (Even steps along the round.)
			local a = math.asin(clamp(high / R, -1, 1)) * (1 - 2 * i / steps)
			y = R * sin(a)
			table.insert(out, { rim(y) * side, y, true })
		else
			y = high - 2 * high * i / steps
			table.insert(out, { math.min(split(y, side) - gap, rim(y)) * side, y, true })
		end
	end
	-- The bite is taken along the way from the middle of the piece.
	local mx, my = 0, 0
	for _, p in out do
		mx, my = mx + p[1] / #out, my + p[2] / #out
	end
	if side < 0 then
		for _, p in out do
			for _ = 1, 24 do
				if not eaten(p[1], p[2]) then
					break
				end
				p[1], p[2] = p[1] + (mx - p[1]) * 0.06, p[2] + (my - p[2]) * 0.06
			end
		end
	end
	return out, mx, my
end

return {
	id = "ohcrumbs",
	slot = "wings",
	name = "Oh, Crumbs",
	set = "fallsup",
	tier = 5,
	channels = { "main", "second", "accent", "glow" },
	make = function(w)
		local Move, far = w.Move, w.far
		local k = Lunar.colours(w)
		local function at(x: number, y: number, z: number?): Vector3
			return SET * V(x, y, z or 0)
		end
		-- 1 the whole; her right side: 2 inner, 3 outer piece; her left: 4, 5; 6 and 7 the crumbs.
		local chain = w:Chain({
			name = "moon",
			kind = "own",
			above = "waist",
			points = {
				at(0, 0),
				at(0.06, 0),
				at(0.68, 0),
				at(-0.06, 0),
				at(-0.68, 0),
				at(0, 0.5),
				at(0, -0.5),
				at(0, 1),
			},
			from = { 0, 1, 2, 1, 4, 1, 1, 1 },
			move = function(i, s)
				local own, dt, flat, t = s.own, s.dt, s.flat, s.time
				local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
				local much = s.beat / 24 * flat * (1 - dive)
				if i == 1 then
					local tilt = Move.spring(own, "tilt", clamp(-s.jolt.Z * 0.03, -5, 8), 8, 0.3, dt)
					local roll =
						Move.spring(own, "roll", clamp(s.jolt.X * 0.05 - s.turn * 0.03, -9, 9), 7, 0.25, dt)
					local up = Move.spring(own, "up", clamp(-s.jolt.Y * 0.003, -0.08, 0.2), 5, 0.24, dt)
					return CFrame.new(0, up + 0.025 * sin(t * 0.9), 0.08 * flat) * Move.turn(tilt, 0, roll)
				elseif i == 8 then
					return CFrame.identity
				elseif i >= 6 then
					-- The crumbs take their time, and in the air they whirl.
					local d = if i == 6 then 1 else -1
					local up = Move.spring(own, "c" .. i, clamp(-s.jolt.Y * 0.006, -0.12, 0.42), 4, 0.2, dt)
					own["r" .. i] = (own["r" .. i] or 0)
						+ (8 + 60 * flat + 160 * s.lift) * d * math.min(dt, 0.1)
					return CFrame.new(0, up + 0.05 * sin(t * 1.1 + i), 0.14 * flat + 0.03 * sin(t * 0.8 + i))
						* Move.turn(0, 0, own["r" .. i])
				end
				local side = if i <= 3 then 1 else -1
				local outer = i == 3 or i == 5
				-- She lies in the air: up and down is along her back (+Z).
				local stroke = Move.beat(s.phase - (if outer then 0.8 else 0)) * max(much, 0.18 * flat)
				-- When she lands they come apart, one after the other.
				local apart = Move.spring(
					own,
					"a" .. i,
					clamp(abs(s.jolt.Y) * 0.0035, 0, 0.3),
					if outer then 5 else 7,
					0.3,
					dt
				)
				local breath = 0.014 * (1 + sin(t * 1.4 + (if outer then 1.2 else 0)))
				local open = Move.spring(
					own,
					"o" .. i,
					(1 - 0.55 * dive) * flat + 0.22 * s.open * (1 - flat),
					8,
					0.45,
					dt
				)
				local x = (if outer then 0.13 else 0.3) * open + breath + apart * 0.6 + 0.2 * s.lift
				local y = Move.spring(
					own,
					"y" .. i,
					(if outer then 30 else 24) * stroke + dive * 34 - (if outer then 6 * flat else 0),
					13,
					0.3,
					dt
				)
				local z = (if outer then 5 else 7) * open
					- 16 * dive
					+ apart * 18 * (if outer then 1 else -0.5)
				return CFrame.new(x * side, 0.05 * open + apart * 0.2, 0) * Move.turn(0, -y * side, z * side)
			end,
		})
		local bones = {}
		for i = 1, 7 do
			bones[i] = w.Hair.pin(chain, i)
		end
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = {
				name = name,
				bind = bind,
				line = 0.036,
				thin = false,
				far = true,
				finish = "matt",
				tones = false,
			}
			for key, v in more or {} do
				(own :: any)[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The four pieces ──
		for index, side in { 1, -1 } do
			for part = 0, 1 do
				local line, mx, my = outline(side, part == 1, far)
				if side < 0 then
					-- (Round the same way as on the other side.)
					local back = {}
					for i = #line, 1, -1 do
						table.insert(back, line[i])
					end
					line = back
				end
				local piece = Slab.slab(w, line, {
					thick = THICK,
					rim = 0.07,
					side = k.crust,
					border = if side > 0 then k.day else k.night,
					face = if side > 0 then k.day else k.night,
					middle = { mx, my },
				})
				if not far then
					Lunar.on(w, piece, {
						side = side,
						size = 0.62,
						seed = 51,
						first = function(x, y, z, _, _, _, old)
							if old == k.crust then
								return Lunar.crust(w, x, y, z)
							end
							-- The great dark seas every moon has: two, and a small one.
							if side > 0 then
								local sea = max(
									0.3 - sqrt((x - 0.42) ^ 2 + ((y - 0.42) * 1.25) ^ 2),
									0.2 - sqrt((x - 0.72) ^ 2 + (y - 0.12) ^ 2),
									0.17 - sqrt((x - 0.3) ^ 2 + ((y + 0.5) * 0.8) ^ 2)
								) + 0.05 * math.noise(x * 4, y * 4, 2)
								if sea > 0 and math.noise(x * 3, y * 3, 8) > -0.28 then
									return if sea < 0.013 then k.deep else k.shade
								end
							else
								-- In the night somebody is at home: a few windows are lit.
								for _, one in
									{
										{ -0.34, 0.3 },
										{ -0.44, 0.3 },
										{ -0.39, 0.2 },
										{ -0.82, -0.36 },
										{ -0.92, -0.36 },
										{ -0.3, -0.62 },
									}
								do
									if max(abs(x - one[1]), abs(y - one[2])) < 0.031 then
										return k.gold
									end
								end
							end
							return nil
						end,
					})
				end
				put(Small.move(w, piece, SET), "piece", bones[(index - 1) * 2 + 2 + part])
			end
		end

		-- ── Crumbs in the gap, before the pieces and behind them ──
		if not far then
			for i, one in
				{
					-- across, up, back, how large, bone
					{ 0.16, 0.74, 0.24, 0.1, 6 },
					{ -0.2, 0.36, 0.22, 0.066, 6 },
					{ 0.05, 1.32, 0.05, 0.075, 6 },
					{ -0.68, 1.16, 0.06, 0.09, 6 },
					{ -0.95, 1.22, 0.02, 0.052, 6 },
					{ -0.12, -0.5, 0.24, 0.084, 7 },
					{ 0.24, -0.86, 0.2, 0.058, 7 },
					{ 0.06, -1.36, 0.04, 0.066, 7 },
				}
			do
				put(
					Small.move(
						w,
						Lunar.crumb(w, one[4], { seed = i * 1.7, side = if one[1] > 0 then 1 else -1 }),
						SET * CFrame.new(one[1], one[2], one[3]) * CFrame.Angles(i, i * 1.7, 0)
					),
					"crumb",
					bones[one[5]],
					{ line = 0.022 }
				)
			end
		end
	end,
}
