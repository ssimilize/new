--!native
--[[
	Hoard Tail: a thick black dragon's tail with five golden spikes, the last one sits on its end like a blade. It lies in a
	bow beside her feet and taps when she waits; in the flight it is the rudder and swings against every turn.
]]
local Build = script.Parent.Parent.Parent.Build
local Sweep = require(Build.Sweep)

local V = Vector3.new

local PATH = {
	V(0, 1.9, 0.5),
	V(0.04, 1.46, 0.84),
	V(0.22, 1.04, 1.1),
	V(0.62, 0.76, 1.3),
	V(1.06, 0.7, 1.48),
	V(1.43, 0.85, 1.6),
	V(1.62, 1.1, 1.66),
}
local SPIKES = { { 0.24, 0.36 }, { 0.44, 0.35 }, { 0.62, 0.31 }, { 0.79, 0.26 } } -- share of the way, height
local WIDE = { 0.26, 0.34, 0.34, 0.29, 0.23, 0.165, 0.08 }
local BONES = { 1, 3, 4, 5, 6 }

return {
	id = "dragontail",
	slot = "tail",
	name = "Hoard Tail",
	set = "dragonlord",
	tier = 4,
	channels = { "main", "metal" },
	make = function(w)
		local c, Move = w.colours, w.Move
		local points = {}
		for i, n in BONES do
			points[i] = PATH[n]
		end
		table.insert(points, PATH[#PATH])
		local chain = w:Chain({
			name = "tail",
			kind = "own",
			above = "waist",
			points = points,
			move = function(i: number, s: any): CFrame
				local own, t, flat, dt = s.own, s.time, s.flat, s.dt
				local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
				local late = i * 0.55
				local stroke = Move.beat(s.phase - 0.6 - late) * s.beat / 24 * flat * (1 - dive)
				local calm = 1 - 0.5 * flat
				local swing = math.sin(t * 1.15 - late) * (1.5 + 1.4 * i) * calm
				-- She waits: its end taps the ground, three times.
				local tap = (t + 5) % 11
				local tapped = if tap < 1.35 and i > 2
					then math.abs(math.sin(tap / 0.45 * math.pi)) * 7 * (1 - flat)
					else 0
				local rudder = Move.spring(own, "rudder", math.clamp(-s.turn * 0.1, -16, 16), 9 - i, 0.4, dt)
				local drop = Move.spring(own, "drop", math.clamp(s.jolt.Y * 0.05, -9, 12), 10 - i, 0.3, dt)
				if i == 1 then
					-- Falling or jumping it goes up, out of the way of her shoes; in a dive it streams behind them.
					local loose = math.clamp(s.air.Y / 14, 0, 1) * (1 - flat)
					local tilt = Move.spring(own, "tilt", flat * (24 + 32 * dive) - 34 * loose, 8, 0.55, dt)
					return Move.turn(tilt, 0, 0)
						* Move.turn(-0.6 * drop, swing * 0.8, 8 * stroke + rudder - 14 * flat)
				end
				return Move.turn(
					0,
					swing * 0.7,
					9 * stroke + rudder + tapped + drop * 0.6 - 5 * flat + 7 * dive
				)
			end,
		})
		local bones = chain.bones
		local shape, line = Sweep.make({
			path = PATH,
			wide = WIDE,
			sides = if w.far then 8 else 11,
			rings = if w.far then 9 else 15,
			ends = { 1, 1 },
			colour = c.main,
		})
		local where = w.Bind.chain({ bones = bones, points = points, above = w.Figure.INDEX.waist }, 0.12)
		w:Put(shape, { name = "tail", finish = "satin", bind = where, far = true, tones = { shine = 0.35 } })

		-- ── The spikes stand on the inside of the bow ──
		local sum = { 0 }
		for i = 2, #line do
			sum[i] = sum[i - 1] + (line[i] - line[i - 1]).Magnitude
		end
		local function at(share: number): Vector3
			local goal, i = share * sum[#line], 1
			while i < #line - 1 and sum[i + 1] < goal do
				i += 1
			end
			return line[i]:Lerp(line[i + 1], math.clamp((goal - sum[i]) / (sum[i + 1] - sum[i]), 0, 1))
		end
		local wide = WIDE
		local function spike(from: Vector3, way: Vector3, along: Vector3, high: number, foot: number)
			w:Put(
				Sweep.make({
					path = {
						from,
						from + way * high * 0.55 + along * 0.02,
						from + way * high + along * high * 0.22,
					},
					wide = { foot, foot * 0.56, 0 },
					deep = { foot * 0.8, foot * 0.45, 0 },
					out = along:Cross(way),
					sides = 4,
					rings = 3,
					ends = { 0, 0 },
					colour = c.metal,
				}),
				{ name = "spike", finish = "gold", bind = where, far = true }
			)
		end
		for _, one in SPIKES do
			local p, before, after = at(one[1]), at(one[1] - 0.08), at(one[1] + 0.08)
			local along = (after - before).Unit
			local bow = (before + after) / 2 - p
			-- Up, and only a little to the inside of the bow: seen along its own length a spike would be a flat square, and
			-- she is seen from behind and from the side.
			local way = (V(0.12, 1, 0.08) + bow.Unit * 0.2)
			way = (way - along * way:Dot(along)).Unit
			local n = one[1] * (#wide - 1)
			local r = wide[n // 1 + 1] + (wide[math.min(n // 1 + 2, #wide)] - wide[n // 1 + 1]) * (n % 1)
			spike(p + way * (r - 0.07), way, along, one[2] + 0.1, one[2] * 0.6)
		end
		-- The last one is the end of the tail.
		local last = (PATH[7] - PATH[6]).Unit
		spike(at(0.95), last, V(-0.6, 0.3, 0), 0.52, 0.17)
	end,
}
