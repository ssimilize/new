--!native
--[[
	One, Two, Four: the collar of a very cheap robot, tin and cream, with a key in the back that turns. Four windows count: one, two. Over
	the third there is a plaster, it rattles, and nobody says anything about it. Four.
	For whoever beats Nineteen-Ninety-Nine, who counts and leaves one out. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Foil = require(script.Parent.Parent.Parent.Build.Foil)
local Small = require(Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, clamp, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.clamp, math.sqrt

local ANGLES = { 45, 15, -15, -45 } -- from her right to her left: whoever stands before her reads them in order
local ROUND = 6 -- seconds for one count
local WHEN = { 0.5, 1.1, 1.7, 2.5 }
local KEY = V(0, 2.9, 0.72)

local function window(i: number): CFrame
	local a = rad(ANGLES[i])
	return CFrame.new(sin(a) * 0.66, 2.87, 0.03 - cos(a) * 0.6)
		* CFrame.Angles(0, -a, 0)
		* CFrame.Angles(rad(13), 0, 0)
end

-- The segments a cheap robot has for each number: { from x, y, to x, y } in halves of the number.
local LINES = {
	{ { 0, -1, 0, 1 }, { 0, 1, -0.55, 0.55 } },
	{
		{ -0.7, 1, 0.7, 1 },
		{ 0.7, 1, 0.7, 0 },
		{ 0.7, 0, -0.7, 0 },
		{ -0.7, 0, -0.7, -1 },
		{ -0.7, -1, 0.7, -1 },
	},
	{},
	{ { -0.7, 1, -0.7, 0 }, { -0.7, 0, 0.7, 0 }, { 0.7, 1, 0.7, -1 } },
}

return {
	id = "onetwofour",
	slot = "neck",
	name = "One, Two, Four",
	tier = 3,
	channels = {},
	make = function(w)
		local far, mix, Cut, Move = w.far, w.Colour.mix, w.Cut, w.Move
		local tin, cream, night, lamp, skin, pad, brass =
			0xB9C6DA, 0xFFF3DC, 0x2A2C5E, 0xFFE066, 0xF2A56B, 0xFFD9B0, 0xE9B44C
		local points, from = {}, {}
		for i = 1, 4 do
			points[i], from[i] = window(i).Position, 0
		end
		points[5], from[5] = KEY, 0
		points[6] = KEY + V(0, 0.1, 0)
		local chain = w:Chain({
			name = "count",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = function(i, s)
				local own, dt = s.own, s.dt
				local joy = s.event == "cheer" or s.event == "star" or s.event == "gift" or s.event == "use"
				local t = if joy and s.since < 4 then s.since else s.time % ROUND
				if i == 5 then
					-- The key: a quarter with every number, and the whole way back by itself.
					local quarter = 0
					for _, at in WHEN do
						quarter += if t > at - 0.1 and t < 5 then 90 else 0
					end
					local turn = Move.spring(own, "key", quarter, 12, 0.3, dt)
					return CFrame.Angles(0, 0, rad(turn))
				end
				local turn = window(i).Rotation
				if i == 3 then
					local much = clamp((t - WHEN[3]) * 8, 0, 1) * clamp((WHEN[3] + 0.6 - t) * 5, 0, 1)
					return turn
						* CFrame.new(0, 0, -0.03 * much * abs(sin(t * 38)))
						* CFrame.Angles(0, 0, rad(7 * much * sin(t * 51)))
						* turn:Inverse()
				end
				local shown = t > WHEN[i] and t < 5
				local roll = Move.spring(own, "r" .. i, if shown then 360 else 180, 16, 0.24, dt)
				return turn * CFrame.Angles(rad(roll), 0, 0) * turn:Inverse()
			end,
		})
		local function put(shape: any, name: string, bind: any, place: CFrame?, more: any?)
			local own = {
				name = name,
				bind = bind,
				home = "waist",
				far = true,
				line = 0.028,
				thin = false,
				finish = "satin",
				tones = { tint = Foil.tone },
			} :: any
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(if place then Small.move(w, shape, place) else shape, own)
		end

		-- ── The collar: pressed tin, a cream band round its lower edge, rivets ──
		local collar = w.Loft.make({
			{ 2.68, 0.66, 0.58, 0.66 },
			{ 2.7, 0.72, 0.64, 0.7 },
			{ 2.78, 0.72, 0.64, 0.69 },
			{ 2.8, 0.69, 0.61, 0.66 },
			{ 2.99, 0.56, 0.5, 0.56 },
			{ 3.03, 0.55, 0.49, 0.54 },
			{ 3.04, 0.46, 0.41, 0.46 },
		}, {
			sides = if far then 8 else 20,
			crisp = 50,
			bottom = false,
			top = false,
			colour = tin,
			-- (It sits on the shoulders: lower before and behind than over the arms.)
			lift = function(degrees, row)
				return if row > 4 then 0 else 0.05 * (1 - 2 * abs(cos(rad(degrees))))
			end,
		})
		Cut.split(collar, function(x, y, z)
			local a = abs(cos(math.atan2(x, z)))
			return 2.795 + 0.05 * (1 - 2 * a) - y
		end, cream)
		if not far then
			Cut.split(collar, function(x, y, z)
				local a = math.atan2(x, z)
				local k = ((a / rad(24)) % 1 - 0.5) * rad(24) * 0.7
				local low = 2.745 + 0.05 * (1 - 2 * abs(cos(a)))
				return 0.022 - sqrt(k * k + (y - low) ^ 2)
			end, mix(tin, night, 0.35))
			Cut.split(collar, function(x, y, z)
				-- The light on tin: two hard bands.
				local a = math.deg(math.atan2(x, z)) % 90
				return if y < 2.82 then -1 else min(0.05 - abs(a - 62) * 0.006, 2.98 - y)
			end, 0xF4F8FF)
		end
		put(collar, "collar", "body")

		-- ── Four windows, and in each a drum with its number ──
		for i = 1, 4 do
			local at = window(i)
			local frame = Small.plate(w, {
				{ -0.135, 0.15 },
				{ 0.135, 0.15 },
				{ 0.155, 0 },
				{ 0.135, -0.15 },
				{ -0.135, -0.15 },
				{ -0.155, 0 },
			}, { thick = 0.12, rings = if far then 1 else 2, middle = { 0, 0 }, colour = cream })
			put(frame, "frame", "body", at * CFrame.new(0, 0, 0.01), { line = 0.024 })
			if i == 3 then
				-- The plaster, stuck on askew.
				local strip = Small.plate(
					w,
					Small.smooth({
						{ -0.21, 0.055 },
						{ 0.21, 0.055 },
						{ 0.235, 0 },
						{ 0.21, -0.055 },
						{ -0.21, -0.055 },
						{ -0.235, 0 },
					}, 1),
					{ thick = 0.05, rings = 1, middle = { 0, 0 }, colour = skin }
				)
				if not far then
					Cut.split(strip, function(x)
						return 0.06 - abs(x)
					end, pad)
					Cut.split(strip, function(x, y)
						return if abs(x) < 0.09
							then -1
							else 0.009 - sqrt((abs(x) - 0.14) ^ 2 + (abs(y) - 0.02) ^ 2)
					end, mix(skin, night, 0.4))
				end
				put(
					strip,
					"plaster",
					w.Hair.pin(chain, 3),
					at * CFrame.new(0, 0, -0.075) * CFrame.Angles(0, 0, rad(-24)),
					{ line = 0.02, finish = "matt" }
				)
			elseif not far then
				local R = 0.115
				local drum = w.Loft.make(
					{ { -0.1, 0.02 }, { -0.095, R }, { 0.095, R }, { 0.1, 0.02 } },
					{ sides = 14, crisp = 60, colour = night }
				)
				-- (The lathe stands; it is laid along X: its Y becomes X.)
				Cut.split(drum, function(x, y, z)
					if z > -0.02 or abs(y) > 0.094 then
						return -1
					end
					local u, v = y, x
					local best = -1
					for _, l in LINES[i] do
						local ax, ay, bx, by = l[1] * 0.052, l[2] * 0.066, l[3] * 0.052, l[4] * 0.066
						local dx, dy = bx - ax, by - ay
						local k = clamp(((u - ax) * dx + (v - ay) * dy) / (dx * dx + dy * dy), 0, 1)
						best = max(best, 0.017 - sqrt((u - ax - dx * k) ^ 2 + (v - ay - dy * k) ^ 2))
					end
					return best
				end, lamp)
				put(
					drum,
					"drum",
					w.Hair.pin(chain, i),
					at * CFrame.new(0, 0, 0) * CFrame.Angles(0, 0, rad(-90)) * CFrame.Angles(0, 0, 0),
					{ line = 0.016, tones = false }
				)
			end
		end

		-- ── The key in her back ──
		put(
			w.Loft.make({ { -0.12, 0.05 }, { 0.06, 0.045 }, { 0.09, 0.07 }, { 0.14, 0.06 } }, {
				sides = if far then 4 else 7,
				crisp = 60,
				colour = brass,
			}),
			"shaft",
			w.Hair.pin(chain, 5),
			CFrame.new(KEY) * CFrame.Angles(rad(90), 0, 0),
			{ line = 0.022 }
		)
		for side = -1, 1, 2 do
			local ear = Small.plate(
				w,
				Small.smooth({
					{ 0.03, 0.05 },
					{ 0.2, 0.17 },
					{ 0.38, 0.13 },
					{ 0.42, 0 },
					{ 0.38, -0.13 },
					{ 0.2, -0.17 },
					{ 0.03, -0.05 },
				}, 1),
				{ thick = 0.09, rings = 2, middle = { 0.26, 0 }, colour = brass }
			)
			Cut.split(ear, function(x, y)
				return 0.062 - sqrt((x - 0.27) ^ 2 + y * y)
			end, night)
			put(
				ear,
				"key",
				w.Hair.pin(chain, 5),
				CFrame.new(KEY + V(0, 0, 0.1)) * CFrame.Angles(0, 0, if side > 0 then 0 else math.pi),
				{ line = 0.026 }
			)
		end
	end,
}
