--!native
--[[
	Catch Me: the scarf of her first shower of stars. A small comet has not noticed that it has arrived: it goes round and round her neck,
	and when she runs it runs faster. The scarf is the night it came through, with every stroke still in it.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Scarf = require(Build.Scarf)
local Weather = require(Build.Weather)
local Small = require(Systems.HeroHair.Build.Small)
local Sweep = require(Systems.HeroWings.Build.Sweep)
local V = Vector3.new
local abs, sin, cos, rad, floor, max, min, sqrt =
	math.abs, math.sin, math.cos, math.rad, math.floor, math.max, math.min, math.sqrt

local MID, R = V(0, 2.93, 0), 0.92

return {
	id = "cometscarf",
	slot = "neck",
	name = "Catch Me",
	tier = 4,
	channels = {},
	make = function(w)
		local night, blue, fire = 0x2A3BB0, 0x4D6BFF, 0xFFB347
		local s = Scarf.new(w, { stiff = 0.12, wind = 1.5, heavy = 0.35 })
		s:Roll({
			cloth = { 0x3346C4, night },
			crease = 0x141B5C,
			paint = {
				{
					function(a, v, _, _, _, index)
						local p = ((a + index * 17) % 40 - 20) * 0.0095
						local q = (v - 20 - 34 * sin(floor((a + index * 17) / 40) * 2.3)) * 0.0028
						return 0.026 - sqrt(abs(p)) * 0.11 - sqrt(abs(q)) * 0.11 + 0.012
					end,
					0xFFFFFF,
				},
			},
		})
		for n = 1, 2 do
			local paint: { any } = {
				{
					-- It gets lighter towards its end, in tongues.
					function(e, d)
						return 0.62 - e + 0.16 * sin(d * 24 + n)
					end,
					blue,
					true,
				},
				{
					function(e, d)
						return 0.3 - e + 0.12 * sin(d * 24 + n + 0.6)
					end,
					0x9DC0FF,
					true,
				},
			}
			-- The strokes: sharp behind, a bright head in front.
			for i, one in
				{
					{ 0.5, 0.12, 0.75 },
					{ 0.95, -0.1, 0.62 },
					{ 1.45, 0.07, 0.6 },
					{ 0.32, -0.04, 0.4 },
					{ 1.9, -0.06, 0.4 },
				}
			do
				table.insert(paint, {
					function(e, d)
						local t = (one[1] + one[3] - e) / one[3]
						return if t < 0 or t > 1 then -1 else 0.022 * t - abs(d - one[2])
					end,
					if i % 2 == 0 then 0xFFF3C4 else fire,
				})
			end
			s:Tail(n, {
				cloth = night,
				wide = function(u)
					return (if n == 1 then 0.5 else 0.42) * min(1, 0.25 + (1 - u) * 3.4)
				end,
				at = function(u, v)
					-- Three points.
					local k = max(0, (u - 0.76) / 0.24)
					return k
						* (if abs(v - 0.5) < 0.1 then 0.42 elseif v < 0.02 or v > 0.98 then 0.12 else -0.2),
						0
				end,
				cells = if w.far then nil else { { 0, 0.12, 0.25, 0.38, 0.52, 0.65, 0.76, 0.88, 1 }, 4 },
				paint = paint,
				folds = false,
			})
		end
		s:Pin("comet", 24)

		-- ── The comet ──
		local home = MID + V(-R, 0, 0)
		local chain = w:Chain({
			name = "comet",
			kind = "own",
			above = "waist",
			points = { MID, MID + V(0, 0.2, 0) },
			move = function(i, state)
				if i > 1 then
					return CFrame.identity
				end
				local own, dt = state.own, math.min(state.dt, 0.1)
				own.pace = w.Move.spring(
					own,
					"p",
					95 + min(state.speed or 0, 26) * 9 + 260 * (state.lift or 0),
					3,
					0.8,
					state.dt
				)
				own.turn = ((own.turn or 0) + own.pace * dt) % 360
				-- Aslant: low before her chin, high behind her.
				return CFrame.Angles(rad(9), 0, rad(-6)) * CFrame.Angles(0, rad(own.turn), 0)
			end,
		})
		local bone = w.Hair.pin(chain, 1)
		local function put(shape: any, name: string, more: any)
			local own = { name = name, bind = bone, home = "waist", tones = false, thin = false, far = false }
			for key, v in more do
				(own :: any)[key] = v
			end
			w:Put(shape, own)
		end
		local head =
			w.Shape.new():Add(Small.ball(w, 0.12, 0xFFF1C0, { sides = 10, rows = 6 }), CFrame.new(home))
		put(head, "comet", { far = true, line = 0.028, finish = "matt" })
		if w.far then
			return
		end
		-- (It turns the way of the clock's hands backwards: its tails lie behind it on the circle.)
		for i, one in { { 74, 0.1, 0, fire }, { 50, 0.055, 0.07, 0xFFF3C4 }, { 56, 0.05, -0.075, 0xFF7A4A } } do
			local path = {}
			for k = 0, 6 do
				local a = rad(-one[1] * k / 6)
				path[k + 1] = MID + V(-cos(a) * R, one[3] * (1 - 0.5 * k / 6) + 0.03 * sin(k + i), sin(a) * R)
			end
			put(
				Sweep.make({
					path = path,
					wide = { one[2], one[2] * 0.9, one[2] * 0.6, one[2] * 0.3, 0.004 },
					sides = 5,
					rings = 9,
					ends = { 0, 0 },
					colour = one[4],
				}),
				"blaze",
				{ finish = "flame", line = false }
			)
		end
		local _ = Weather
	end,
}
