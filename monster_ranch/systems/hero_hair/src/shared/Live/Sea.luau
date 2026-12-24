--!native
--[[
	Sea: hair that is a wave. It drips from its curls, leaves spray behind it in the flight, splashes when she lands, and stands
	as a fountain in the awakening. Wants the spots "drip" (ends of curls) and "crown" (the middle of the splash).
]]

local Hop = require(script.Parent.Hop)
local Sense = require(script.Parent.Sense)

local Sea = { budget = { particles = 90 } }

function Sea.start(kit: any): any
	local c, mix = kit.colours, kit.mix
	local drips, crown = kit:Spots("drip"), kit:Spots("crown")[1]
	local pale = mix(c.tip, 0xFFFFFF, 0.55)
	local s: any = { drips = drips, crown = crown, was = 0 }
	s.drops = Hop.new(kit, drips, 1.7, {
		sprite = "drop",
		life = { 0.7, 1 },
		speed = { 0, 0.2 },
		size = { { 0, 0.05 }, { 0.2, 0.26 }, { 1, 0.2 } },
		see = { { 0, 0 }, { 0.85, 0.05 }, { 1, 1 } },
		colour = { pale, c.tip },
		gravity = 13,
		upright = true,
		glow = 0.35,
		n = 6,
	})
	s.spray = Hop.new(kit, drips, 16, {
		sprite = "bubble",
		life = { 0.5, 1.1 },
		speed = { 0.4, 1.6 },
		size = { { 0, 0.14 }, { 0.4, 0.34 }, { 1, 0.42 } },
		see = { { 0, 0.1 }, { 0.7, 0.25 }, { 1, 1 } },
		colour = { 0xFFFFFF, pale },
		gravity = -0.5,
		drag = 1.5,
		turn = 40,
		glow = 0.4,
		n = 24,
	})
	s.point = kit:Point()
	s.jet = kit:Spray(s.point, {
		sprite = "drop",
		life = { 0.6, 1.05 },
		speed = { 7, 11 },
		size = { { 0, 0.32 }, { 0.6, 0.26 }, { 1, 0.05 } },
		see = { { 0, 0 }, { 0.8, 0.05 }, { 1, 1 } },
		colour = { 0xFFFFFF, c.tip },
		from = "up",
		spread = 24,
		gravity = 24,
		aim = true,
		glow = 0.4,
		n = 44,
	})
	return s
end

function Sea.step(s: any, dt: number)
	local kit = s.kit
	local speed, fall, lift = kit:Feel()
	local pace = math.max(speed, math.abs(fall))
	local fast = math.clamp((pace - 8) / 24, 0, 1)
	s.drops:Step(dt, kit.strength * (1 - fast))
	s.spray:Step(dt, kit.strength * math.max(fast, 0.5 * lift))
	if not s.crown then
		return
	end
	s.point.CFrame = CFrame.new(kit:Where(s.crown))
	-- She stops: the sea does not, at once.
	if s.was > 15 and pace < 6 then
		s.jet:Burst(14)
		Sense.sound(kit, "splash", 0.25)
		s.was = 0
	else
		s.was = math.max(pace, s.was - dt * 40)
	end
	if Sense.once(s, "glad", Sense.felt(kit, "star", "gift", "cheer", "launch")) then
		s.jet:Burst(8)
	end
	s.due = (s.due or 0) + dt * 40 * lift * kit.strength
	if s.due >= 2 then
		s.due -= 2
		s.jet:Burst(2)
	end
end

return Sea
