--!native
--[[
	Deep Breath: a ruff of nine cushions of foil. For three beats it hangs round her neck, slack, with all its creases; then it fetches
	breath, one cushion after the other from behind to the front, and stands round her like a sun while the note lasts. As high as her
	chin, and never higher.
	For whoever beats Madame Aria: breath, then the long note. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Foil = require(Build.Foil)
local Small = require(Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, clamp = math.rad, math.sin, math.cos, math.abs, math.max, math.clamp

local MANY = 9
local BEAT = 5.2 -- seconds from one breath to the next

local function soft(t: number): number
	t = clamp(t, 0, 1)
	return t * t * (3 - 2 * t)
end

-- Where cushion i has its root, and which way it looks. The first is behind her, the others follow on both sides.
local function root(i: number): (Vector3, number)
	local a = 360 / MANY * (i - 1)
	return V(sin(rad(a)) * 0.4, 2.95, 0.03 + cos(rad(a)) * 0.36), a
end

return {
	id = "deepbreath",
	slot = "neck",
	name = "Deep Breath",
	tier = 4,
	channels = {},
	make = function(w)
		local far, Move = w.far, w.Move
		local gold, rose, silver = 0xFFC93F, 0xFF6FA6, 0xE7EBF7
		local points, from = {}, {}
		for i = 1, MANY do
			points[i], from[i] = root(i), 0
		end
		points[MANY + 1] = points[MANY] + V(0, 0.1, 0)
		local chain = w:Chain({
			name = "ruff",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = function(i, s)
				local _, a = root(i)
				local back = 1 - abs((a + 180) % 360 - 180) / 180 -- 1 behind her, 0 in front
				local joy = s.event == "cheer"
					or s.event == "star"
					or s.event == "gift"
					or s.event == "launch"
				local t = if joy and s.since < 2.6 then s.since + 2.5 else s.time % BEAT
				-- Three beats of nothing, the breath, the note, and out it goes.
				local full = soft((t - 2.6 - 0.35 * (1 - back)) / 0.42) - soft((t - 4.35) / 0.6)
				-- (On the shoulders there is less room to hang.)
				local slack = 47 - 21 * abs(sin(rad(a)))
				local goal = -slack * (1 - full) + 7 * full + clamp(s.jolt.Y * -0.05, -16, 10)
				local up = Move.spring(s.own, "u" .. i, goal, 15, 0.13, s.dt)
				-- While the note lasts it trembles.
				up += 1.6 * full * sin(s.time * 33 + i * 2) + 1.2 * (1 - full) * sin(s.time * 1.7 + i)
				local aside =
					Move.spring(s.own, "a" .. i, clamp(s.jolt.X * 0.04 - s.turn * 0.03, -8, 8), 9, 0.15, s.dt)
				local way = CFrame.Angles(0, rad(a), 0)
				return way
					* CFrame.Angles(rad(-clamp(up, -52, 10)), 0, rad(aside * (1 - full)))
					* way:Inverse()
			end,
		})
		for i = 1, MANY do
			local at, a = root(i)
			-- A drop with its broad end outside; three of them have the colour of the sun's cheeks.
			local cushion = Foil.pillow(
				w,
				function(angle)
					local up = sin(angle)
					return 0.27 + 0.11 * max(up, -0.2) + 0.035 * cos(angle * 2) * (if up > 0 then 0 else 1)
				end,
				0.125,
				{
					many = 12,
					few = 6,
					rings = if far then nil else { 0.66, 1 },
					colour = if i % 3 == 2 then rose else gold,
					weld = 0.035,
					edge = silver,
					step = 0.13,
				}
			)
			w:Put(
				-- (Modelled standing, looking to -Z; it lies down with its upper end away from her.)
				Small.move(
					w,
					cushion,
					CFrame.new(at)
						* CFrame.Angles(0, rad(a), 0)
						* CFrame.new(0, 0, 0.27)
						* CFrame.Angles(rad(90), 0, 0)
				),
				{
					name = "cushion",
					bind = w.Hair.pin(chain, i),
					home = "waist",
					finish = "satin",
					far = true,
					line = if far then false else 0.028,
					thin = false,
					tones = { tint = Foil.tone },
				}
			)
		end
		-- ── The band it is sewn to, silver, with the weld before and behind ──
		local band = w.Loft.make({
			{ 2.88, 0.41, 0.37, 0.42 },
			{ 2.91, 0.45, 0.41, 0.45 },
			{ 2.98, 0.43, 0.39, 0.42 },
			{ 3.02, 0.36, 0.33, 0.35 },
		}, { sides = if far then 7 else 16, crisp = 70, bottom = false, top = false, colour = silver })
		w:Put(band, {
			name = "band",
			bind = "body",
			home = "waist",
			finish = "satin",
			far = true,
			line = 0.026,
			thin = false,
			tones = { tint = Foil.tone },
		})
	end,
}
