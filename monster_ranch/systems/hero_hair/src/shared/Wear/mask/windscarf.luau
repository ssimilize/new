--!native
-- A soft scarf over mouth and nose, wound once more around the neck.
local Build = script.Parent.Parent.Parent.Build
local Band = require(Build.Band)
local Painted = require(Build.Painted)
local Shell = require(Build.Shell)

return {
	id = "windscarf",
	slot = "mask",
	name = "Quiet Scarf",
	set = "paperwind",
	tier = 2,
	channels = { "main" },
	make = function(w)
		Painted(w)
		local c = w.colours
		local soft = Shell.soft
		-- Below the chin the cloth hangs down from it: the head and the neck as one smooth form.
		local function skin(turn: number, height: number): number
			local head = Band.head(w, turn, math.max(height, -0.72))
			local front = math.cos(math.rad(turn)) * 0.5 + 0.5
			local neck = 0.52 + 0.14 * front
			local t = soft((-0.62 - height) / 0.6)
			return head + (neck - head) * t
		end
		local crease = w.Colour.mix(c.main, 0x8E88B4, 0.62)
		local pale = w.Colour.mix(c.main, 0xA9A6CC, 0.38)
		local function put(name: string, folds: any, shades: any, shape: any)
			Shell.put(w, shape, {
				name = name,
				finish = "matt",
				colour = c.main,
				shapes = {
					{ field = Shell.folds(shades), colour = pale },
					{ field = Shell.folds(folds), colour = crease },
				},
				ink = 0.03,
				thin = if w.far then false else 0.4, -- or the chin comes through
				tones = if w.far then false else nil,
				shade = if w.far
					then nil
					else function(a, b, z)
						-- Below and on her left, as on everything she wears.
						return (-1.08 - 0.22 * a - b + 0.1 * math.sin(Shell.turn(a, z) * 0.06)) * 0.8
					end,
			})
		end
		-- Around the neck: a thick roll.
		put(
			"roll",
			{
				{ 64, -0.98, -10, -1.02, 0.012, -0.03 },
				{ -30, -1.0, -76, -0.95, 0.011, -0.02 },
				{ 120, -1.0, 176, -1.04, 0.012 },
			},
			{ { -20, -1.12, -84, -1.02, 0.04, -0.05 } },
			Band.make(w, {
				top = function(t)
					return -0.82 + 0.06 * math.sin(math.rad(t * 2 + 40))
				end,
				low = function(t)
					return -1.3 + 0.05 * math.sin(math.rad(t + 20))
				end,
				skin = function(t)
					return 0.46 + 0.12 * (math.cos(math.rad(t)) * 0.5 + 0.5)
				end,
				lift = 0.24,
				round = 0.5,
				rows = 5,
				step = 14,
				far = 2,
				colour = c.main,
			})
		)
		-- Over the nose: high in the middle, lower at the ears, high again behind.
		put(
			"scarf",
			{
				{ 72, -0.5, 6, -0.6, 0.013, -0.05 },
				{ 50, -0.68, -34, -0.74, 0.013, -0.04 },
				{ -78, -0.5, -26, -0.56, 0.013, -0.04 },
				{ 112, -0.56, 168, -0.64, 0.013, -0.03 },
				{ -168, -0.6, -112, -0.54, 0.012, -0.03 },
			},
			{
				{ 80, -0.58, -20, -0.66, 0.035, -0.04 },
				{ 10, -0.8, -84, -0.62, 0.05, -0.07 },
				{ 120, -0.7, 176, -0.76, 0.045, -0.03 },
				{ -176, -0.72, -104, -0.66, 0.045, -0.04 },
			},
			Band.make(w, {
				top = function(t)
					local a = math.abs(t)
					return -0.36 - 0.1 * soft(a / 60) + 0.02 * soft((a - 90) / 60)
				end,
				low = function(t)
					return -0.9 + 0.04 * math.sin(math.rad(t * 1.5 + 50))
				end,
				skin = skin,
				lift = function(t, s)
					local swell = 0.09 + 0.1 * math.sin(math.pi * math.min(s * 1.15, 1))
					-- Two folds that run around it.
					local fold = math.sin(s * 9.5 + math.rad(t) * 1.3) * 0.022
					return swell + fold
				end,
				round = 0.2,
				rows = 6,
				step = 12,
				far = 1.9,
				colour = c.main,
			})
		)
	end,
}
