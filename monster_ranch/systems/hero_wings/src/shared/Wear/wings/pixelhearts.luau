--!native
--[[
	Likes: three hearts of large pixels on each side, big, middle, small. Standing they bob one after the other, as likes rise
	in a stream. In the flight each trio is a wing: it spreads, looks back at whoever flies behind her, and every stroke is a
	heartbeat: twice, quickly.
]]
local V = Vector3.new

-- o = the dark rim, x = pink, h = the light corner, d = the darker lower side
local HEART = {
	"..ooo...ooo..",
	".oxxxo.oxxxo.",
	"oxhhxxoxxxxxo",
	"oxhhxxxxxxxxo",
	"oxxxxxxxxxxxo",
	"oxxxxxxxxxxdo",
	".oxxxxxxxxdo.",
	"..oxxxxxxdo..",
	"...oxxxxdo...",
	"....oxxdo....",
	".....odo.....",
	"......o......",
}
-- From afar: large pixels, a dark layer and a pink one.
local PLAIN = {
	".xx.xx.",
	"xxxxxxx",
	"xxxxxxx",
	".xxxxx.",
	"..xxx..",
	"...x...",
}
-- where, height of a pixel, thickness; and in the flight
local PLACES = {
	{ V(1.88, 3.02, 0.96), 0.07, 0.6, V(2.45, 0.35, 1.3) },
	{ V(1.68, 2.1, 0.9), 0.049, 0.42, V(2.2, 0.2, 0.08) },
	{ V(1.62, 1.5, 0.84), 0.032, 0.27, V(1.72, 0.1, -0.72) },
}

return {
	id = "pixelhearts",
	slot = "wings",
	name = "Likes",
	set = "streamcat",
	tier = 3,
	channels = { "accent", "glow" },
	make = function(w)
		local c, mix, Move = w.colours, w.Shape.Colour.mix, w.Move
		local dark = w.Cut.shade(mix(c.accent, 0x5A0030, 0.45), 1)
		local COLOURS =
			{ o = dark, x = c.accent, h = mix(c.accent, 0xFFFFFF, 0.72), d = mix(c.accent, dark, 0.34) }
		local chains = {}
		for side = 1, -1, -2 do
			local points = {}
			for n, one in PLACES do
				points[n] = one[1] * V(side, 1, 1)
			end
			table.insert(points, V(1.6 * side, 1, 0.8))
			chains[side] = w:Chain({
				name = "likes",
				kind = "own",
				side = side,
				above = "waist",
				points = points,
				from = { 0, 0, 0 },
				move = function(i: number, s: any): CFrame
					local own, dt, flat, k, t = s.own, s.dt, s.flat, s.side, s.time
					local dive = math.clamp((s.sweep - 26) / 16, 0, 1) * flat
					local strong = s.beat / 24 * flat * (1 - dive)
					local one = PLACES[i]
					local rest = one[1]
					local stroke = Move.beat(s.phase - 0.5 * i) * strong
					-- A heartbeat: two quick knocks, then nothing.
					local knock = (s.phase / (2 * math.pi)) % 1
					local pump = (
						math.exp(-((knock - 0.12) / 0.05) ^ 2)
						+ 0.7 * math.exp(-((knock - 0.3) / 0.05) ^ 2)
					) * strong
					local goal = rest
					local fly = one[4] + V(0.3 * stroke, 1.9, 0.32 * stroke)
					fly = fly:Lerp(V(0.9 + 0.45 * (3 - i), 2.0, 1.15 - 0.62 * (i - 1)), dive)
					goal = rest:Lerp(fly, flat)
					goal += V(0, 0.07 * math.sin(t * 1.9 - i * 0.9) * (1 - 0.6 * flat), 0) + s.air * 0.004
					goal += V(0.06 * s.open, 0.04 * s.open * (3 - i), 0)
					local quick = 10 - i * 1.4
					local at = V(
						Move.spring(own, i * 3, goal.X - s.turn * 0.0035 * k, quick, 0.5, dt),
						Move.spring(own, i * 3 + 1, goal.Y, quick, 0.5, dt),
						Move.spring(own, i * 3 + 2, goal.Z, quick, 0.5, dt)
					)
					local off = (at - rest) * V(k, 1, 1)
					local tilt = Move.spring(own, "tilt" .. i, flat * (60 + 24 * dive), 9, 0.5, dt)
					local sway = 7 * math.sin(t * 1.3 - i) * (1 - flat)
					return CFrame.new(off + V(0, -0.22 * pump, 0))
						* Move.turn(tilt, 0, 0)
						* Move.turn(
							0,
							sway + k * 12 * (1 - 0.4 * flat),
							k * (3 * math.sin(t * 1.1 + i) + 10 * stroke)
						)
				end,
			})
		end
		local HEART = if w.far then PLAIN else HEART
		local wide, high = #HEART[1], #HEART
		for n, one in PLACES do
			local at, size, thick = one[1], one[2], one[3]
			local shape = w.Shape.new()
			-- One block for every run of pixels: the rim a little thinner than what it holds. A row is as deep as half its
			-- width: so it is a heart from the side as well, and never a card.
			local function depth(row: number): number
				local many = 0
				for x = 1, wide do
					many += if string.sub(HEART[row], x, x) == "." then 0 else 1
				end
				return 0.3 + 0.7 * many / wide
			end
			local function run(letter: string, group: string, deep: number)
				for row = 1, high do
					local line, x = HEART[row], 1
					while x <= wide do
						if string.find(group, string.sub(line, x, x), 1, true) then
							local from = x
							while x < wide and string.find(group, string.sub(line, x + 1, x + 1), 1, true) do
								x += 1
							end
							shape:Add(
								w.Shape
									.box(V((x - from + 1) * size, size, deep * depth(row)))
									:Paint(COLOURS[letter]),
								CFrame.new(
									at
										+ V(
											((from + x) / 2 - (wide + 1) / 2) * size,
											((high + 1) / 2 - row) * size,
											0
										)
								)
							)
						end
						x += 1
					end
				end
			end
			if w.far then
				size *= 13 / 7
				if n == 1 then
					size *= 1.12
					run("o", "x", thick * 0.5)
					size /= 1.12
				end
				run("x", "x", thick * 0.92)
			else
				run("o", "oxhd", thick * 0.7)
				run("x", "xh", thick * 0.92)
				run("d", "d", thick * 0.92)
				run("h", "h", thick)
			end
			w:Put(shape, {
				name = "heart",
				pair = true,
				finish = "night",
				far = true,
				sheet = false,
				thin = if w.far then false else nil,
				bind = function(x, _, _, to)
					to[1], to[2] = chains[if x > 0 then 1 else -1].bones[n], 1
					return 1
				end,
			})
		end
	end,
}
