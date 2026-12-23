--!native
--[[
	High Five: two gloves as large as her head hang in the air beside her. While she waits their fingers drum; in the flight
	they are her wings: they spread, push the air down and close on the way up.
]]
local Build = script.Parent.Parent.Parent.Build
local Flock = require(Build.Flock)
local Plane = require(Build.Plane)
local Puff = require(Build.Puff)
local Sweep = require(Build.Sweep)

local V = Vector3.new

local PALM = V(1.92, 2.96, 1.12)
local LEAN = 38 -- degrees the hand leans out
-- Root and tip of each finger on the hand: x to the outside, y to the fingertips; half its width
local FINGERS = {
	{ 0.4, 0.32, 0.72, 1.12, 0.17 },
	{ 0.05, 0.44, 0.1, 1.36, 0.185 },
	{ -0.3, 0.36, -0.46, 1.18, 0.175 },
	{ -0.42, -0.12, -1.0, 0.3, 0.17 },
}

return {
	id = "highfive",
	slot = "wings",
	name = "High Five",
	tier = 3,
	channels = { "second", "accent", "main" },
	make = function(w)
		local c, Move, mix = w.colours, w.Move, w.Shape.Colour.mix
		local a = math.rad(LEAN)
		local at, A, B, N =
			Plane.of(PALM, V(math.cos(a), -math.sin(a), 0.36), V(math.sin(a), math.cos(a), 0.12))
		local limbs = {}
		for n, one in FINGERS do
			local bend = (V(0, 0, 0) + A * (one[4] - one[2]) - B * (one[3] - one[1])).Unit
			limbs[n] = {
				from = 1,
				at = at(one[1], one[2]),
				move = function(s: any): CFrame
					local t, flat, k = s.time, s.flat, s.side
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
					local strong = s.beat / 24 * flat * (1 - dive)
					-- Fingers that drum on nothing, one after the other, for a while.
					local turn = (t + 2) % 7
					local drum = if turn < 2.6
						then math.max(0, math.sin(turn * 8 - n * 0.9)) * 20 * (1 - flat)
						else 0
					local curl = drum
						+ 8 * math.sin(t * 1.1 - n * 0.5) * (1 - flat)
						+ 10 * (1 - flat)
						+ 26 * dive
					curl -= 24 * Move.beat(s.phase - 0.4 - n * 0.12) * strong
					local fan = (if n == 4 then -10 else (2 - n) * 7) * flat * (1 - dive)
					return CFrame.fromAxisAngle(V(bend.X * k, bend.Y, bend.Z), math.rad(-curl) * k)
						* Plane.turn(N, k, -fan)
				end,
			}
		end
		local _, on = Flock.chain(w, {
			name = "hand",
			items = { { at = PALM, fly = V(2.35, 2.2, 0.75), dive = V(1.5, 2.2, 0.9) } },
			limbs = limbs,
			bob = 0.1,
			slow = 1.6,
			row = 0.75,
			sway = 5,
			quick = 9,
		})
		local glove = mix(c.second, 0xFFFFFF, 0.6)
		local usual = {
			pair = true,
			finish = "shine",
			far = true,
			thin = if w.far then false else nil,
			line = if w.far then 0.022 else 0.036,
			tones = { level = 0, depth = 0.55 },
		}
		local function put(shape: any, name: string, bind: any, more: any?)
			local o = table.clone(usual)
			o.name, o.bind = name, bind
			for key, value in more or {} do
				o[key] = value
			end
			w:Put(shape, o)
		end
		-- The back of the hand, with the three seams every such glove has.
		local palm = Puff.make({
			line = w.Shape.Outline.smooth({
				{ -0.36, -0.5 },
				{ 0.34, -0.5 },
				{ 0.6, -0.06 },
				{ 0.56, 0.4 },
				{ 0.06, 0.58 },
				{ -0.46, 0.44 },
				{ -0.56, 0.0 },
			}, if w.far then 1 else 3),
			deep = 0.56,
			rim = 0.35,
			steps = if w.far then {} else { 0.75, 0.4 },
			colour = glove,
		})
		if not w.far then
			local seam = w.Cut.strokes({
				{ { V(0.32, 0.26, 0), V(0.25, 0.02, 0), V(0.2, -0.16, 0) }, { 0.035, 0.032, 0.012 } },
				{ { V(0.05, 0.34, 0), V(0.03, 0.08, 0), V(0.02, -0.14, 0) }, { 0.035, 0.032, 0.012 } },
				{ { V(-0.22, 0.28, 0), V(-0.18, 0.04, 0), V(-0.15, -0.14, 0) }, { 0.035, 0.032, 0.012 } },
			})
			w.Cut.split(palm, function(x, y)
				return seam(x, y, 0)
			end, mix(w.Cut.shade(glove, 1), 0x2A2140, 0.65))
		end
		put(Puff.at(palm, Plane.frame(PALM, A, B)), "palm", on(1))
		for n, one in FINGERS do
			local root, tip = V(one[1], one[2], 0), V(one[3], one[4], 0)
			local way = (tip - root).Unit
			local side = if n == 4 then 0.07 else 0
			local path = {}
			for i, p in { root - way * 0.2, root:Lerp(tip, 0.4) - V(0, side, 0), root:Lerp(tip, 0.8), tip } do
				path[i] = at(p.X, p.Y, 0)
			end
			put(
				Sweep.make({
					path = path,
					wide = { one[5] * 0.96, one[5] * 0.98, one[5] * 1.06, one[5] * 0.96 },
					deep = { one[5] * 0.9, one[5] * 0.95, one[5], one[5] * 0.9 },
					out = N,
					sides = if w.far then 5 else 10,
					rings = if w.far then 3 else 7,
					ends = { 0.4, 1 },
					colour = glove,
				}),
				"finger",
				on(1 + n)
			)
		end
		-- The cuff.
		put(
			Sweep.make({
				path = { at(-0.01, -0.44), at(-0.01, -0.72) },
				wide = { 0.42, 0.5 },
				deep = { 0.28, 0.34 },
				out = N,
				sides = if w.far then 6 else 16,
				rings = 3,
				ends = { 0.3, 0.3 },
				colour = c.accent,
			}),
			"cuff",
			on(1)
		)
	end,
}
