--!native
--[[
	Much Too Small: two tiny wings of yellow down. They cannot carry anybody and nobody has told them: standing they rest and now
	and then flutter with joy, in the flight they beat three times where others beat once.
]]
local Build = script.Parent.Parent.Parent.Build
local Tint = require(Build.Tint)

local V = Vector3.new

-- The wing in its own plane: x from her back to the tip, y up, z what is thick.
local LOBES = {
	{ { 0.17, -0.03 }, { 0.6, 0 }, 0.27, 0.26 }, -- the ball of down
	{ { 0.5, 0 }, { 0.99, 0 }, 0.21, 0.155 }, -- the longest feather
	{ { 0.35, 0.13 }, { 0.78, 0.22 }, 0.16, 0.1 }, -- one above it, four little ones below
	{ { 0.62, -0.1 }, { 0.87, -0.2 }, 0.12, 0.08 },
	{ { 0.45, -0.14 }, { 0.65, -0.29 }, 0.12, 0.075 },
	{ { 0.3, -0.15 }, { 0.42, -0.31 }, 0.12, 0.075 },
	{ { 0.15, -0.13 }, { 0.2, -0.28 }, 0.12, 0.07 },
}
local ROOT = V(0.17, 2.7, 0.44)
local OUT = V(0.83, 0, 0.56).Unit
local PLACE = CFrame.fromMatrix(ROOT, OUT, Vector3.yAxis, OUT:Cross(Vector3.yAxis))

return {
	id = "toosmall",
	slot = "wings",
	name = "Much Too Small",
	set = "hatched",
	tier = 3,
	channels = { "second", "tip" },
	make = function(w)
		local Field, Move = w.Field, w.Move
		local down = w.colours.second
		Tint.paint(w)
		local forms = {}
		for n, one in LOBES do
			local a, b = one[1], one[2]
			forms[n] = Field.put(
				Field.rod({ a[1], a[2], 0 }, { b[1], b[2], 0 }, one[3], one[4], { 0, 0, 1, 0.8 }),
				PLACE
			)
		end
		local form = Field.join(0.016, table.unpack(forms))
		local shape = w.Skin.over(
			form,
			{ 0.0, 2.2, 0.2, 1.3, 3.2, 1.4 },
			if w.far then 0.14 else 0.073,
			{ colour = down }
		)
		local face = PLACE:Inverse()
		if not w.far then
			-- Between the feathers a short line runs in from the edge.
			local LINES = {
				{ { 0.95, 0.14 }, { 0.66, 0.1 } },
				{ { 1.02, -0.14 }, { 0.76, -0.08 } },
				{ { 0.77, -0.28 }, { 0.62, -0.14 } },
				{ { 0.54, -0.36 }, { 0.44, -0.19 } },
				{ { 0.31, -0.35 }, { 0.27, -0.21 } },
			}
			w.Cut.split(shape, function(x, y, z)
				local p = face * V(x, y, z)
				if math.abs(p.Z) < 0.07 then
					return -0.1 -- (not over the tip)
				end
				local best = -0.1
				for _, one in LINES do
					local a, b = one[1], one[2]
					local dx, dy = b[1] - a[1], b[2] - a[2]
					local t = math.clamp(((p.X - a[1]) * dx + (p.Y - a[2]) * dy) / (dx * dx + dy * dy), 0, 1)
					best = math.max(
						best,
						0.015 * (1 - 0.7 * t)
							- math.sqrt((p.X - a[1] - dx * t) ^ 2 + (p.Y - a[2] - dy * t) ^ 2)
					)
				end
				return best
			end, w.ink)
		end
		local chains = {}
		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			chains[side] = w:Chain({
				name = "chick",
				kind = "own",
				side = side,
				above = "waist",
				points = { ROOT * flip, (ROOT + OUT * 0.5) * flip, (ROOT + OUT * 1.12) * flip },
				from = { 0, 1 },
				move = function(i: number, s: any): CFrame
					local own, t, flat, dt = s.own, s.time, s.flat, s.dt
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
					-- Standing: now and then a flutter, first one wing, then both.
					local turn = t % 5.6
					local joy = if turn < 1.1
						then math.sin(turn * 34 - (i - 1) * 0.9) * math.sin(turn / 1.1 * math.pi)
						else 0
					local walk = math.clamp(s.speed / 8, 0, 1) * (1 - flat)
					local calm = math.sin(t * 1.9 - i * 0.8) * 3
					local step = math.sin(t * 11 - i * 0.9) * 14 * walk
					local row = math.sin(s.phase * 3 - (i - 1) * 0.9)
						* (30 - 8 * (i - 1))
						* flat
						* (1 - 0.7 * dive)
					local drop = Move.spring(own, i, math.clamp(s.jolt.Y * 0.1, -22, 22), 12, 0.2, dt)
					local up = (calm + 24 * joy) * (1 - flat) + step + row - drop
					if i == 1 then
						-- In a dive they are blown back, and hold on.
						return Move.turn(0, side * -28 * dive, side * (up - 6 * flat))
					end
					return Move.turn(0, side * -14 * dive, side * up * 0.7)
				end,
			})
		end
		local soft = w.Bind.soft
		w:Put(shape, {
			name = "down",
			pair = true,
			finish = "matt",
			far = true,
			line = 0.034,
			bind = function(x, y, z, out)
				local side = if x < 0 then -1 else 1
				local p = face * V(x * side, y, z)
				local share = soft(0.34, 0.68, p.X)
				local bones = chains[side].bones
				out[1], out[2], out[3], out[4] = bones[1], 1 - share, bones[2], share
				return 2
			end,
			tones = {
				tint = function(colour: number): number
					return w.Colour.mix(colour, w.colours.tip or w.colours.accent, 0.55)
				end,
				drawn = function(x: number, y: number, z: number): number
					local p = face * V(math.abs(x), y, z)
					-- A shade in soft bows along the lower edge of each lobe.
					local bow = 0.035 * math.abs(math.sin(p.X * 9))
					return -0.17 - 0.05 * p.X + bow - p.Y
				end,
			},
		})
	end,
}
