--!native
--[[
	Falling Star: she has caught one and pulls it behind her: a thick star at the end of three streams of light that bend
	like seaweed. It rises when she runs and is a lamp for whoever flies behind her.
]]
local Build = script.Parent.Parent.Parent.Build
local Puff = require(Build.Puff)
local Sweep = require(Build.Sweep)
local Tail = require(Build.Tail)

local V = Vector3.new

local PATH = {
	V(0, 2.02, 0.5),
	V(-0.04, 1.6, 0.95),
	V(-0.02, 1.18, 1.36),
	V(0.14, 0.98, 1.84),
	V(0.36, 1.12, 2.3),
	V(0.5, 1.48, 2.56),
}
local STAR = PATH[6] + V(0.02, 0.14, 0.1)

return {
	id = "comettail",
	slot = "tail",
	name = "Falling Star",
	tier = 4,
	channels = { "glow", "accent", "main" },
	make = function(w)
		local c, Move, mix, soft = w.colours, w.Move, w.Shape.Colour.mix, w.Bind.soft
		local function light(t: number): number
			-- Bright at the star, and gone at her back.
			return if t > 0.7
				then mix(c.glow, mix(c.glow, 0xFFFFFF, 0.75), soft(0.7, 1, t))
				else mix(mix(c.accent, c.main, 0.25), c.glow, soft(0, 0.7, t))
		end
		local chain, bind = Tail.put(w, {
			path = PATH,
			bones = { 1, 2, 3, 4, 5 },
			wide = { 0, 0.07, 0.11, 0.16, 0.21, 0.24 },
			colour = light,
			sides = 9,
			rings = 14,
			ends = { 0, 1 },
			finish = "glow",
			line = false,
			fly = { tilt = 26, dive = 50, wag = 1.3, slow = 1.6, stroke = 9, late = 0.8, up = 50 },
			move = function(i, s)
				-- It streams out behind her when she runs.
				local run = math.clamp(s.speed / 16, 0, 1) * (1 - s.flat)
				return Move.turn(
					if i == 1 then -30 * Move.spring(s.own, "run", run, 5, 0.6, s.dt) else 0,
					0,
					0
				)
			end,
		})
		for side = 1, if w.far then 2 else -1, -2 do
			local path = {}
			for n, p in PATH do
				local t = (n - 1) / (#PATH - 1)
				local bow = math.sin(t * math.pi)
				path[n] = p
					+ V((0.05 + 0.24 * bow + 0.08 * t) * side, (0.12 * bow - 0.1 * t) * side, -0.05 * bow)
			end
			w:Put(
				Sweep.make({
					path = path,
					wide = { 0, 0.05, 0.08, 0.12, 0.15 },
					sides = 7,
					rings = 11,
					ends = { 0, 1 },
					colour = function(t)
						return light(t * 0.85)
					end,
				}),
				{ name = "stream", finish = "glow", bind = bind, line = false }
			)
		end
		-- The star, a thick one with a face of light.
		local line = {}
		for n, p in w.Shape.Outline.star(5, 0.56, 0.31, if w.far then 0 else 0.35) do
			line[n] = { p[1], p[2] }
		end
		w:Put(
			Puff.at(
				Puff.make({
					line = line,
					deep = 0.44,
					rim = 0.4,
					steps = if w.far then {} else { 0.6 },
					colour = mix(c.glow, 0xFFFFFF, 0.3),
				}),
				CFrame.new(STAR) * CFrame.Angles(math.rad(-12), math.rad(8), math.rad(9))
			),
			{
				name = "star",
				finish = "night",
				line = 0.03,
				bind = w.Bind.bone(chain.bones[5]),
				far = true,
				thin = if w.far then false else nil,
			}
		)
	end,
}
