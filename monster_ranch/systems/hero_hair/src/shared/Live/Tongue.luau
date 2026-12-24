--!native
--[[
	Tongue: the frog on her head has seen a fly. It buzzes nearer; the frog, half asleep, opens its eyes, and the tongue is there
	and back before anybody can say so. Then a gulp. Goes by the clock of the hat's bones. Wants the spot "mouth".
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Flier = require(script.Parent.Flier)
local Sense = require(script.Parent.Sense)

-- ROUND and AT are those of the eyes in Wear/hat/frogcap: they open at 7.52.
local Tongue = { budget = { particles = 12 }, ROUND = 11, AT = 7.62 }

function Tongue.start(kit: any): any
	local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
	local s: any = { Toon = Toon, mouth = kit:Spots("mouth")[1], fly = Flier.new(kit, "fly") }
	s.band = Toon.thing(kit, "head.tongue", function(w, c)
		local card = Toon.card(w)
		card:Fill({ -0.1, 0, 0.1, 0, 0.075, 1, -0.075, 1 }, Toon.ink(c))
		card:Fill({ -0.064, 0, 0.064, 0, 0.045, 1, -0.045, 1 }, 0xF2607E)
		return card.shape
	end, { line = 0, tones = false })
	s.tip = Toon.thing(kit, "head.tonguetip", function(w, c)
		local card = Toon.card(w)
		card:Fill(Toon.oval(0, 0, 0.19, 0.17, 0), Toon.ink(c))
		card:Fill(Toon.oval(0, 0, 0.15, 0.13, 0), 0xFF7E98)
		card:Fill(Toon.oval(-0.04, 0.05, 0.05, 0.035, 0), 0xFFD0DA)
		return card.shape
	end, { line = 0, tones = false })
	s.point = kit:Point()
	s.crumbs = kit:Spray(s.point, {
		sprite = "star",
		life = { 0.3, 0.6 },
		speed = { 1.5, 3 },
		size = { { 0, 0.3 }, { 1, 0 } },
		colour = { 0xFFFFFF, 0xC9EE8E },
		gravity = 4,
		n = 8,
	})
	return s
end

function Tongue.step(s: any, dt: number)
	local kit = s.kit
	if not s.mouth then
		return
	end
	local speed, _, lift = kit:Feel()
	local mouth = kit:Frame(s.mouth)
	local t = Sense.clock(kit) % Tongue.ROUND
	local quiet = speed < 9 and lift < 0.2
	local flies = quiet and t > 1.4 and t < Tongue.AT
	if flies then
		-- Wide rounds that become small ones, to her right side of the frog's nose.
		local near = math.clamp((t - 1.4) / 5, 0, 1)
		local wide = 1.7 - 1.05 * near
		local a = t * 3.4 + math.sin(t * 2.2)
		local goal = mouth
			* Vector3.new(
				1.15 - 0.3 * near + math.cos(a) * wide * 0.7,
				0.75 + math.sin(a * 1.3) * wide * 0.42,
				-0.5 - 0.35 * math.sin(a)
			)
		if t > Tongue.AT - 0.35 and s.fly.at then
			goal = s.fly.at -- it stops. A mistake.
		end
		s.fly:Step(dt, goal, { beat = 32, near = 9, size = 1.1 })
		s.prey = s.fly.at
	end
	-- Out, a moment, back with it.
	local out = 0
	if quiet and s.prey and t >= Tongue.AT - 0.07 and t < Tongue.AT + 0.24 then
		local u = t - Tongue.AT + 0.07
		out = if u < 0.07 then u / 0.07 elseif u < 0.13 then 1 else math.max(1 - (u - 0.13) / 0.16, 0)
	end
	if out > 0.04 then
		local from = mouth.Position
		local to = from:Lerp(s.prey, out)
		local way = to - from
		s.band._hidden, s.tip._hidden = false, false
		s.band:Put(s.Toon.upright(kit, from, way), Vector3.new(1.3, way.Magnitude, 1))
		s.tip:Put(s.Toon.upright(kit, to, way) * CFrame.new(0, 0, -0.03), 1)
		if t >= Tongue.AT then
			s.fly.at = to
			s.fly:Step(0, to, { beat = 0, size = 0.8 })
		end
	else
		s.band:Hide()
		s.tip:Hide()
		if not flies then
			s.fly:Hide()
		end
	end
	if
		Sense.once(s, "gulp", if quiet and s.prey then t - Tongue.AT - 0.24 else nil)
		and t < Tongue.AT + 0.5
	then
		s.point.CFrame = mouth
		s.crumbs:Burst(5)
		s.prey = nil
		Sense.sound(kit, "gulp", 0.35)
	end
end

return Tongue
