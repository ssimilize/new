--!native
--[[
	Local Showers: a rain cape, and that is meant word for word. Round her shoulders lies a small rain cloud that has fallen asleep there,
	and what hangs down her back is its rain: threads of water before a thin skin of it. It rains on nobody but her, and she stays dry.
	For ten thanks from others for a weather she has made (content/Wardrobe, kind "sky").
]]
local Build = script.Parent.Parent.Parent.Build
local Cape = require(Build.Cape)
local Sweep = require(Build.Sweep)
local V = Vector3.new
local rad, sin, cos, abs, max, sqrt = math.rad, math.sin, math.cos, math.abs, math.max, math.sqrt

return {
	id = "raincape",
	slot = "cape",
	name = "Local Showers",
	tier = 4,
	channels = {},
	make = function(w)
		local far, F = w.far, w.Field
		local grey, shade, pale = 0xD5DDF2, 0x9FAEDB, 0xFFFFFF
		local water, deep, light = 0x7CC6FF, 0x3F8CF0, 0xE4F6FF
		local ink = 0x3A3D66

		-- ── The rain ──
		local _, place, bind = Cape.put(w, {
			long = 1.95,
			top = 2.92,
			wide = 1.02,
			deep = 0.92,
			round = 84,
			folds = 4,
			fold = 0.05,
			strands = 5,
			bones = 3,
			cells = { 16, 4 },
			hem = function(u)
				return 0.09 * sin(u * 13) + 0.06 * sin(u * 29 + 1)
			end,
			outer = water,
			finish = "clear",
			line = false,
			thick = 0.02,
			shade = false,
			fly = { lift = 16, curl = 9, spread = 14, ripple = 8 },
		})
		local many = if far then 9 else 19
		for i = 0, many - 1 do
			local u = (i / (many - 1) * 2 - 1) * 0.96
			-- Each its own length, in no order.
			local dice = abs(sin(i * 78.233) * 43758.5453) % 1
			local low = 0.62 + 0.44 * dice
			local path = {}
			for k = 0, 3 do
				path[k + 1] = place(u, 0.03 + (low - 0.03) * k / 3, 0.03)
			end
			local thick = (if far then 0.05 else 0.021) + 0.012 * (i % 3)
			w:Put(
				Sweep.make({
					path = path,
					wide = { 0.006, thick * 0.6, thick, thick * 1.5, 0.004 },
					sides = 3,
					rings = if far then 2 else 4,
					ends = { 0, 0 },
					colour = if i % 3 == 0 then light elseif i % 3 == 1 then deep else 0xB5E2FF,
				}),
				{
					name = "rain",
					finish = "matt",
					bind = bind,
					far = true,
					line = false,
					tones = false,
					thin = false,
				}
			)
		end

		-- ── The cloud: from collar bone to collar bone, thickest behind her neck ──
		local eggs = {}
		for i, one in
			{
				-- degrees round her (0 = behind), how large, how much higher
				{ 0, 0.27, 0.04 },
				{ 34, 0.23, 0 },
				{ -36, 0.24, 0.01 },
				{ 68, 0.21, -0.03 },
				{ -70, 0.2, -0.02 },
				{ 102, 0.18, -0.05 },
				{ -103, 0.19, -0.05 },
				{ 134, 0.14, -0.1 },
				{ -134, 0.13, -0.1 },
			}
		do
			local a = rad(one[1])
			local r = one[2]
			eggs[i] = F.egg(sin(a) * 0.61, 2.93 + one[3], 0.04 + cos(a) * 0.5, r * 1.08, r * 0.86, r)
		end
		local cloud = w.Skin.over(
			F.join(0.05, table.unpack(eggs)),
			{ -0.98, 2.6, -0.62, 0.98, 3.3, 0.92 },
			if far then 0.26 else 0.15,
			{ colour = grey }
		)
		local before = w.ink
		w.ink = ink
		if not far then
			-- Lighter bumps above, its rain already dark below.
			w.Cut.split(cloud, function(x, y, z)
				return y - 2.99 - 0.05 * sin(x * 13) - 0.04 * sin(z * 11)
			end, pale)
			w.Cut.split(cloud, function(x, y, z)
				return 2.8 + 0.03 * sin(x * 15 + 1) + 0.02 * sin(z * 17) - y
			end, shade)
			-- It sleeps: two lids, a small mouth, rosy.
			w.Cut.split(cloud, function(x, y, z)
				if z < 0.4 then
					return -1
				end
				local e = abs(x) - 0.13
				local lid = 0.0125 - abs(y - 2.95 - 6 * e * e + 0.0)
				local mouth = 0.011 - abs(sqrt(x * x + (y - 2.905) ^ 2) - 0.028)
				return max(if abs(e) < 0.055 then lid else -1, if y < 2.905 then mouth else -1)
			end, ink)
			w.Cut.split(cloud, function(x, y, z)
				return if z < 0.4 then -1 else 0.036 - sqrt((abs(x) - 0.225) ^ 2 + ((y - 2.91) * 1.5) ^ 2)
			end, 0xFFA9C4)
		end
		w:Put(cloud, {
			name = "cloud",
			bind = "body",
			home = "waist",
			far = true,
			line = 0.034,
			thin = false,
			tones = false,
		})
		w.ink = before
		if far then
			return
		end

		-- ── Drops on their way ──
		local homes = {}
		for i = 1, 6 do
			local p = place(-0.85 + 1.7 * (i - 1) / 5, 0.1, 0.12)
			homes[i] = p
		end
		local points = table.clone(homes)
		table.insert(points, homes[6] + V(0, 0.1, 0))
		local chain = w:Chain({
			name = "drops",
			kind = "own",
			above = "waist",
			points = points,
			from = { 0, 0, 0, 0, 0, 0, 0 },
			move = function(i, s)
				if i > 6 then
					return CFrame.identity
				end
				-- They fall quicker and quicker; what is down begins again in the cloud.
				local t = (s.time * (0.85 + 0.11 * (i % 3)) + i * 0.37) % 1
				return CFrame.new(0, 0.12 - 2.35 * t * t, 0.32 * t)
			end,
		})
		for i, home in homes do
			local drop = w.Loft.make({ { -0.05, 0.012 }, { -0.03, 0.04 }, { 0.02, 0.03 }, { 0.1, 0.003 } }, {
				sides = 5,
				crisp = 100,
				colour = { light, water, deep },
			})
			w:Put(w.Shape.new():Add(drop, CFrame.new(home)), {
				name = "drop",
				bind = w.Hair.pin(chain, i),
				home = "waist",
				finish = "glow",
				line = false,
				tones = false,
				thin = false,
			})
		end
	end,
}
