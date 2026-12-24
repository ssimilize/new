--!native
--[[
	Loose Wire: the scarf of the first thunder she has wrung out of a cloud. Round her neck lies the thundercloud; what hangs out of it are
	two bolts, and sparks jump over from one place to another: they are never where one looks.
]]
local Build = script.Parent.Parent.Parent.Build
local Scarf = require(Build.Scarf)
local Weather = require(Build.Weather)
local V = Vector3.new
local sin, cos, floor, abs = math.sin, math.cos, math.floor, math.abs

-- Share of the way, how far beside it: slowly over to one side, and back in a jump.
local ZIG = {
	{
		{ 0, 0 },
		{ 0.22, 0.15 },
		{ 0.29, -0.13 },
		{ 0.5, 0.16 },
		{ 0.57, -0.14 },
		{ 0.76, 0.14 },
		{ 0.82, -0.1 },
		{ 1, 0.04 },
	},
	{ { 0, 0 }, { 0.3, -0.14 }, { 0.38, 0.13 }, { 0.66, -0.13 }, { 0.74, 0.12 }, { 1, 0 } },
}
local function zig(n: number, u: number): number
	local list = ZIG[n]
	for i = 2, #list do
		local p, q = list[i - 1], list[i]
		if u <= q[1] then
			return p[2] + (q[2] - p[2]) * (u - p[1]) / (q[1] - p[1])
		end
	end
	return 0
end

return {
	id = "thunderscarf",
	slot = "neck",
	name = "Loose Wire",
	tier = 4,
	channels = {},
	make = function(w)
		local s = Scarf.new(w, { stiff = 0.24, damp = 0.32, wind = 1.1 })
		s:Roll({
			cloth = { 0x5A5798, 0x3F3E78 },
			wave = function(degrees)
				return 0.05 * abs(sin(math.rad(degrees * 4.5)))
			end,
			paint = {
				{
					function(a, v, _, _, _, index)
						local t = (a / 26 + index * 0.4) % 1
						local up = if t < 0.72 then t / 0.72 else (1 - t) / 0.28
						return if index == 2 then -1 else 0.016 - abs(v - (up * 74 - 22)) * 0.0028 * 0.6
					end,
					0xFFE14D,
				},
			},
			crease = 0x2B2A58,
		})
		for n, list in ZIG do
			local us = {}
			for i, one in list do
				us[i] = one[1]
			end
			local wide = if n == 1 then 0.42 else 0.36
			s:Tail(n, {
				cloth = 0xFFE14D,
				deep = 0xF2B62C,
				wide = function(u)
					return wide * math.min(1, (1 - u) * 2.6 + 0.02)
				end,
				at = function(u)
					return 0, zig(n, u)
				end,
				cells = { us, 2 },
				folds = false,
				paint = {
					{
						function(_, d, u)
							return 0.05 * math.min(1, (1 - u) * 3) * wide / 0.4 - abs(d - zig(n, u))
						end,
						0xFFFDE6,
					},
				},
			})
		end
		s:Pin("thunder")
		if w.far then
			return
		end
		-- Where a spark may be; the next is somewhere else, and in between there is none.
		local places = {}
		for i = 0, 11 do
			local a = i * 2.4
			places[i + 1] = if i % 3 == 0
				then s.mid(1, 0.2 + i * 0.07) + V(0, 0.34 * (if i % 2 == 0 then 1 else -1), 0.08)
				else V(sin(a) * 0.95, 2.86 + 0.16 * sin(i * 5), -cos(a) * 0.9)
		end
		local home = V(0, 2.5, 0) -- (in her chest nobody sees it)
		local bones = s:Motes({ home, home, home, home }, function(i, state)
			local t = state.time * (5.2 + i * 0.7) + i * 3.1
			local k = floor(t)
			local dice = abs(sin(k * 12.9898 + i * 78.233) * 43758.5453) % 1
			if dice > 0.5 + 0.4 * math.min(1, (state.speed or 0) / 14) then
				return CFrame.identity
			end
			local place = places[floor(dice * 977) % #places + 1]
			return CFrame.new(place - home) * CFrame.Angles(0, 0, k * 1.3)
		end)
		for i, bone in bones do
			w:Put(
				w.Shape.new():Add(
					Weather.flat(w, Weather.star(4, 0.15 - 0.018 * i, 0.26), 0xA8F1FF, 0xFFFFFF, 0.05),
					CFrame.new(home)
				),
				{
					name = "spark",
					bind = bone,
					home = "waist",
					finish = "glow",
					line = false,
					tones = false,
					thin = false,
				}
			)
		end
	end,
}
