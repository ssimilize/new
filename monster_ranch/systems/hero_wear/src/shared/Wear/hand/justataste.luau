--!native
--[[
	Just a Taste: a silver spoon as long as her leg and more. In it sleeps a small jellyfish on a mouthful of jelly. It rocks with
	her steps; when she uses the spoon it is thrown up, turns over once, and lands on its other side without waking.
	Page: design/hero/lands/jelly.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Jelly = require(script.Parent.Parent.Parent.Build.Jelly)
local V = Vector3.new
local sin, cos, min, max, sqrt = math.sin, math.cos, math.min, math.max, math.sqrt

local BOWL = V(0, 1.72, -0.06) -- the middle of the bowl; it is open to the front

return {
	id = "justataste",
	slot = "hand",
	name = "Just a Taste",
	set = "wobble",
	tier = 4,
	sound = "splat",
	channels = { "metal", "main", "hair", "tip", "glow" },
	make = function(w)
		local c, mix, Cut, Move, Field = w.colours, w.Colour.mix, w.Cut, w.Move, w.Field
		local far = w.far
		local held
		held = Held.new(w, {
			lean = 16,
			bones = { { at = BOWL + V(0, -0.12, -0.12) } },
			move = function(_, s)
				-- Rocks from side to side; thrown up it turns once around and comes down heavy.
				local up = Held.swell(s, 0.9)
				local rock = Move.spring(
					s.own,
					"rock",
					math.clamp(s.jolt.X * 0.06 + s.turn * 0.05, -16, 16) + 5 * sin(s.time * 1.4),
					9,
					0.12,
					s.dt
				)
				local squash =
					Move.spring(s.own, "y", math.clamp(-s.jolt.Y * 0.0012, -0.09, 0.09), 13, 0.13, s.dt)
				return CFrame.new(0, 0.75 * up + squash, -0.25 * up)
					* Move.turn(0, 0, rock + Held.round(s, 0.9, 1))
			end,
		})

		-- ── The spoon: a stem that swells towards its end, a shallow bowl that looks ahead ──
		local silver, dusk = c.metal, mix(c.metal, c.main, 0.42)
		held:Rod(silver, -1.32, 1.36, { 0.13, 0.12, 0.07, 0.062, 0.075, 0.1 }, {
			name = "stem",
			points = {
				V(0, -1.32, 0),
				V(0, -1.12, 0),
				V(0, -0.72, 0),
				V(0, 0.3, 0),
				V(0, 1.0, 0.02),
				V(0, 1.36, 0.03),
			},
			smooth = 2,
			sides = 8,
			finish = "satin",
			line = 0.028,
		})
		local function egg(k: number): any
			return function(x: number, y: number, z: number): number
				-- Broad below, narrower above, as a soup spoon is.
				local v = (y - BOWL.Y) / 0.6
				local wide = 0.44 * (1 - 0.13 * v)
				return (sqrt((x / wide) ^ 2 + v * v + ((z - BOWL.Z) / 0.3) ^ 2) - k) * 0.3
			end
		end
		local whole, hollow = egg(1), egg(0.84)
		local bowl = w.Skin.over(
			function(x: number, y: number, z: number): number
				return Field.smax(max(whole(x, y, z), -hollow(x, y, z + 0.03)), BOWL.Z - 0.04 - z, 0.03)
			end,
			{ -0.52, BOWL.Y - 0.68, BOWL.Z - 0.12, 0.52, BOWL.Y + 0.68, BOWL.Z + 0.36 },
			if far then 0.2 else 0.145,
			{
				colour = silver,
				rim = 1.35,
			}
		)
		if not far then
			-- The hollow is darker, and takes the colour of what lies in it.
			Cut.split(bowl, function(x, y, z)
				return 0.02 - hollow(x, y, z + 0.03) - max(0, z - BOWL.Z - 0.4)
			end, dusk)
			Cut.split(bowl, function(x, y, z)
				local a = math.atan2(x / 0.44, (y - BOWL.Y) / 0.6)
				if z < BOWL.Z + 0.05 or a > -0.5 or a < -2.1 then
					return -0.1
				end
				return 0.035 - math.abs(sqrt((x / 0.44) ^ 2 + ((y - BOWL.Y) / 0.6) ^ 2) - 0.72) * 0.4
			end, 0xFFFFFF)
		end
		held:Put(bowl, { name = "bowl", finish = "satin", far = true, line = 0.032, thin = false })

		-- ── The mouthful: a puddle of clear jelly in the hollow ──
		local wet =
			{ name = "mouthful", far = true, finish = "clear", line = false, tones = false, thin = false }
		local puddle = w.Loft.make({
			{ -0.1, 0.02 },
			{ -0.06, 0.3 },
			{ 0.02, 0.36 },
			{ 0.1, 0.3 },
			{ 0.14, 0.04 },
		}, { sides = if far then 6 else 14, crisp = 180, colour = c.main })
		wet.at = CFrame.new(BOWL + V(0, -0.14, -0.02)) * CFrame.Angles(math.rad(-90), 0, 0)
		held:Put(puddle, wet)

		-- ── The jellyfish, asleep: a bell with a face, five stubby arms, its cheek on the puddle ──
		local at = CFrame.new(BOWL + V(0.02, -0.03, -0.22)) * CFrame.Angles(math.rad(-10), 0, math.rad(24))
		local R = 0.27
		local body = w.Loft.make({
			{ -R * 0.42, R * 0.55 },
			{ -R * 0.5, R * 0.92 },
			{ -R * 0.34, R * 1.04 },
			{ R * 0.1, R * 0.99 },
			{ R * 0.55, R * 0.72 },
			{ R * 0.82, R * 0.32 },
			{ R * 0.88, R * 0.02 },
		}, { sides = if far then 7 else 16, crisp = 180, colour = c.hair })
		if not far then
			Cut.split(body, function(x, y, z)
				local a = math.atan2(x, -z)
				return -R * 0.3 + 0.03 * math.abs(sin(a * 4)) - y
			end, mix(c.tip, 0xFFFFFF, 0.25))
			Cut.split(body, function(x, y, z)
				return min(0.05 - sqrt((x + 0.09) ^ 2 + (y - 0.13) ^ 2 * 2), -z)
			end, 0xFFFFFF)
			for side = -1, 1, 2 do
				Cut.split(body, function(x, y, z)
					local u, v = x - side * 0.15, y + 0.035
					return if z > 0 then -0.1 else 0.032 - sqrt(u * u + v * v * 1.8)
				end, mix(c.tip, c.main, 0.4))
			end
			Held.face(w, body, { at = Vector2.new(0, 0.02), size = 0.27, eyes = "sleep", mouth = "smile" })
		end
		held:Put(
			body,
			{ name = "sleeper", at = at, finish = "satin", far = true, line = 0.028, thin = false },
			2
		)
		if not far then
			for i = -2, 2 do
				local x = i * 0.085
				local long = 0.2 + 0.05 * cos(i * 2.2)
				local arm = Jelly.bead(w, {
					V(x, -R * 0.36, 0.02),
					V(x * 1.2, -R * 0.4 - long * 0.5, -0.03 + 0.03 * sin(i * 2)),
					V(x * 1.25 + 0.03, -R * 0.4 - long, 0.0),
				}, false, 0.034, 5, mix(c.tip, 0xFFFFFF, 0.15))
				held:Put(arm, {
					name = "arm",
					at = at,
					finish = "satin",
					tones = false,
					line = 0.022,
					far = true,
					thin = false,
				}, 2)
			end
		end
	end,
}
