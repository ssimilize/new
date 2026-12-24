--!native
--[[
	Candle: a real little flame on the wick. It leans with the wind. A dive blows it out: it smokes, glimmers, clicks twice and
	lights itself again with a pop. In the awakening it stands tall. Wants one spot called "wick".
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Move = require(ReplicatedStorage.Packages.Wear.Move)

local Candle = { budget = { particles = 30 } }

function Candle.start(kit: any): any
	local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
	local c, mix = kit.colours, kit.mix
	local s: any =
		{ Toon = Toon, spot = kit:Spots("wick")[1], size = 1, out = false, wait = 0, lean = Vector3.zero }
	s.flame = Toon.thing(kit, "candle.flame", function(w, own)
		local card = Toon.card(w)
		card:Fill(Toon.grow(Toon.flame(0.1), 0.05), Toon.ink(own))
		card:Fill(Toon.flame(0.1), mix(c.tip, 0xFF7A2A, 0.5))
		card:Fill(Toon.flame(0.1, 0.72, 0.72), 0xFFC23C)
		card:Fill(Toon.flame(0.06, 0.42, 0.46), 0xFFF9D2)
		return card.shape
	end, { line = 0, tones = false })
	s.point = kit:Point()
	s.smoke = kit:Spray(s.point, {
		sprite = "puff",
		rate = 14,
		life = { 0.6, 1.1 },
		speed = { 0.8, 1.6 },
		size = { { 0, 0.1 }, { 1, 0.55 } },
		see = { { 0, 0.35 }, { 0.5, 0.55 }, { 1, 1 } },
		colour = 0xD9D2E6,
		from = "up",
		spread = 8,
		glow = 0.1,
	})
	s.smoke:Rate(0)
	s.sparks = kit:Spray(s.point, {
		sprite = "spark",
		life = { 0.2, 0.45 },
		speed = { 2, 5 },
		size = { { 0, 0.32 }, { 1, 0 } },
		see = { { 0, 0 }, { 0.8, 0.1 }, { 1, 1 } },
		colour = { 0xFFFFFF, 0xFFB03C },
		gravity = 8,
		glow = 1,
		n = 10,
	})
	if kit.own then
		s.light = kit:Light(s.point, { range = 8, strength = 0.7, colour = 0xFFB85A })
	end
	return s
end

-- When it tries to light itself, seconds after the wind is gone: a click, a click, and then it burns.
local TRIES = { 0.55, 0.95, 1.4 }

function Candle.step(s: any, dt: number)
	local kit = s.kit
	if not s.spot then
		return
	end
	local _, fall, lift = kit:Feel()
	local at = kit:Where(s.spot)
	local pace = if s.at and dt > 0 then (at - s.at) / dt else Vector3.zero
	if pace.Magnitude > 200 then
		pace = Vector3.zero
	end
	s.at = at
	s.point.CFrame = CFrame.new(at)
	if fall > 34 and not s.out then
		s.out, s.tries = true, 0
	end
	local goal = 1 + 0.75 * lift
	if s.out then
		goal = 0
		s.wait = if fall > 14 then 0 else s.wait + dt
		local nextTry = TRIES[s.tries + 1]
		if nextTry and s.wait >= nextTry then
			s.tries += 1
			if s.tries == #TRIES then
				s.out, s.size = false, 1.9
				s.sparks:Burst(8)
				if kit.own and kit.stage then
					kit.stage.Sound:Play("pop", { volume = 0.35 })
				end
			else
				s.sparks:Burst(2)
			end
		end
	end
	s.size += (goal - s.size) * (1 - math.exp(-dt * (if goal < s.size then 7 else 12)))
	s.smoke:Rate(if s.out then kit.strength else 0)
	s.lean += (pace - s.lean) * (1 - math.exp(-dt * 8))
	local up = Vector3.yAxis - s.lean * 0.055 + Vector3.new(0.1 * Move.wave(kit.time * 7, 3), 0, 0)
	local size = s.size * kit.strength
	if size < 0.05 then
		s.flame:Hide()
	else
		local flick = 0.1 * Move.wave(kit.time * 13, 1)
		s.flame:Put(
			s.Toon.upright(kit, at, up),
			Vector3.new(0.52 * (1 - flick), 0.78 * (1 + flick), 1) * size
		)
	end
	if s.light then
		s.light.Brightness = size * (0.7 + 0.15 * Move.wave(kit.time * 11, 2))
	end
end

return Candle
