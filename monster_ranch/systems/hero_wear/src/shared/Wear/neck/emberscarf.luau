--!native
--[[
	Still Warm: the scarf of her first ash wind. It has been in the fire and does not mind: its ends go on glowing and never get any shorter,
	in the cloth are cracks with light in them, and sparks rise out of it and go out above her shoulder.
]]
local Build = script.Parent.Parent.Parent.Build
local Scarf = require(Build.Scarf)
local Weather = require(Build.Weather)
local V = Vector3.new
local abs, sin, cos, rad, max, sqrt, noise =
	math.abs, math.sin, math.cos, math.rad, math.max, math.sqrt, math.noise

return {
	id = "emberscarf",
	slot = "neck",
	name = "Still Warm",
	tier = 4,
	channels = {},
	make = function(w)
		local coal, ash = 0x4A3338, 0x35242B
		local red, orange, bright = 0xE8452C, 0xFF9A3C, 0xFFE58A
		local s = Scarf.new(w, { stiff = 0.14, wind = 1.3 })
		-- A crack: where a slow noise goes through nought.
		local function crack(p: number, q: number, seed: number): number
			return abs(noise(p * 3.1, q * 3.1, seed) + 0.35 * noise(p * 8, q * 8, seed + 3)) * 0.26
		end
		s:Roll({
			cloth = { coal, ash },
			folds = false,
			paint = {
				{
					function(a, v, _, _, _, index)
						return 0.022 - crack(a * 0.012, v * 0.004 + 3, index * 5)
					end,
					red,
				},
				{
					function(a, v, _, _, _, index)
						return 0.0095 - crack(a * 0.012, v * 0.004 + 3, index * 5)
					end,
					0xFFB84D,
				},
			},
		})
		for n = 1, 2 do
			local wide = if n == 1 then 0.5 else 0.42
			-- How far the fire has come, at every height of the cloth.
			local function burnt(d: number): number
				return 0.07 * sin(d * 21 + n * 2) + 0.045 * sin(d * 47 + n)
			end
			local function hole(e: number, d: number): number
				return if n == 1
					then max(
						0.075 - sqrt((e - 0.78) ^ 2 + (d - 0.07) ^ 2 * 1.3),
						0.05 - sqrt((e - 1.22) ^ 2 + (d + 0.1) ^ 2)
					)
					else 0.06 - sqrt((e - 0.72) ^ 2 + (d + 0.04) ^ 2)
			end
			s:Tail(n, {
				cloth = coal,
				wide = wide,
				at = function(u, v)
					return -burnt((v - 0.5) * wide) * max(0, (u - 0.8) / 0.2), 0
				end,
				cells = if w.far then nil else { { 0, 0.14, 0.29, 0.44, 0.6, 0.74, 0.88, 1 }, 6 },
				folds = false,
				paint = {
					{
						function(e, d)
							return 0.018 - crack(e, d, n * 7) - max(0, 0.1 * (e - 1.4))
						end,
						red,
					},
					{
						function(e, d)
							return max(0.3 + burnt(d) * 0.6 - e, hole(e, d) + 0.055)
						end,
						red,
						true,
					},
					{
						function(e, d)
							return max(0.19 + burnt(d) * 0.8 - e, hole(e, d) + 0.03)
						end,
						orange,
						true,
					},
					{
						function(e, d)
							return max(0.085 + burnt(d) - e, hole(e, d))
						end,
						bright,
						true,
					},
				},
			})
		end
		s:Pin("ember")
		if w.far then
			return
		end
		local homes = {}
		for i = 1, 7 do
			local a = rad(100 + i * 26)
			homes[i] = V(sin(a) * 0.8, 2.9, -cos(a) * 0.8 + 0.1)
		end
		local bones = s:Motes(homes, function(i, state)
			local t = (state.time * (0.34 + 0.05 * (i % 3)) + i * 0.29) % 1
			-- (Out of the roll and up behind her; at the top they are gone: back into the roll.)
			local side = 0.2 * sin(t * 9 + i * 2)
			return CFrame.new(homes[i].X * 0.55 * t + side, t * (1.1 + 0.25 * (i % 2)), homes[i].Z * 0.7 * t)
				* CFrame.Angles(0, 0, t * 7 + i)
		end)
		for i, bone in bones do
			w:Put(
				w.Shape.new():Add(
					Weather.flat(w, Weather.star(4, 0.05 + 0.014 * (i % 3), 0.5), orange, bright, 0.05),
					CFrame.new(homes[i])
				),
				{
					name = "ember",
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
