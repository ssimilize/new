--!native
--[[
	Emergency Pudding: a lemon pudding on its plate, worn on the crown in case somebody is hungry. Grape sauce runs down it, and a
	spoonful is missing already. It wobbles a beat after her head; the cherry on it never sits still.
	Page: design/hero/lands/jelly.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Press = require(Build.Press)
local Small = require(Build.Small)
local Jelly = require(Systems.HeroWear.Build.Jelly)
local V = Vector3.new
local rad, sin, abs, min, max, sqrt = math.rad, math.sin, math.abs, math.min, math.max, math.sqrt

local SET = CFrame.new(0.13, 1.09, 0.05) * CFrame.Angles(rad(7), 0, 0) * CFrame.Angles(0, 0, rad(-11))
local HIGH = 0.58 -- of the pudding
local CHERRY = V(-0.08, HIGH + 0.15, 0.06)

-- (high: so far it may leave what it stands on. A cherry in the air above its pudding looked like a part that had come off.)
-- Leans after her head and swings over; the higher, the more: that is what the share below is for.
local function lean(much: number, quick: number, high: number): (any, any) -> CFrame
	return function(s, own)
		local dt, jolt = s.dt, s.jolt
		local x = math.clamp(jolt.X * 0.05 - s.turn * 0.05 + s.air.X * 0.2, -17, 17) * much
		local z = math.clamp(jolt.Z * 0.05 + s.air.Z * 0.2, -14, 17) * much
		x = Act.spring(own, "x", x, quick, 0.12, dt) + 1.2 * sin(s.time * 2.1)
		z = Act.spring(own, "z", z, quick, 0.12, dt) + 1.2 * sin(s.time * 1.7 + 1)
		local y =
			Act.spring(own, "y", math.clamp(-jolt.Y * 0.0011, -0.13 * much, high), quick * 1.2, 0.12, dt)
		return CFrame.new(0, y, 0) * CFrame.Angles(rad(z), 0, rad(x))
	end
end
local ACTS = {
	{ "hat", V(0.14, 0.95, 0.04), Act.loose({ much = 0.7 }) },
	{ "pudding", SET * V(0, 0.12, 0), lean(1, 9.5, 0.1), "hat" },
	{ "cherry", SET * (CHERRY - V(0, 0.12, 0)), lean(1.7, 14, 0.02), "pudding" },
}

return {
	id = "emergencypudding",
	slot = "hat",
	name = "Emergency Pudding",
	set = "wobble",
	tier = 3,
	channels = { "accent", "second", "main", "metal", "glow" },
	make = function(w)
		local act = Act.new(w, ACTS)
		local c, mix, Field, Cut = w.colours, w.Colour.mix, w.Field, w.Cut
		local far = w.far
		local back = SET:Inverse()
		Press(w, function(a, b, z)
			local p = back * V(a, b, z)
			if p.Y < -0.02 then
				return if p.Y < -0.2 then -1 else 0.1 - (0.8 - min(sqrt(p.X * p.X + p.Z * p.Z), 0.8)) * 2
			end
			return max(sqrt(p.X * p.X + p.Z * p.Z) - (0.86 - 0.5 * min(p.Y, 1)), p.Y - 0.9)
		end)
		local place = Small.at(w, V(0, 0, 0), SET)
		local home = w.M.head
		local function put(shape: any, name: string, o: any)
			local own = table.clone(place)
			own.name, own.far, own.bind = name, true, act.hat
			for k, v in o do
				own[k] = v
			end
			w:Put(shape, own)
		end
		local soft = if far
			then act.pudding
			else w.Bind.mix(act.hat, act.pudding, function(x: number, y: number, z: number): number
				return Act.soft((back * V(x - home.X, y - home.Y, z - home.Z)).Y / 0.5)
			end)

		-- ── The plate ──
		put(
			w.Loft.make({
				{ -0.1, 0.36 },
				{ -0.02, 0.4 },
				{ 0.0, 0.66 },
				{ 0.075, 0.86 },
				{ 0.11, 0.86 },
				{ 0.05, 0.68 },
				{ 0.035, 0.3 },
			}, {
				sides = if far then 9 else 16,
				crisp = 50,
				colour = function(i: number): number
					return if i == 4 then mix(c.metal, c.glow, 0.6) else c.metal
				end,
				bottom = true,
				top = true,
			}),
			"plate",
			{ line = 0.032, thin = false }
		)

		-- ── The pudding: a cone with a soft foot; a spoon has been in it, in front ──
		local cone = Field.column({
			{ 0.02, 0.56, 0.56, 0.56 },
			{ 0.1, 0.565, 0.565, 0.565 },
			{ 0.34, 0.49, 0.49, 0.49 },
			{ HIGH, 0.4, 0.4, 0.4 },
		}, 0.09)
		local function spoon(x: number, y: number, z: number): number
			return sqrt((x + 0.42) ^ 2 + ((y - 0.5) * 1.05) ^ 2 + (z + 0.34) ^ 2) - 0.27
		end
		local form = function(x: number, y: number, z: number): number
			-- (A drop of sauce lies on it: thicker there.)
			return max(cone(x, y, z), -spoon(x, y, z))
		end
		local custard = mix(c.accent, 0xFFF6D8, 0.3)
		local pudding = w.Skin.over(
			form,
			{ -0.66, -0.02, -0.66, 0.66, HIGH + 0.08, 0.66 },
			if far then 0.2 else 0.11,
			{ colour = custard, rim = 1.5 }
		)
		-- Sauce on top, down over the edge in runs of different length.
		local RUNS = { 0.2, 0.05, 0.27, 0.1, 0.33, 0.07, 0.17, 0.3, 0.09 }
		local function sauce(x: number, y: number, z: number): number
			local a = (math.atan2(x, -z) / (2 * math.pi) % 1) * #RUNS
			local i = math.floor(a)
			local t = a - i - 0.5
			local low = HIGH - 0.075 - RUNS[i + 1] * max(0, 1 - (t * 2.1) ^ 2) ^ 0.6
			return min(y - low, spoon(x, y, z) - 0.012)
		end
		local grape = c.second
		if not far then
			Cut.split(pudding, function(x, y, z)
				return sauce(x, y, z) + 0.02
			end, mix(custard, c.second, 0.75))
		end
		Cut.split(pudding, sauce, grape)
		if not far then
			-- The hollow of the spoon is lighter, with three small holes.
			Cut.split(pudding, function(x, y, z)
				return 0.02 - spoon(x, y, z)
			end, mix(custard, 0xFFFFFF, 0.5))
			Cut.split(pudding, function(x, y, z)
				if spoon(x, y, z) > 0.03 then
					return -0.1
				end
				local best = -0.1
				for _, p in { { -0.3, 0.4, 0.026 }, { -0.2, 0.52, 0.018 }, { -0.34, 0.28, 0.02 } } do
					best = max(best, p[3] - sqrt((x - p[1]) ^ 2 + (y - p[2]) ^ 2))
				end
				return best
			end, mix(custard, c.second, 0.35))
			-- Wet lights: one along the edge above, one on two of the runs.
			Cut.split(pudding, function(x, y, z)
				local a = math.deg(math.atan2(x, -z))
				local r = sqrt(x * x + z * z)
				local t = (a - 62) / 40
				local above = if abs(t) < 1 and y > HIGH - 0.1
					then 0.034 * sqrt(1 - t * t) - abs(r - 0.33)
					else -0.1
				local side = -0.1
				for _, one in { { 60, 0.33, 0.1 }, { 100, 0.4, 0.05 }, { -140, 0.34, 0.09 } } do
					side = max(
						side,
						0.022 - sqrt((rad(a - one[1]) * 0.5) ^ 2 + max(0, abs(y - one[2]) - one[3]) ^ 2)
					)
				end
				return max(above, side)
			end, 0xFFFFFF)
		end
		put(pudding, "pudding", {
			bind = soft,
			line = 0.032,
			finish = "satin",
			tones = {
				drawn = function(x: number, y: number, z: number): number
					local p = back * V(x - home.X, y - home.Y, z - home.Z)
					return max(-p.X - 0.2 - 0.3 * p.Z, 0.09 - p.Y) -- its left side and its foot
				end,
			},
		})

		-- ── The cherry ──
		local at = SET * CFrame.new(CHERRY)
		local ball = Small.at(w, at.Position, at.Rotation)
		local red = c.main
		local cherry = Small.ball(w, 0.17, red, { sides = 11, rows = 6, flat = 0.94 })
		if not far then
			Cut.split(cherry, function(x, y, z)
				return min(0.05 - sqrt((x - 0.06) ^ 2 + (y - 0.07) ^ 2), -z)
			end, 0xFFFFFF)
		end
		ball.name, ball.far, ball.bind, ball.line = "cherry", true, act.cherry, 0.03
		ball.finish = "satin"
		w:Put(cherry, ball)
		if not far then
			local stem = {}
			for i = 0, 5 do
				local t = i / 5
				stem[i + 1] = V(0.02 + 0.2 * t * t, 0.13 + 0.34 * t, -0.02 - 0.04 * sin(t * 3))
			end
			local own = Small.at(w, at.Position, at.Rotation)
			own.name, own.bind, own.line, own.thin, own.far = "stem", act.cherry, 0.026, false, true
			w:Put(Jelly.bead(w, stem, false, 0.026, 5, mix(c.glow, c.second, 0.45)), own)
		end
	end,
}
