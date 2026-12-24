--!native
--[[
	Just a Taste: a silver spoon as long as her leg and more. In it sleeps a small jellyfish on a mouthful of jelly, its cheek on
	the rim and its arms hanging out in front, so that whoever meets her sees who it is (from ahead it was a scoop of ice cream). It rocks
	with her steps; when she uses the spoon it is thrown up, turns over once, and lands as it lay without waking.
	Page: design/hero/lands/jelly.md.
]]
local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Held = require(ReplicatedStorage.Systems.Hero.Held)
local Jelly = require(script.Parent.Parent.Parent.Build.Jelly)
local V = Vector3.new
local sin, cos, min, sqrt = math.sin, math.cos, math.min, math.sqrt

local TURN = math.rad(42) -- so far from the end of the spoon towards her right it looks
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
		local c, mix, Cut, Move = w.colours, w.Colour.mix, w.Cut, w.Move
		local far = w.far
		local held
		held = Held.new(w, {
			lean = 32, -- away from her skirt, which is wide
			bones = { { at = BOWL + V(0, -0.12, 0.12) } },
			move = function(_, s)
				-- Rocks from side to side; thrown up it turns once around and comes down heavy.
				local up = Held.swell(s, 0.9)
				local rock = Move.spring(
					s.own,
					"rock",
					math.clamp(s.jolt.X * 0.06 + s.turn * 0.05, -9, 9) + 4 * sin(s.time * 1.4),
					9,
					0.12,
					s.dt
				)
				local squash =
					Move.spring(s.own, "y", math.clamp(-s.jolt.Y * 0.0012, -0.09, 0.09), 13, 0.13, s.dt)
				return CFrame.new(0, 0.75 * up + squash, 0.25 * up)
					* Move.turn(0, 0, rock + Held.round(s, 0.9, 1))
			end,
		})

		-- ── The spoon: a stem that swells towards its end, a shallow bowl. She holds it tipped ahead, so it opens towards her ──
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
		-- One wall, turned like a cup: up the outside, over the rim, down into the hollow. (It looks up here and is laid over towards her.)
		local rows = {}
		for i, row in
			{
				{ -0.3, 0.08 },
				{ -0.285, 0.36 },
				{ -0.2, 0.7 },
				{ -0.08, 0.94 },
				{ 0.03, 1 },
				{ 0.055, 0.965 },
				{ 0.03, 0.9 },
				{ -0.07, 0.76 },
				{ -0.17, 0.45 },
				{ -0.2, 0.05 },
			}
		do
			-- Broad below, narrower above, as a soup spoon is.
			rows[i] = { row[1], 0.44 * row[2], 0.62 * row[2], 0.56 * row[2] }
		end
		local bowl = w.Loft.make(rows, {
			sides = if far then 8 else 18,
			crisp = 180,
			-- The hollow is darker, and takes the colour of what lies in it.
			colour = function(row)
				return if row >= 7 then dusk else silver
			end,
		})
		if not far then
			Cut.split(bowl, function(x, y, z)
				local a = math.atan2(x / 0.44, z / 0.6)
				local r = sqrt((x / 0.44) ^ 2 + (z / 0.6) ^ 2)
				return if y > -0.06 or a < 0.5 or a > 2.1 then -0.1 else 0.03 - math.abs(r - 0.72) * 0.4
			end, 0xFFFFFF)
		end
		-- (-Z of the cup is the end of the bowl away from the stem.)
		local ahead = CFrame.new(BOWL) * CFrame.fromMatrix(Vector3.zero, V(1, 0, 0), V(0, 0, 1), V(0, -1, 0))
		held:Put(
			bowl,
			{ name = "bowl", at = ahead, finish = "satin", far = true, line = 0.032, thin = false }
		)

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
		wet.at = CFrame.new(BOWL + V(0, -0.14, 0.02)) * CFrame.Angles(math.rad(90), 0, 0)
		held:Put(puddle, wet)

		-- ── The jellyfish, asleep: a bell with a face, its cheek on the rim, five arms over it ──
		-- (Over the end of the spoon and to her right is where people stand who look at her.)
		local AHEAD, BESIDE = V(sin(TURN), cos(TURN), 0), V(cos(TURN), -sin(TURN), 0)
		local UP = V(0, 0, 1)
		local crown = (UP + AHEAD * 0.34).Unit
		local at = CFrame.fromMatrix(BOWL + AHEAD * 0.17 + UP * 0.29, BESIDE, crown, BESIDE:Cross(crown))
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
				local long = 0.34 + 0.09 * cos(i * 2.2)
				local own = BOWL + BESIDE * (i * 0.095)
				local rim = 0.56 - 0.022 * i * i
				local arm = Jelly.bead(w, {
					own + AHEAD * (rim - 0.3) + UP * 0.17,
					own + AHEAD * (rim - 0.02) + UP * 0.14,
					own + AHEAD * (rim + 0.06) + UP * -0.04 + BESIDE * (0.02 * sin(i * 2)),
					own + AHEAD * (rim + 0.03) + UP * (0.1 - long) + BESIDE * (0.03 * i),
				}, false, 0.036, 6, mix(c.tip, 0xFFFFFF, 0.15))
				held:Put(arm, {
					name = "arm",
					at = CFrame.identity,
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
