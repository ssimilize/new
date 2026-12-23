--!native
--[[
	Cotton: a rabbit's tail, a ball of cotton wool that stays in the air a little longer than she does.
]]
local V = Vector3.new

-- Its curls: where from the middle, how large
local CURLS = {
	{ V(0, 0, 0.02), 0.36 },
	{ V(0.24, 0.12, 0.05), 0.21 },
	{ V(-0.24, 0.13, 0.05), 0.21 },
	{ V(0.17, -0.2, 0.08), 0.22 },
	{ V(-0.18, -0.2, 0.08), 0.22 },
	{ V(0, 0.27, 0.05), 0.2 },
	{ V(0.02, 0.03, 0.27), 0.2 },
}

return {
	id = "bunnypuff",
	slot = "tail",
	name = "Cotton",
	tier = 1,
	channels = { "tip" },
	make = function(w)
		local c, Move = w.colours, w.Move
		local at = V(0, 1.86, 0.86)
		local wool = w.Shape.Colour.mix(c.tip, 0xFFFFFF, 0.72)
		local chain = w:Chain({
			name = "tail",
			kind = "own",
			above = "waist",
			points = { V(0, 1.9, 0.55), at + V(0, 0, 0.3) },
			move = function(_, s: any): CFrame
				local own, dt, t = s.own, s.dt, s.time
				local up = Move.spring(own, "up", math.clamp(-s.jolt.Y * 0.006, -0.14, 0.2), 15, 0.18, dt)
				local side = Move.spring(own, "side", math.clamp(-s.turn * 0.16, -24, 24), 13, 0.22, dt)
				-- A wiggle, when nobody looks.
				local turn = (t + 2) % 8
				local wiggle = if turn < 0.7
					then math.sin(turn * 36) * (0.7 - turn) * 30 * (1 - s.flat)
					else 0
				local stroke = Move.beat(s.phase - 0.6) * s.beat / 24 * s.flat
				return CFrame.new(0, up, 0.05 * stroke)
					* Move.turn(14 * s.flat + 12 * stroke, side + wiggle, 4 * math.sin(t * 1.7))
			end,
		})
		local bind = w.Bind.bone(chain.bones[1])
		local shape = w.Shape.new()
		for n, one in CURLS do
			if not w.far or n < 6 then
				shape:Add(
					w.Shape.ball(one[2] * 2, if w.far or n > 1 then 1 else 2):Paint(wool),
					CFrame.new(at + one[1] * 1.15)
				)
			end
		end
		w:Put(shape, {
			name = "puff",
			finish = "matt",
			bind = bind,
			far = true,
			thin = if w.far then false else nil,
			tones = {
				level = 0,
				depth = 0.55,
				-- Every curl throws a shade on the one below it.
				drawn = function(x: number, y: number, z: number): number
					local best, high = 9, 0
					for _, one in CURLS do
						local p = one[1] * 1.15
						local dx, dy, dz = x - at.X - p.X, y - at.Y - p.Y, z - at.Z - p.Z
						local d = math.abs(math.sqrt(dx * dx + dy * dy + dz * dz) - one[2])
						if d < best then
							best, high = d, dy / one[2]
						end
					end
					return -high - 0.45
				end,
			},
		})
	end,
}
