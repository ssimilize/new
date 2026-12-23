--!native
--[[
	Clean Exit: a witch's broom stuck in her belt at the back. It sweeps the floor behind her when she walks, and in the
	flight it does what brooms are for.
]]
local Build = script.Parent.Parent.Parent.Build
local Sweep = require(Build.Sweep)
local Tail = require(Build.Tail)

local V = Vector3.new

local A, B, C = V(0.62, 2.72, 0.66), V(-0.12, 1.62, 1.02), V(-0.52, 1.02, 1.3)
local WAY = (C - B).Unit
local END = C + WAY * 1.18 + V(-0.1, 0.12, 0.24)

return {
	id = "broomtail",
	slot = "tail",
	name = "Clean Exit",
	tier = 2,
	channels = { "metal", "glow", "accent" },
	make = function(w)
		local c, Move, mix = w.colours, w.Move, w.Shape.Colour.mix
		local wood = mix(c.metal, 0x7A4A2C, 0.62)
		local straw = mix(c.glow, 0xE8B45A, 0.62)
		local _, bind = Tail.put(w, {
			path = { A, A:Lerp(B, 0.5) + V(0.02, 0, 0.05), B, C + WAY * 0.12 },
			bones = { 1, 3 },
			wide = { 0.085, 0.08, 0.075, 0.08 },
			colour = wood,
			sides = 8,
			rings = 9,
			finish = "satin",
			fly = { tilt = 20, dive = 46, wag = 0.8, slow = 1.2, stroke = 6, up = 34 },
			move = function(i, s)
				-- It sweeps: to and fro with her steps.
				local walk = math.clamp(s.speed / 8, 0, 1) * (1 - s.flat)
				return Move.turn(0, if i == 2 then math.sin(s.time * 6.5) * 16 * walk else 0, 0)
			end,
		})
		-- The straw: narrow where it is bound, wide, and ragged at its end.
		local path = { C - WAY * 0.02, C + WAY * 0.4, C + WAY * 0.82 + V(-0.03, 0.03, 0.08), END }
		w:Put(
			Sweep.make({
				path = path,
				wide = { 0.12, 0.27, 0.35, 0.33, 0.2 },
				deep = { 0.12, 0.2, 0.25, 0.22, 0.14 },
				sides = if w.far then 6 else 14,
				rings = if w.far then 5 else 11,
				ends = { 0.6, 0.35 },
				colour = straw,
				wave = if w.far
					then nil
					else function(t, degrees)
						return 1 + (0.03 + 0.09 * t) * math.sin(math.rad(degrees * 6))
					end,
			}),
			{
				name = "straw",
				finish = "matt",
				bind = bind,
				far = true,
				thin = if w.far then false else nil,
				tones = {
					level = 0,
					shine = 0,
					depth = 0.7,
					drawn = function(x: number, y: number, z: number): number
						-- Long strokes, straw by straw.
						local p = V(x, y, z) - C
						local t = p:Dot(WAY)
						local q = p - WAY * t
						local turn = math.deg(math.atan2(q.X, q.Z)) / 28
						local n = turn // 1
						return math.min(
							0.16 - math.abs(turn - n - 0.5) - 0.1 * t,
							t - 0.12 - 0.12 * ((n * 7) % 5) / 4
						) * 0.4
					end,
				},
			}
		)
		for n, one in { { 0.0, 0.135 }, { 0.16, 0.185 } } do
			w:Put(
				Sweep.make({
					path = { C + WAY * (one[1] - 0.045), C + WAY * (one[1] + 0.045) },
					wide = one[2] + 0.02,
					deep = one[2] * 0.86 + 0.02,
					sides = if w.far then 6 else 12,
					rings = 2,
					ends = { 0.3, 0.3 },
					colour = c.accent,
				}),
				{ name = "band" .. n, finish = "satin", bind = bind, far = n == 2 }
			)
		end
	end,
}
