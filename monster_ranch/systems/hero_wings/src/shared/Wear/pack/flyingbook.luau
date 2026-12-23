--!native
--[[
	Next Chapter: a small open book with a silver cover that hovers beside her shoulder and turns its own pages. When she
	flies it beats its covers like a bird and keeps up; when she lands it is startled and claps shut for a moment.
]]
local Build = script.Parent.Parent.Parent.Build
local Leaf = require(Build.Leaf)
local Puff = require(Build.Puff)
local Tint = require(Build.Tint)

local V = Vector3.new

local MIDDLE = V(-1.34, 2.74, -1.1)
-- It looks at her face, a little up.
local LOOK = CFrame.lookAt(Vector3.zero, V(-0.36, -0.5, -0.8), Vector3.yAxis)
local WIDE, HIGH, OPEN = 0.46, 0.33, 24 -- half the open width, half the height, how far each half is lifted

return {
	id = "flyingbook",
	slot = "pack",
	name = "Next Chapter",
	set = "moonwitch",
	tier = 3,
	channels = { "metal", "second", "main" },
	make = function(w)
		local c, mix, Move = w.colours, w.Shape.Colour.mix, w.Move
		Tint.paint(w)
		local X, Y, Z = LOOK.RightVector, LOOK.UpVector, -LOOK.LookVector
		local function to(x: number, y: number, z: number): Vector3
			return MIDDLE + X * x + Y * y + Z * z
		end
		local rise = math.tan(math.rad(OPEN))
		-- How it flies: the covers to whoever is behind, its head up on the picture.
		local up, out = V(0, 0.53, 0.85), V(0, 0.85, -0.53)
		local fly = CFrame.fromMatrix(Vector3.zero, up:Cross(out), up, out)
			* CFrame.fromMatrix(Vector3.zero, X, Y, Z):Inverse()
		local axis, angle = fly:ToAxisAngle()
		local chain = w:Chain({
			name = "book",
			kind = "own",
			above = "waist",
			points = { MIDDLE, to(0.001, 0, 0), to(-0.001, 0, 0), to(0, 0, 0.15), to(0.4, 0, 0) },
			from = { 0, 1, 1, 1 },
			move = function(i: number, s: any): CFrame
				local own, dt, flat, t = s.own, s.dt, s.flat, s.time
				local strong = s.beat / 24 * flat
				local stroke = Move.beat(s.phase * 1 - 0.4) * strong
				if i == 1 then
					local bob = 0.07 * math.sin(t * 1.7) * (1 - flat) + 0.12 * stroke
					local goal = V(-0.95, 1.55, 2) * flat
					local at = V(
						Move.spring(own, 1, goal.X - math.clamp(s.turn * 0.004, -0.3, 0.3), 6, 0.6, dt),
						Move.spring(own, 2, goal.Y + bob, 7, 0.5, dt),
						Move.spring(own, 3, goal.Z, 6, 0.6, dt)
					)
					local share = Move.spring(own, 4, flat, 6, 0.8, dt)
					local sway = 4 * math.sin(t * 1.2)
					return CFrame.new(at)
						* Move.turn(0, sway * (1 - flat), sway + 9 * stroke)
						* CFrame.fromAxisAngle(axis, angle * share)
				end
				-- Startled: both covers shut and open again.
				local shut =
					Move.spring(own, "shut", math.clamp(math.abs(s.jolt.Y) * 0.35 - 6, 0, 46), 13, 0.4, dt)
				local breath = 3 * math.sin(t * 1.7 - 0.6) * (1 - flat)
				local open = shut + breath - 34 * stroke - 4 * flat
				if i == 4 then
					-- One page after the other: it lifts off the right half and lays itself down on the left.
					local turn = (t % 3.4) / 0.62
					local share = if turn < 1 then turn * turn * (3 - 2 * turn) else 1
					local half = 90 - OPEN
					return CFrame.fromAxisAngle(Y, math.rad(-share * 2 * half - (1 - 2 * share) * open))
				end
				return CFrame.fromAxisAngle(Y, math.rad(if i == 2 then -open else open))
			end,
		})
		local bones = chain.bones
		for side = 1, -1, -2 do
			local own = w.Bind.bone(bones[if side > 0 then 2 else 3])
			-- The cover: outside silver, with a moon on it.
			local cover = Leaf.make({
				at = function(u, v)
					local x = side * u * (WIDE + 0.035)
					return to(x, (0.5 - v) * 2 * (HIGH + 0.035) * side, math.abs(x) * rise)
				end,
				cells = { 2, 1 },
				thick = if w.far then 0.1 else 0.06,
				colour = c.metal,
			})
			w:Put(cover, {
				name = "cover",
				finish = "satin",
				bind = own,
				far = true,
				line = 0.026,
			})
			-- The moon on it.
			if not w.far then
				local lean = CFrame.fromMatrix(to(side * 0.26, 0, 0.26 * rise - 0.036), -X, Y, -Z)
					* CFrame.Angles(0, math.rad(-OPEN * side), 0)
				w:Put(
					w.Shape.new():Add(
						Puff.make({
							line = if side > 0
								then w.Shape.Outline.crescent(0.15, 0.6, 12)
								else w.Shape.Outline.star(5, 0.13, 0.065),
							middle = if side > 0 then { -0.11, 0 } else { 0, 0 },
							deep = 0.035,
							rim = 0.8,
							steps = {},
							colour = c.second,
						}),
						lean
					),
					{ name = "emblem", finish = "satin", bind = own, line = false, tones = false }
				)
			end
			-- Its pages, a soft pillow that swells towards the fold.
			w:Put(
				Leaf.make({
					at = function(u, v)
						local x = side * (0.012 + u * (WIDE - 0.02))
						local swell = 0.045 + 0.05 * math.sin(math.pi * math.clamp(u * 1.15 + 0.12, 0, 1))
						return to(x, (0.5 - v) * 2 * HIGH * side, math.abs(x) * rise + swell + 0.02)
					end,
					cells = if w.far then { 2, 1 } else { 6, 1 },
					thick = 0.13,
					colour = c.second,
					crisp = 50,
				}),
				{
					name = "pages",
					finish = "matt",
					bind = own,
					line = 0.02,
				}
			)
			-- Lines of writing nobody can read.
			for row = 1, if w.far then 0 else 4 do
				local last = if row % 2 == 0 then 0.3 else 0.38
				w:Put(
					Leaf.make({
						at = function(u, v)
							local x = side * (0.08 + u * (last - 0.08))
							local swell = 0.09
								+ 0.05
									* math.sin(math.pi * math.clamp(math.abs(x) / WIDE * 1.15 + 0.12, 0, 1))
							return to(
								x,
								0.3 - row * 0.12 + (0.5 - v) * 0.026 * side,
								math.abs(x) * rise + swell
							)
						end,
						cells = { 3, 1 },
						thick = 0.012,
						colour = mix(c.second, c.main, 0.6),
					}),
					{ name = "writing", finish = "night", bind = own }
				)
			end
		end
		if not w.far then
			w:Put(
				Leaf.make({
					at = function(u, v)
						return to(0.012 + u * (WIDE - 0.05), (0.5 - v) * 1.86 * HIGH, 0.15 + u * WIDE * rise)
					end,
					cells = { 2, 1 },
					thick = 0.012,
					colour = mix(c.second, 0xFFFFFF, 0.5),
				}),
				{ name = "page", finish = "matt", bind = w.Bind.bone(bones[4]), line = 0.014 }
			)
		end
	end,
}
