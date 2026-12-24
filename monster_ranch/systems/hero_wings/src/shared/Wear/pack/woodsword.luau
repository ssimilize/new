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

-- One plain bent stick, highest behind her back; both ends sink and stand off, clear of the wide coat.
local PATH = {
	V(1.36, 1.44, 1.16),
	V(1.0, 1.6, 0.97),
	V(0.5, 1.74, 0.79),
	V(0, 1.785, 0.74),
	V(-0.5, 1.76, 0.78),
	V(-1.0, 1.65, 0.93),
	V(-1.36, 1.53, 1.08),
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
		local wood = mix(c.metal, 0xD98A5A, 0.46)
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
				wide = { 0.092, 0.095, 0.095, 0.092 },
				deep = { 0.085, 0.088, 0.085 },
				square = 2.3,
				out = V(0, 0, 1),
				sides = if w.far then 5 else 10,
				rings = if w.far then 6 else 20,
				ends = { 0.45, 0.45 },
				colour = wood,
			}),
			{
				name = "blade",
				finish = "matt",
				bind = own,
				far = true,
				thin = if w.far then false else nil,
				line = 0.034,
				after = function(shape)
					if w.far then
						return
					end
					local along = Near.line(PATH, 8, Vector3.zAxis)
					-- The grain: two long soft strokes.
					w.Cut.split(shape, function(x, y, z)
						local _, t, across = along(x, y, z)
						return 0.007 * math.min(1, 8 * t, 8 * (1 - t))
							- math.abs(math.abs(across - 0.01) - 0.035 - 0.012 * math.sin(t * 17))
					end, mix(wood, c.metal, 0.5))
				end,
			}
		)
		-- Two bindings of cream cord, three turns each.
		for side = 1, -1, -2 do
			local at = PATH[if side > 0 then 3 else 5]:Lerp(PATH[if side > 0 then 2 else 6], 0.14)
			local lean = (PATH[2] - PATH[3]) * V(side, 1, 1)
			lean = lean.Unit * 0.082
			local cord = Sweep.make({
				path = { at - lean, at, at + lean },
				wide = { 0.12, 0.13, 0.12 },
				deep = { 0.112, 0.122, 0.112 },
				square = 2.3,
				out = V(0, 0, 1),
				sides = if w.far then 5 else 10,
				rings = if w.far then 2 else 5,
				ends = { 0.25, 0.25 },
				colour = c.second,
			})
			if not w.far then
				w.Cut.split(cord, function(x, y)
					local s = (x - at.X) * side - 0.2 * (y - at.Y)
					return 0.0085 - math.min(math.abs(s - 0.032), math.abs(s + 0.034))
				end, mix(c.second, c.metal, 0.6))
			end
			w:Put(cord, { name = "cord", finish = "matt", bind = own, line = 0.03 })
		end
	end,
}
