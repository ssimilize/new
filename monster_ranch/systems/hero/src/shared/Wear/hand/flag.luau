--!native
--[[
	For Dinner!: the banner of everybody who has ever fed Gulp. It streams from the pole the way the wind goes.
]]
local Held = require(script.Parent.Parent.Parent.Held)
local V = Vector3.new

return {
	id = "flag",
	slot = "hand",
	name = "For Dinner!",
	tier = 2,
	sound = "gust",
	channels = { "accent", "second" },
	make = function(w)
		local c, Shape, Move, Cut = w.colours, w.Shape, w.Move, w.Cut
		local far = w.far

		local PARTS = 5
		local WIDE, HIGH = 1.5, 0.92
		local bones = {}
		for i = 1, PARTS do
			bones[i] = { at = V((i - 1) / PARTS * WIDE, 1.62, 0), from = i }
		end
		local held = Held.new(w, {
			lean = 16,
			bones = bones,
			move = function(i, s)
				local own, t = s.own, s.time
				if i == 1 then
					-- Where the air goes, seen from above; without any it hangs to her side.
					local air = s.air
					local flat = math.sqrt(air.X * air.X + air.Z * air.Z)
					local goal = if flat > 3 then math.deg(math.atan2(-air.Z, air.X)) else 0
					own.goal = math.clamp(goal, -24, 72)
					return Move.turn(
						0,
						Move.spring(own, "yaw", own.goal, 5, 0.4, s.dt) + 5 * math.sin(t * 2.1),
						0
					)
				end
				local quick = 4.2 + math.min(s.speed, 24) * 0.42 + 16 * Held.swell(s, 1.5)
				own.phase = (own.phase or 0) + s.dt * quick / PARTS
				local much = 15 + i * 2.6 + 9 * Held.swell(s, 1.5)
				return Move.turn(
					0,
					much * math.sin(own.phase * 1.25 - i * 1.15),
					-1.5 * i * math.max(0, 1 - s.speed / 9)
				)
			end,
		})
		held:Rod(c.metal or 0xE9A85B, -0.95, 1.8, 0.05, { name = "pole" })
		held:Put(
			Shape.ball(V(0.2, 0.2, 0.2), if far then 2 else 4, 2):Paint(c.second),
			{ name = "knob", finish = "satin", line = 0.022, at = CFrame.new(0, 1.86, 0) }
		)
		local MID = V(WIDE * 0.47, 1.62 - HIGH / 2, 0)
		for i = 1, PARTS do
			local a, b = (i - 1) / PARTS, i / PARTS
			local cloth = Shape.sheet(1, 1, {
				cells = if far then { 1, 2 } else { 3, 6 },
				thick = 0.026,
				colour = c.accent,
				at = function(u, v)
					-- The last part is cut like a swallow's tail.
					local x = (a + (b - a) * u) * WIDE
					local y = 1.66 - v * HIGH
					if i == PARTS then
						x -= u * (0.5 - math.abs(v - 0.5)) * 0.62 * WIDE / PARTS * 1.4
					end
					return x + (if u == 0 and i > 1 then -0.012 else 0), y, 0
				end,
			})
			Cut.split(cloth, function(_, y)
				return math.max(y - 1.57, 1.66 - HIGH + 0.09 - y)
			end, c.second)
			-- A mouth full of teeth: who eats has it on the flag.
			local function mouth(grow: number)
				return function(x: number, y: number): number
					local u, v = (x - MID.X) / 0.46, (y - MID.Y) / 0.27
					return (1 - math.sqrt(u * u + v * v)) * 0.27 + grow
				end
			end
			Cut.split(cloth, mouth(0.035), w.ink)
			Cut.split(cloth, mouth(0), 0x8E1F45)
			Cut.split(cloth, function(x, y)
				local tooth = math.abs(((x - MID.X) / 0.15 + 0.5) % 1 - 0.5) * 0.15
				local from = math.abs(y - MID.Y) - 0.27 * math.sqrt(math.max(0, 1 - ((x - MID.X) / 0.46) ^ 2))
				return math.min(mouth(0)(x, y), from + 0.13 - tooth * 1.3)
			end, 0xFFFFFF)
			held:Put(
				cloth,
				{ name = "cloth", finish = "matt", far = true, line = 0.026, thin = false },
				i + 1
			)
		end
	end,
}
