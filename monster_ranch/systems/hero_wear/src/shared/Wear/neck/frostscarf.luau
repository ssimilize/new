--!native
--[[
	Snow Day: the scarf of her first snow. The roll is freshly fallen and nobody has stepped on it; the ends are knitted ice with a flake as
	large as a hand, icicles for a fringe; and around her, only around her, it goes on snowing softly.
]]
local Build = script.Parent.Parent.Parent.Build
local Scarf = require(Build.Scarf)
local Weather = require(Build.Weather)
local V = Vector3.new
local sin, cos, abs, sqrt, max, min, atan2, rad =
	math.sin, math.cos, math.abs, math.sqrt, math.max, math.min, math.atan2, math.rad

-- A flake drawn with a pen: six arms with two barbs each. p, q from its middle, r = how large.
local function flake(p: number, q: number, r: number, pen: number): number
	local far = sqrt(p * p + q * q)
	if far > r then
		return -1
	end
	local a = (atan2(p, q) + math.pi / 6) % (math.pi / 3) - math.pi / 6
	local x, y = far * cos(a), abs(far * sin(a))
	local best = pen - y
	for _, at in { 0.42, 0.7 } do
		-- Barbs lean outwards.
		local bx = (x - r * at) - y * 0.6
		best = max(best, min(pen * 0.9 - abs(bx) * 0.86, r * 0.34 * (1.25 - at) - y))
	end
	return min(best, r - far)
end

return {
	id = "frostscarf",
	slot = "neck",
	name = "Snow Day",
	tier = 4,
	channels = {},
	make = function(w)
		local s = Scarf.new(w, { stiff = 0.18, damp = 0.45, heavy = 0.6, wind = 1 })
		local white, ice, blue = 0xFBFDFF, 0xA9DBFF, 0x5FA8EE
		s:Roll({
			cloth = white,
			deep = 0xBFD6F6,
			folds = false,
			wave = function(degrees, row, index)
				return 0.075 * abs(sin(rad(degrees * 4 + index * 25))) * (if row > 5 then 1.2 else 0.8)
			end,
			paint = {
				{
					-- Two or three glints, as on any snow.
					function(a, v)
						local p, q = ((a + 7 * sin(v)) % 48 - 24) * 0.0095, (v - 38) * 0.0028
						return 0.02 - abs(p) - abs(q)
					end,
					0x8FC4FF,
				},
			},
		})
		for n = 1, 2 do
			local wide = if n == 1 then 0.5 else 0.44
			s:Tail(n, {
				cloth = ice,
				deep = 0x7FBDF2,
				wide = wide,
				crease = blue,
				folds = false,
				paint = {
					{
						-- Ribs of the knitting: thin lines lengthwise.
						function(e, d)
							return if e < 0.62 then -1 else 0.0065 - abs((d + 0.035) % 0.07 - 0.035)
						end,
						0x84C1F5,
					},
					{
						function(e, d)
							return flake(e - 0.33, d, 0.185, 0.0125)
						end,
						white,
					},
					{
						function(e)
							return max(0.022 - abs(e - 0.6), 0.03 - abs(e - 0.045))
						end,
						white,
					},
					{
						function(e, d)
							local k = (e + 0.1) % 0.2 - 0.1
							return if e < 0.7
								then -1
								else 0.022 - sqrt(
									k * k + (d - (if (e // 0.2) % 2 == 0 then 0.09 else -0.09)) ^ 2
								)
						end,
						white,
					},
				},
			})
			-- Icicles, no two of one length.
			if not w.far then
				for i, long in if n == 1 then { 0.2, 0.34, 0.24, 0.4, 0.22 } else { 0.3, 0.2, 0.34, 0.22 } do
					local many = if n == 1 then 5 else 4
					local d = ((i - 0.5) / many - 0.5) * wide * 0.94
					local cone = w.Loft.make({ { -long, 0.004 }, { -long * 0.45, 0.03 }, { 0.02, 0.046 } }, {
						sides = 4,
						crisp = 40,
						colour = { white, 0xC4E6FF },
						bottom = false,
					})
					s:Put(cone, "icicle", n, 1, {
						turn = CFrame.new(0.01, d, 0) * CFrame.Angles(0, 0, rad(-90)),
						line = 0.02,
					})
				end
			end
		end
		s:Pin("frost")
		if w.far then
			return
		end
		local homes = {}
		for i = 1, 5 do
			local a = rad(70 + i * 37)
			homes[i] = V(sin(a) * 1.15, 3.2, -cos(a) * 1.05)
		end
		local bones = s:Motes(homes, function(i, state)
			local t = (state.time * 0.16 + i * 0.37) % 1
			return CFrame.new(
				0.16 * sin(state.time * 0.9 + i * 2),
				0.7 - 2.6 * t,
				0.12 * cos(state.time * 0.7 + i)
			) * CFrame.Angles(state.time * 0.5 + i, state.time * 0.8 + i, 0)
		end)
		for i, bone in bones do
			w:Put(
				w.Shape.new():Add(
					Weather.flat(w, Weather.star(6, 0.085 + 0.02 * (i % 3), 0.36), 0xCFE8FF, white, 0.03),
					CFrame.new(homes[i])
				),
				{
					name = "flake",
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
