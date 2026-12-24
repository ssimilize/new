--!native
--[[
	Northern Lights: a wing of light. From a glowing seam that runs out from her shoulder in a slow wave, rays stand up like the
	fingers of a fan, the longest where a bird has its longest feathers; behind them a second, darker veil. In the flight a wave runs
	through both, ray after ray.
]]
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Panel = require(Build.Panel)

local V = Vector3.new

local FOLDS = { 0.36, 1.35, 2.35 }

return {
	id = "northernlights",
	slot = "wings",
	name = "Northern Lights",
	tier = 5,
	channels = { "glow", "accent", "main" },
	make = function(w)
		local c, Move, mix, soft = w.colours, w.Move, w.Shape.Colour.mix, w.Bind.soft
		local chains = {}
		for layer = 1, 2 do
			chains[layer] = {}
			local fly = Panel.fly(w, {
				phase = layer * 0.5 - 0.5,
				tilt = 57,
				spread = 3,
				up = if layer == 1 then -2 else -6,
				clap = 16,
				beat = 17,
				slow = 4,
				fold = 20,
				seed = layer,
			})
			for side = 1, -1, -2 do
				local points = {}
				for n, x in FOLDS do
					points[n] = V(x * side, 2.55 + 0.32 * x, 0.6 + 0.24 * x + 0.1 * layer)
				end
				points[4] = V(3.4 * side, 3.7, 1.5)
				chains[layer][side] = w:Chain({
					name = "light" .. layer,
					kind = "own",
					side = side,
					above = "waist",
					points = points,
					move = function(i: number, s: any): CFrame
						if i == 1 then
							return fly(1, s)
						end
						local k, late = s.side, i * 0.9 + layer * 1.4
						local after = Move.beat(s.phase - 0.55 * i) * s.beat / 24 * s.flat
						return Move.turn(
							7 * math.sin(s.time * 0.9 - late),
							k * (13 * math.sin(s.time * 1.15 - late) + 9 * after),
							k * (4 * math.sin(s.time * 0.8 - late + 1) + 12 * after)
						)
					end,
				})
			end
		end
		for layer = 2, 1, -1 do
			local front = layer == 1
			local rays = if front then 7 else 6
			local long = if front then 2.35 else 2.2
			-- The seam: where the light begins.
			local function foot(u: number): Vector3
				local x = 0.32 + long * u
				local y = 2.28
					+ 0.85 * u ^ 1.25
					+ 0.09 * math.sin(u * 7.5 + layer)
					+ (if front then 0 else 0.32)
				local z = 0.62
					+ 0.24 * x
					+ 0.13 * layer
					+ 0.12 * math.sin(u * 7 + layer * 1.3) * math.min(1, u * 4)
				return V(x, y, z)
			end
			-- Rays: each a finger with a point that leans outwards, short, long, longest, short again.
			local function tall(u: number): number
				local t = u * rays % 1
				if u >= 0.999 then
					t = 0
				end
				local point = if t < 0.62 then (t / 0.62) ^ 1.15 else ((1 - t) / 0.38) ^ 0.85
				local n = math.min(u * rays // 1, rays - 1) / (rays - 1)
				local whole = (0.85 + 1.15 * math.sin(math.pi * (0.16 + 0.68 * n)) ^ 1.4)
					* (if front then 1 else 1.12)
				return whole * (0.3 + 0.7 * point)
			end
			local light, body, tip = mix(c.glow, 0xFFFFFF, 0.72), c.glow, mix(c.glow, c.accent, 0.9)
			if not front then
				light, body, tip = mix(c.accent, 0xFFFFFF, 0.35), c.accent, mix(c.accent, c.main, 0.45)
			end
			-- Light has no dark side: every ray is brighter on one side, and nothing of it is brown.
			local litbody, littip = mix(body, 0xFFFFFF, 0.5), mix(tip, 0xFFFFFF, 0.42)
			-- A column on every point of a ray and in every gap: a point that falls between two columns is cut off flat.
			local columns = {}
			for n = 0, rays - 1 do
				for _, t in if w.far then { 0, 0.62 } else { 0, 0.3, 0.62, 0.81 } do
					table.insert(columns, (n + t) / rays)
				end
			end
			table.insert(columns, 1)
			w:Put(
				Leaf.make({
					at = function(u, v)
						local up = v ^ 1.35
						local lean = math.rad(6 + 58 * u ^ 1.1)
						local from = foot(u)
						local far = tall(u) * up
						return from
							+ V(
								math.sin(lean) * far,
								math.cos(lean) * far,
								0.16 * far + 0.05 * math.sin(u * 9 + v * 2)
							)
					end,
					cells = { columns, if w.far then 2 else 5 },
					thick = if w.far then 0.09 else 0.04,
					colour = function(u, v)
						-- Bright at the seam, and every ray is lit on one side.
						local t = u * rays % 1
						local lit = if t < 0.62 then math.clamp(t / 0.62, 0, 1) else 0
						local one, two = mix(body, litbody, lit), mix(tip, littip, lit)
						return if v < 0.12
							then light
							elseif v < 0.5 then mix(mix(light, one, 0.6), one, (v - 0.12) / 0.38)
							else mix(one, two, (v - 0.5) / 0.5)
					end,
				}),
				{
					name = "veil" .. layer,
					pair = true,
					finish = "shine",
					far = true,
					thin = if w.far then false else nil,
					line = if w.far then 0.018 else 0.03,
					tones = false,
					bind = function(x, y, _, to)
						local bones = chains[layer][if x > 0 then 1 else -1].bones
						-- A ray goes with the place it stands on: its lean is taken back.
						local far = math.abs(x) - math.max(0, y - 2.4) * 0.35
						local a, b =
							soft(FOLDS[2] - 0.7, FOLDS[2] + 0.4, far),
							soft(FOLDS[3] - 0.7, FOLDS[3] + 0.3, far)
						to[1], to[2], to[3], to[4], to[5], to[6] =
							bones[1], 1 - a, bones[2], a * (1 - b), bones[3], a * b
						return 3
					end,
				}
			)
		end
	end,
}
