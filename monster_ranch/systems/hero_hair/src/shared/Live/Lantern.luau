--!native
--[[
	Lantern: ears whose tips glow like paper lanterns: they breathe light, sparks rise from them, in the awakening they stand in
	fox fire. Wants two spots called "ear", the tips.
]]

local Hop = require(script.Parent.Hop)
local Tongues = require(script.Parent.Tongues)

local Lantern = { budget = { particles = 26 } }

function Lantern.start(kit: any): any
	local c, mix = kit.colours, kit.mix
	local spots = kit:Spots("ear")
	local hot = c.tip
	local s: any = {
		spots = spots,
		fire = Tongues.new(kit, spots, if kit.own then 6 else 2, "head.lantern", {
			rim = mix(hot, 0x4A0A3A, 0.6),
			edge = hot,
			body = mix(hot, 0xFFB03C, 0.6),
			core = 0xFFF6C4,
		}),
		sparks = Hop.new(kit, spots, 2.4, {
			sprite = "glow",
			life = { 0.9, 1.6 },
			speed = { 0.4, 1 },
			size = { { 0, 0.08 }, { 0.3, 0.2 }, { 1, 0 } },
			see = { { 0, 0.2 }, { 0.7, 0.15 }, { 1, 1 } },
			colour = { 0xFFF0B4, mix(hot, 0xFF9A3C, 0.4) },
			from = "up",
			gravity = -0.8,
			glow = 1,
			n = 24,
		}),
	}
	if kit.own then
		s.lamp = kit:Point()
		s.light = kit:Light(s.lamp, { range = 7, strength = 0.5, colour = mix(hot, 0xFFB03C, 0.5) })
	end
	return s
end

function Lantern.step(s: any, dt: number)
	local kit = s.kit
	local speed, fall, lift = kit:Feel()
	local fast = math.clamp((math.max(speed, math.abs(fall)) - 10) / 24, 0, 1)
	s.sparks:Step(dt, kit.strength * (0.5 + 2 * fast + 4 * lift))
	s.fire:Step(dt, (0.5 + 0.5 * lift) * kit.strength, if lift > 0.12 then lift else 0)
	if s.light and #s.spots == 2 then
		kit:Put(s.lamp, CFrame.new((kit:Where(s.spots[1]) + kit:Where(s.spots[2])) / 2))
		s.light.Brightness = kit.strength * (0.45 + 0.15 * math.sin(kit.time * 2.2) + 1.4 * lift)
	end
end

return Lantern
