--!native
-- Star Choker: a cream band round the neck between two thin raspberry lines; a small golden star hangs in front from a ring and swings.
-- All places come from the shape sketch (build/tailor/ribbonvow/SKETCH.md).
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Wings = game:GetService("ReplicatedStorage").Systems.HeroWings.Build
local Puff = require(Wings.Puff)
local Star = require(Wings.Star)

local V = Vector3.new
local RING = V(0, 2.99, -0.335)

return {
	id = "starchoker",
	slot = "neck",
	name = "Star Choker",
	set = "ribbonvow",
	tier = 2,
	channels = { "second", "main", "metal" },
	make = function(w)
		local c, Move = w.colours, w.Move
		local berry, done = Lay.night(w, c.main)
		local band = w.Loft.make({
			{ 2.975, 0.27, 0.265, 0.285 },
			{ 2.97, 0.305, 0.3, 0.315 },
			{ 2.995, 0.31, 0.305, 0.32 },
			{ 3.055, 0.308, 0.303, 0.318 },
			{ 3.08, 0.3, 0.295, 0.31 },
			{ 3.08, 0.262, 0.257, 0.275 },
		}, {
			sides = if w.far then 8 else 20,
			bottom = false,
			top = false,
			crisp = 60,
			colour = { berry, berry, c.second, berry, berry },
		})
		if not w.far then
			w.Cut.split(band, function(_, y)
				return 0.012 - math.min(math.abs(y - 2.972), math.abs(y - 3.079))
			end, w.ink)
		end
		w:Put(band, {
			name = "band",
			bind = "neck",
			line = 0.026,
			far = true,
			thin = if w.far then false else nil,
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, _: number, z: number): number
					return if z < 0 then -0.2 - x else x - 0.1
				end,
			},
		})
		local chain = w:Chain({
			name = "pendant",
			kind = "own",
			above = "neck",
			points = { RING, RING - V(0, 0.2, 0) },
			from = { 0 },
			move = function(_, s: any): CFrame
				local side =
					Move.spring(s.own, 1, math.clamp(s.turn * 0.12 - s.jolt.X * 0.1, -28, 28), 9, 0.12, s.dt)
				local ahead =
					Move.spring(s.own, 2, math.clamp(-s.jolt.Z * 0.1 - s.jolt.Y * 0.05, 0, 30), 9, 0.15, s.dt)
				return Move.turn(ahead, 0, side + 4 * math.sin(s.time * 1.9))
			end,
		})
		if not w.far then
			-- The ring: a small hoop that stands before the band.
			local hoop = w.Loft.hoop(0.03, 0.022, 0.022, { sides = 8, colour = c.metal })
			w:Put(Puff.at(hoop, CFrame.new(RING + V(0, -0.02, -0.005)) * CFrame.Angles(math.rad(90), 0, 0)), {
				name = "ring",
				finish = "gold",
				bind = w.Bind.bone(chain.bones[1]),
				line = 0.014,
				thin = false,
				tones = false,
			})
		end
		w:Put(
			Puff.at(
				Star.make(w, { r = 0.095, deep = 0.065, gold = c.metal }),
				CFrame.new(RING + V(0, -0.115, -0.085)) * CFrame.Angles(math.rad(24), 0, 0)
			),
			{
				name = "star",
				finish = "gold",
				bind = w.Bind.bone(chain.bones[1]),
				line = 0.024,
				far = true,
				thin = false,
				tones = false,
			}
		)
		done()
	end,
}
