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

-- Read off the sheet: before her left shoulder, its back to whoever looks at her, its head leaning out and forward.
local MIDDLE = V(-1.2, 2.78, -1.2)
local LOOK = CFrame.lookAt(Vector3.zero, V(-0.06, -0.5, -0.86), V(-0.28, 1, 0))
local WIDE, HIGH, OPEN = 0.47, 0.29, 29 -- one cover, half the height, how far each half is lifted
local BACK, THICK = 0.055, 0.055 -- half of its back, how thick the covers are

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
		local lie, rise = math.cos(math.rad(OPEN)), math.sin(math.rad(OPEN))
		-- A place on the inside of a half: so far from the back, so high, so far over the cover.
		local function on(side: number, far: number, y: number, over: number): Vector3
			return to(side * (BACK + far * lie - over * rise), y, far * rise + over * lie)
		end
		-- Silver in the shade of the night, so that it stands beside pale pages and a cream collar.
		local grey = mix(c.metal, w.ink, 0.19)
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
					local goal = V(-1.2, 0.75, 3.8) * flat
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
					Move.spring(own, "shut", math.clamp(math.abs(s.jolt.Y) * 0.35 - 6, 0, 38), 13, 0.4, dt)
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
			-- The cover: silver, with a moon on it.
			local cover = Leaf.make({
				at = function(u, v)
					return on(side, u * (WIDE + 0.03) - 0.02, (0.5 - v) * 2 * (HIGH + 0.035) * side, 0)
				end,
				cells = { 2, 1 },
				thick = if w.far then 0.1 else THICK,
				colour = grey,
			})
			w:Put(cover, {
				name = "cover",
				finish = "matt",
				bind = own,
				far = true,
				line = 0.032,
				tones = {
					depth = 1,
					-- The half away from the light.
					drawn = function(x: number): number
						return MIDDLE.X - x
					end,
					tint = function(colour)
						return mix(colour, w.ink, 0.1)
					end,
				},
			})
			-- The moon on it.
			if not w.far then
				local turn = math.rad(-OPEN * side)
				local lean = CFrame.fromMatrix(on(side, 0.26, 0, -THICK / 2 - 0.006), -X, Y, -Z)
					* CFrame.Angles(0, turn, 0)
				local function print(line: any, colour: number, deep: number)
					w:Put(
						w.Shape.new():Add(
							Puff.make({ line = line, deep = deep, rim = 0.9, steps = {}, colour = colour }),
							lean
						),
						{ name = "emblem", finish = "night", bind = own, line = false, tones = false }
					)
				end
				-- A round field pressed into it, on its rim the light of a new moon.
				local circle = w.Shape.Outline.circle
				print(circle(0.135, 16), w.ink, 0.02)
				print(circle(0.118, 16), mix(c.metal, 0xFFFFFF, 0.35), 0.03)
				lean *= CFrame.new(-0.022, 0.02, 0)
				print(circle(0.096, 14), grey, 0.04)
			end
			-- Its pages, a soft pillow that swells towards the fold.
			w:Put(
				Leaf.make({
					at = function(u, v)
						local swell = 0.095 + 0.05 * math.sin(math.pi * math.clamp(u * 1.1 + 0.1, 0, 1))
						return on(side, u * (WIDE - 0.025), (0.5 - v) * 2 * HIGH * side, swell)
					end,
					cells = if w.far then { 2, 1 } else { 6, 1 },
					thick = 0.15,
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
							local far = 0.08 + u * (last - 0.08)
							local swell = 0.176
								+ 0.05
									* math.sin(math.pi * math.clamp(far / (WIDE - 0.025) * 1.1 + 0.1, 0, 1))
							return on(side, far, 0.26 - row * 0.105 + (0.5 - v) * 0.026 * side, swell)
						end,
						cells = { 3, 1 },
						thick = 0.012,
						colour = mix(c.second, c.main, 0.6),
					}),
					{ name = "writing", finish = "night", bind = own }
				)
			end
		end
		-- Its back, between the two covers.
		w:Put(
			Leaf.make({
				at = function(u, v)
					return to((u - 0.5) * 2 * (BACK + 0.012), (0.5 - v) * 2 * (HIGH + 0.035), -0.012)
				end,
				cells = { 1, 1 },
				thick = THICK,
				colour = mix(grey, w.ink, 0.2),
			}),
			{ name = "back", finish = "matt", bind = w.Bind.bone(bones[1]), line = 0.032, tones = false }
		)
		if not w.far then
			w:Put(
				Leaf.make({
					at = function(u, v)
						return on(1, u * (WIDE - 0.05), (0.5 - v) * 1.86 * HIGH, 0.24)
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
