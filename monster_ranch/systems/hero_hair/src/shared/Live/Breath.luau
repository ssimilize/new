--!native
--[[
	Breath: inside a helmet of glass one sees her breathe: a small cloud on the pane that comes and goes. Wants the spot "breath".
]]

local Breath = { budget = { particles = 14 } }

function Breath.start(kit: any): any
	local s: any = { spot = kit:Spots("breath")[1], point = kit:Point(), wait = 1 }
	s.cloud = kit:Spray(s.point, {
		sprite = "puff",
		life = { 0.9, 1.5 },
		speed = { 0.1, 0.35 },
		size = { { 0, 0.1 }, { 0.35, 0.27 }, { 1, 0.34 } },
		see = { { 0, 0.9 }, { 0.25, 0.5 }, { 0.6, 0.7 }, { 1, 1 } },
		colour = 0xFFFFFF,
		ride = true,
		glow = 0.4,
		n = 12,
	})
	return s
end

function Breath.step(s: any, dt: number)
	local kit = s.kit
	if not s.spot then
		return
	end
	kit:Put(s.point, kit:Frame(s.spot))
	local speed, fall, lift = kit:Feel()
	-- Whoever dives breathes fast.
	s.wait -= dt * (1 + math.clamp(math.max(speed, fall) / 22, 0, 2) + lift)
	if s.wait <= 0 then
		s.wait += 2.6
		s.cloud:Burst(4)
	end
end

return Breath
