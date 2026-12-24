--!native
--[[
	Exit, Maybe: two small white doors with golden knobs on yellow hinges, one at each side of the satchel, half open. Nobody has seen what
	is behind them. Standing they move a finger's width as if there were a draught; now and then one of them opens a little
	wider and falls shut again, softly. In the flight they stand wide open and beat on their hinges, in a dive they close.
	Measured on the sheet (hero_wear/tools/cells.py yellowrooms grid 3.4 0).
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Egg = require(HeroWear.Build.Egg)
local Lay = require(HeroWear.Build.Lay)
local Wallpaper = require(HeroWear.Build.Wallpaper)
local Puff = require(script.Parent.Parent.Parent.Build.Puff)

local V = Vector3.new

local INK = 0.036
-- The hinge of her right door; the door is drawn flat, `u` from the hinge outwards, `v` the height above the ground.
local HINGE = V(0.87, 2.33, 0.52)
local TURN = 32 -- degrees it stands open to the back
local FROM, WIDE = 0.075, 1.0
local LOW, SPRING, HIGH = 1.8, 2.68, 3.12
local DEEP = 0.1
local KNOB = { 0.835, 2.4 }

return {
	id = "exitmaybe",
	slot = "wings",
	name = "Exit, Maybe",
	set = "yellowrooms",
	tier = 4,
	channels = { "second", "metal" },
	make = function(w)
		local Cut, Loft, Move, mix = w.Cut, w.Loft, w.Move, w.Colour.mix
		local abs, min, max, sqrt = math.abs, math.min, math.max, math.sqrt
		local t = Wallpaper.tints(w)
		local white = mix(w.colours.second, 0xFFFFFF, 0.22)
		local plank = mix(white, w.ink, 0.68)

		-- The outline, counter-clockwise from the lower inner corner.
		local A, B = FROM, FROM + WIDE
		local line = { { A, LOW + 0.03 }, { A + 0.03, LOW }, { B - 0.03, LOW - 0.03 }, { B, LOW } }
		table.insert(line, { B, SPRING })
		local ARC = if w.far then 4 else 11
		for i = 1, ARC - 1 do
			local a = i / ARC * math.pi
			table.insert(
				line,
				{ (A + B) / 2 + WIDE / 2 * math.cos(a), SPRING + (HIGH - SPRING) * math.sin(a) }
			)
		end
		table.insert(line, { A, SPRING })
		local edge = Cut.poly(line)

		for side = 1, -1, -2 do
			local flip = V(side, 1, 1)
			local place = CFrame.new(HINGE.X * side, 0, HINGE.Z) * CFrame.Angles(0, math.rad(-TURN * side), 0)
			local face = place:Inverse()
			-- (Cut where it hangs: what is painted on a shape does not travel with it.)
			local function flat(rule: any): any
				return function(x: number, y: number, z: number): number
					local p = face * V(x, y, z)
					return rule(p.X * side, p.Y, p.Z)
				end
			end
			local chain = w:Chain({
				name = "door",
				kind = "own",
				side = side,
				above = "waist",
				points = { HINGE * flip, place * V((A + B) / 2 * side, HINGE.Y, 0) },
				move = function(_: number, s: any): CFrame
					local own, dt, rest, k = s.own, s.dt, 1 - s.flat, s.side
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * s.flat
					-- A draught: uneven, never the same twice.
					local draught = 3.2 * Move.wave(s.time * 0.9, if k > 0 then 1 else 4)
					-- One after the other they open a little wider, as if somebody looked out, and fall shut.
					local u = (s.time + (if k > 0 then 4 else 11.5)) % 15
					local peek = 0
					if u < 1.7 then
						peek = 20 * (0.5 - 0.5 * math.cos(u / 1.7 * math.pi))
					elseif u < 2.5 then
						peek = 20 - 27 * ((u - 1.7) / 0.8) ^ 2
					elseif u < 4.2 then
						peek = -7 * (0.5 + 0.5 * math.cos((u - 2.5) / 1.7 * math.pi))
					end
					local calm = Move.spring(own, "calm", (draught + peek) * rest, 9, 0.7, dt)
					local open = Move.spring(
						own,
						"open",
						s.flat * (TURN + 4 - (TURN + 52) * dive) + s.open * 5,
						8,
						0.6,
						dt
					)
					local late = Move.spring(
						own,
						"late",
						math.clamp(s.jolt.Z * 0.09 + s.turn * 0.09 * k, -16, 16),
						8,
						0.3,
						dt
					)
					local tilt = Move.spring(own, "tilt", s.flat * 40 * (1 - dive), 9, 0.55, dt)
					local lift = Move.spring(
						own,
						"lift",
						s.flat * 7 * (1 - dive) + math.clamp(s.jolt.Y * 0.05, -8, 10) * s.flat,
						11,
						0.4,
						dt
					)
					local strong = s.flat * (1 - dive) * (s.beat / 24)
					local stroke = Move.beat(s.phase) * strong
					return Move.turn(tilt, 0, k * (lift + 11 * stroke))
						* Move.turn(0, k * (calm + open + late - 25 * Move.beat(s.phase - 0.45) * strong), 0)
				end,
			})
			local stiff = w.Bind.bone(chain.bones[1])

			-- ── The door ──
			local loop = {}
			for i = 1, #line do
				local q = line[if side > 0 then i else #line + 1 - i]
				loop[i] = { q[1] * side, q[2] }
			end
			local door = Puff.at(
				Puff.make({
					line = loop,
					deep = DEEP,
					rim = 1,
					steps = { 0.55 },
					middle = { (A + B) / 2 * side, (LOW + SPRING) / 2 },
					colour = white,
					crisp = 40,
				}),
				place
			)
			-- One line for the frame, planks inside.
			local FRAME = 0.105
			Cut.split(
				door,
				flat(function(u, v, z)
					return if abs(z) < DEEP * 0.45
						then -0.3
						else 0.0095 * (if w.far then 1.8 else 1) - abs(edge(u, v) - FRAME)
				end),
				w.ink
			)
			Cut.split(
				door,
				flat(function(u, v, z)
					local best = 1
					for i = 1, 3 do
						best = min(best, abs(u - A - FRAME - i / 4 * (WIDE - 2 * FRAME)))
					end
					return if abs(z) < DEEP * 0.45
						then -0.3
						else min((if w.far then 0.012 else 0.0065) - best, edge(u, v) - FRAME)
				end),
				plank
			)
			-- Where the knob sits.
			if not w.far then
				Cut.split(
					door,
					flat(function(u, v)
						return 0.108 - sqrt((u - KNOB[1]) ^ 2 + (v - KNOB[2]) ^ 2)
					end),
					w.ink
				)
			end
			w:Put(door, {
				name = "door",
				bind = stiff,
				line = INK,
				far = true,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = flat(function(u, v, z)
						if abs(z) < DEEP * 0.45 then
							return if v < SPRING then 0.1 else -0.1
						end
						local far = edge(u, v)
						-- What the frame throws on the planks (from above), and what the knob throws.
						local thrown = if far > FRAME then FRAME + 0.012 - edge(u + 0.012, v + 0.035) else -1
						local knob = 0.1 - sqrt((u - KNOB[1] + 0.02) ^ 2 + (v - KNOB[2] + 0.055) ^ 2)
						return max(thrown, knob, LOW + 0.055 - v)
					end),
				},
			})

			-- ── A knob on both sides ──
			local balls = {}
			for n = 1, -1, -2 do
				local at = place * V(KNOB[1] * side, KNOB[2], n * (DEEP / 2 + 0.035))
				table.insert(balls, { at = at, r = { 0.082, 0.088, 0.075 }, turn = place.Rotation })
			end
			local knobs = Egg.make(
				w,
				balls,
				{ colour = t.gold, sides = if w.far then 5 else 11, rings = if w.far then 3 else 6 }
			)
			if not w.far then
				Cut.split(
					knobs,
					flat(function(u, v)
						return 0.024 - sqrt((u - KNOB[1] - 0.02) ^ 2 + (v - KNOB[2] - 0.036) ^ 2)
					end),
					mix(t.gold, 0xFFFFFF, 0.8)
				)
			end
			w:Put(knobs, {
				name = "knob",
				bind = stiff,
				line = 0.034,
				far = true,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = flat(function(u, v)
						return sqrt((u - KNOB[1] - 0.018) ^ 2 + (v - KNOB[2] - 0.03) ^ 2) - 0.077
					end),
				},
			})

			-- ── Hinges: three knuckles each, and the leather that holds them to the satchel ──
			local barrels = w.Shape.new()
			for _, y in { 2.53, 2.11 } do
				barrels:Add(
					Loft.make({
						{ -0.095, 0.05, 0.03 },
						{ -0.085, 0.075, 0.05 },
						{ 0.085, 0.075, 0.05 },
						{ 0.095, 0.05, 0.03 },
					}, { sides = if w.far then 4 else 10, crisp = 60, colour = t.gold }),
					place * CFrame.new(0.005 * side, y, 0)
				)
			end
			if not w.far then
				Cut.split(
					barrels,
					flat(function(u, _, _)
						return 0.0085 - abs(abs(u - 0.005) - 0.026)
					end),
					w.ink
				)
			end
			w:Put(barrels, {
				name = "hinge",
				bind = stiff,
				line = 0.032,
				far = true,
				thin = false,
				tones = {
					tint = Lay.tone,
					drawn = flat(function(_, v)
						return 0.06 - abs(v - (if v > 2.32 then 2.53 else 2.11) + 0.12)
					end),
				},
			})
			if not w.far then
				local tabs = w.Shape.new()
				for _, y in { 2.53, 2.11 } do
					tabs:Add(
						Loft.make({
							{ -0.065, 0.2, 0.02 },
							{ -0.055, 0.21, 0.03 },
							{ 0.055, 0.21, 0.03 },
							{ 0.065, 0.2, 0.02 },
						}, { sides = 4, crisp = 60, colour = t.strap }),
						CFrame.new(0.64 * side, y, HINGE.Z)
					)
				end
				w:Put(tabs, {
					name = "tab",
					bind = "waist",
					line = 0.03,
					far = false,
					thin = false,
					tones = { tint = Lay.tone },
				})
			end
		end
	end,
}
