--!native
--[[
	Northern Lights: two curtains of light a side, one behind the other. A slow wave runs through them from her shoulders to
	their ends, and rays stand up in them that go out again.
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
			local low, high, long =
				if front then 0 else 0.5, if front then 1.5 else 1.35, if front then 3.5 else 3.0
			local rays = if front then 6 else 5
			local function foot(u: number): number
				return 2.16 + low + 1.25 * u ^ 1.3 + 0.1 * math.sin(u * 9 + layer)
			end
			local function tall(u: number): number
				-- Rays: tall and short ones, and it runs out at the end.
				local ray = math.abs(math.cos(u * math.pi * rays)) ^ 0.75
				return high
					* (0.5 + 0.55 * math.sin(math.pi * math.min(1, u * 1.25 + 0.12)) ^ 0.8)
					* (0.68 + 0.4 * ray)
					* (1 - 0.5 * u * u)
			end
			local bottom, middle, top = mix(c.glow, 0xFFFFFF, 0.62), c.glow, mix(c.accent, c.main, 0.12)
			if not front then
				bottom, middle, top = mix(c.accent, 0xFFFFFF, 0.55), c.accent, mix(c.accent, c.glow, 0.5)
			end
			w:Put(
				Leaf.make({
					at = function(u, v)
						local x = 0.3 + long * u
						return V(
							x,
							foot(u) + tall(u) * v,
							0.6
								+ 0.3 * x ^ 1.25 * 0.8
								+ 0.12 * layer
								+ 0.13 * math.sin(u * 13 + v * 0.7 + layer) * math.min(1, u * 5)
						)
					end,
					cells = if w.far then { 6, 2 } else { rays * 4, 4 },
					thick = if w.far then 0.1 else 0.045,
					colour = function(_, v)
						return if v < 0.4
							then mix(bottom, middle, v / 0.4)
							else mix(middle, top, (v - 0.4) / 0.6)
					end,
				}),
				{
					name = "curtain" .. layer,
					pair = true,
					finish = "shine",
					far = true,
					thin = if w.far then false else nil,
					line = if w.far then 0.018 else 0.03,
					tones = {
						level = 0,
						shine = 0,
						depth = 0,
					},
					bind = function(x, _, _, to)
						local bones = chains[layer][if x > 0 then 1 else -1].bones
						local far = math.abs(x)
						local a, b =
							soft(FOLDS[2] - 0.6, FOLDS[2] + 0.5, far),
							soft(FOLDS[3] - 0.6, FOLDS[3] + 0.5, far)
						to[1], to[2], to[3], to[4], to[5], to[6] =
							bones[1], 1 - a, bones[2], a * (1 - b), bones[3], a * b
						return 3
					end,
				}
			)
		end
	end,
}
