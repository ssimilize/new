--!native
--[[
	Calm Blade: a wooden practice sword across the back of the belt, tied with two cords. It never leaves its cords; it only
	knocks against her when she lands.
]]
local Build = script.Parent.Parent.Parent.Build
local Near = require(Build.Near)
local Sweep = require(Build.Sweep)
local Tint = require(Build.Tint)

local V = Vector3.new

-- Its grip is at her left hip, the point looks out behind her right one.
local PATH = {
	V(1.42, 1.24, 1.16),
	V(0.86, 1.5, 0.98),
	V(0.1, 1.68, 0.8),
	V(-0.72, 1.66, 0.7),
	V(-1.36, 1.52, 0.56),
}

return {
	id = "woodsword",
	slot = "pack",
	name = "Calm Blade",
	set = "lanternmoth",
	tier = 2,
	channels = { "metal", "second" },
	make = function(w)
		local c, Move, mix = w.colours, w.Move, w.Shape.Colour.mix
		Tint.paint(w)
		local wood = mix(c.metal, 0xD98A5A, 0.3)
		local chain = w:Chain({
			name = "sword",
			kind = "own",
			above = "waist",
			points = { V(0, 1.7, 0.7), V(0, 1.2, 0.9) },
			move = function(_, s: any): CFrame
				local own, dt = s.own, s.dt
				local knock = Move.spring(own, "knock", math.clamp(s.jolt.Y * 0.06, -9, 9), 15, 0.22, dt)
				local tip = Move.spring(own, "tip", math.clamp(s.turn * 0.05, -7, 7), 9, 0.4, dt)
				local walk = math.sin(s.time * 1.4) * 0.8
				return Move.turn(-0.6 * math.abs(knock), 0, knock + tip + walk)
			end,
		})
		local own = w.Bind.bone(chain.bones[1])
		w:Put(
			Sweep.make({
				path = PATH,
				wide = { 0.1, 0.105, 0.115, 0.11, 0.105 },
				deep = { 0.075, 0.08, 0.085, 0.08, 0.075 },
				square = 2.6,
				out = V(0, 0, 1),
				sides = if w.far then 5 else 10,
				rings = if w.far then 5 else 14,
				ends = { 0.45, 0.45 },
				colour = wood,
			}),
			{
				name = "blade",
				finish = "satin",
				bind = own,
				far = true,
				after = function(shape)
					local along = Near.line(PATH, 8, Vector3.zAxis)
					-- The grain, long soft strokes.
					w.Cut.split(shape, function(x, y, z)
						local _, t, across = along(x, y, z)
						return 0.011 - math.abs(across - 0.03 * math.sin(t * 19) - 0.02)
					end, mix(wood, c.metal, 0.75))
					-- The grip: cloth wound round it crosswise, and a ring of dark wood before the blade.
					w.Cut.split(shape, function(x, y, z)
						local _, t = along(x, y, z)
						return (t - 0.72) * 2.9
					end, c.second)
					w.Cut.split(shape, function(x, y, z)
						local _, t, across = along(x, y, z)
						local s = t * 24
						local cross = math.min(
							math.abs((s + across * 4) % 1 - 0.5),
							math.abs((s - across * 4) % 1 - 0.5)
						)
						return math.min((t - 0.74) * 2.9, (0.085 - cross) * 0.12)
					end, mix(c.second, c.metal, 0.7))
					w.Cut.split(shape, function(x, y, z)
						local _, t = along(x, y, z)
						return 0.035 - math.abs(t - 0.715) * 2.9
					end, c.metal)
				end,
			}
		)
		for side = 1, -1, -2 do
			local at = if side > 0
				then PATH[2]:Lerp(PATH[3], 0.4) + V(0, 0.03, 0)
				else PATH[3]:Lerp(PATH[4], 0.55) + V(0, 0.015, 0)
			local lean = (PATH[4] - PATH[2]).Unit * 0.11 + V(0, 0.012 * side, 0)
			w:Put(
				Sweep.make({
					path = { at - lean, at, at + lean },
					wide = { 0.135, 0.15, 0.135 },
					deep = { 0.105, 0.12, 0.105 },
					square = 2.6,
					out = V(0, 0, 1),
					sides = if w.far then 5 else 10,
					rings = if w.far then 2 else 4,
					ends = { 0.3, 0.3 },
					colour = c.second,
				}),
				{
					name = "cord",
					finish = "matt",
					bind = own,
					after = function(shape)
						-- Three turns of the cord.
						w.Cut.split(shape, function(x)
							return 0.009 - math.min(math.abs(x - at.X - 0.04), math.abs(x - at.X + 0.045))
						end, mix(c.second, c.metal, 0.6))
					end,
				}
			)
		end
	end,
}
