--!native
--[[
	Calm Blade: a wooden practice sword across the back of the belt, tied with two cords. It never leaves its cords; it only
	knocks against her when she lands.
]]
local Sweep = require(script.Parent.Parent.Parent.Build.Sweep)

local V = Vector3.new

local PATH = {
	V(1.34, 1.42, 0.62),
	V(0.8, 1.6, 0.76),
	V(0, 1.68, 0.8),
	V(-0.8, 1.58, 0.78),
	V(-1.36, 1.38, 0.68),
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
					-- The grain, and the end one holds is a little darker.
					w.Cut.split(shape, function(x, y)
						local wave = 0.05 * math.sin(x * 3.1 + 0.7)
						return 0.011 - math.abs(y - (1.68 - 0.155 * x * x) - wave - 0.012)
					end, mix(wood, c.metal, 0.75))
					w.Cut.split(shape, function(x)
						return x - 0.98
					end, mix(wood, c.metal, 0.7))
				end,
			}
		)
		for side = 1, -1, -2 do
			local at = PATH[2]:Lerp(PATH[4], if side > 0 then 0.17 else 0.83) + V(0, 0.035, 0)
			w:Put(
				Sweep.make({
					path = { at + V(0.12, -0.008 * side, 0), at, at + V(-0.12, -0.008 * side, 0) },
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
					far = true,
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
