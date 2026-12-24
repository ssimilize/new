--!native
--[[
	Honest Weights: cream cloth wound round both hands, and round each wrist a ring of stone with the same tally as those at her feet. In
	the flight, when her fire burns, they float a little off her arms: that is how one sees what they weighed.
	Measures: design/hero/anime/limitbreaker.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Lay = require(Build.Lay)
local Stone = require(Build.Stone)
local V = Vector3.new

local INK = 0.034

return {
	id = "wristweights",
	slot = "gloves",
	name = "Honest Weights",
	set = "limitbreaker",
	tier = 3,
	channels = { "second", "metal" },
	make = function(w)
		local Cut, Loft, Move = w.Cut, w.Loft, w.Move
		local abs, max = math.abs, math.max
		local c, far = w.colours, w.far
		local cream = c.second
		-- In the space of the arm: the wrist.
		local W = -w.M.upper - w.M.fore

		-- ── Three windings round palm and back ──
		local step = 0.088
		local rows = {}
		if far then
			rows = {
				{ W - 0.25, 0.155, 0.225, 0.225 },
				{ W - 0.12, 0.16, 0.23, 0.23 },
				{ W + 0.06, 0.195, 0.2, 0.2 },
			}
		else
			table.insert(rows, { W - 0.265, 0.13, 0.2, 0.2 })
			for i = 0, 2 do
				local y = W - 0.255 + step * i
				local a, b = 0.174 + 0.008 * i, 0.234 - 0.006 * i
				table.insert(rows, { y, a, b, b })
				table.insert(rows, { y + step * 0.86, a + 0.006, b + 0.004, b + 0.004 })
			end
			table.insert(rows, { W + 0.06, 0.196, 0.205, 0.205 })
		end
		local function lean(degrees: number): number
			return 0.024 * math.sin(math.rad(degrees + 60))
		end
		local wrap = Loft.make(rows, {
			sides = if far then 7 else 12,
			bottom = false,
			top = false,
			crisp = 100,
			colour = cream,
			lift = function(degrees)
				return lean(degrees)
			end,
		})
		local function up(x: number, y: number, z: number): number
			return y - W + 0.255 - lean(math.deg(math.atan2(x, -z)))
		end
		if not far then
			Cut.split(wrap, function(x, y, z)
				local t = up(x, y, z)
				return max(0.0085 - abs(t - step * 0.93), 0.0085 - abs(t - step * 1.93))
			end, w.Colour.mix(w.ink, cream, 0.1))
		end
		w:Put(wrap, {
			name = "wrap",
			on = "arm",
			bind = "limb",
			line = INK,
			far = true,
			thin = if far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = Lay.own(w, "arm", function(x, y, z)
					local t = up(x, y, z)
					return max(-x - 0.085, 0.02 - (t + 0.004) % step - (if t > step * 2.9 then 1 else 0))
				end),
			},
		})
		if not far then
			-- One end hangs loose.
			local tail = w.Lock.make({
				path = { V(0.13, W - 0.2, 0.12), V(0.185, W - 0.26, 0.15), V(0.18, W - 0.34, 0.19) },
				wide = { 0.055, 0.06, 0.058, 0.05 },
				thick = 0.3,
				out = V(1, 0, 0.3).Unit,
				rings = 4,
				flat = true,
				across = { -1, 1 },
				colour = cream,
			})
			w:Put(tail, {
				name = "tail",
				on = "arm",
				bind = "limb",
				line = 0.026,
				thin = false,
				tones = { tint = Lay.tone },
			})
		end

		-- ── The stone ──
		local arm = w.Figure.bind("rightshoulder")
		local AT = arm * CFrame.new(0, W + 0.17, 0)
		local chains = {}
		for side = 1, -1, -2 do
			local function other(p: Vector3): Vector3
				return V(p.X * side, p.Y, p.Z)
			end
			local p = other(AT.Position)
			local along = other(AT:VectorToWorldSpace(Vector3.yAxis))
			chains[side] = w:Chain({
				name = "weight",
				kind = "own",
				side = side,
				above = if side > 0 then "rightelbow" else "leftelbow",
				points = { p, p + along * 0.15 },
				move = function(_: number, s: any): CFrame
					local own, dt = s.own, s.dt
					local free = Move.spring(own, "free", s.flat, 4, 0.5, dt)
					local tip = Move.spring(own, "x", math.clamp(s.jolt.Z * 0.05, -7, 7), 9, 0.25, dt)
					local slide =
						Move.spring(own, "y", math.clamp(s.jolt.Y * 0.0006, -0.03, 0.05), 11, 0.3, dt)
					-- Off her arm: they hover towards the elbow, turn slowly and are never quite straight.
					local wave = Move.wave(s.time * 1.9, side * 1.3)
					return CFrame.new(along * (slide + free * (0.1 + 0.03 * wave)))
						* CFrame.fromAxisAngle(along, free * 0.5 * math.sin(s.time * 0.7 + side))
						* Move.turn(tip + free * 7 * wave, 0, free * 6 * Move.wave(s.time * 1.5, 2 - side))
				end,
			})
		end
		local ring, drawn = Stone.ring(w, AT, {
			r = 0.345,
			high = 0.27,
			thick = 0.155,
			chips = { { 2, 1, 0.03 }, { 7, -1, 0.026 }, { 12, 1, 0.026 } },
			cracks = { 118, -40 },
			tally = 48,
		})
		w:Put(ring, {
			name = "weight",
			pair = true,
			bind = function(x: number, _: number, _: number, out: { number }): number
				out[1], out[2] = chains[if x > 0 then 1 else -1].bones[1], 1
				return 1
			end,
			line = INK,
			far = true,
			thin = false,
			tones = { tint = Lay.tone, drawn = drawn },
		})
	end,
}
