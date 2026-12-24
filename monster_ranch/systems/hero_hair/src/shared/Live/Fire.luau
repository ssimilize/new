--!native
--[[
	Fire: what hair that burns does. Flames lick out of its tips, embers rise from it and stay behind her in the flight. In the dive
	it burns low and smokes; when she pulls out of it, it roars up again. In the awakening it roars all the time.
	Wants spots called "tip".
]]

local Hop = require(script.Parent.Hop)
local Tongues = require(script.Parent.Tongues)
local Move = require(game:GetService("ReplicatedStorage").Packages.Wear.Move)

local Fire = { budget = { particles = 110 } }

function Fire.start(kit: any): any
	local c, mix = kit.colours, kit.mix
	local tips = kit:Spots("tip")
	local bright = mix(c.hair, 0xFFF6C0, 0.6)
	local s: any = { low = 0, roar = 0 }
	s.flames = Tongues.new(kit, tips, if kit.own then 10 else 4, "fire.tongue", {
		rim = mix(c.tip, 0x2A0614, 0.5),
		edge = c.tip,
		body = c.hair,
		core = bright,
	})
	s.embers = Hop.new(kit, tips, 7, {
		sprite = "glow",
		life = { 0.7, 1.5 },
		speed = { 0.8, 2.6 },
		size = { { 0, 0.24 }, { 0.7, 0.16 }, { 1, 0 } },
		see = { { 0, 0 }, { 0.75, 0.1 }, { 1, 1 } },
		colour = { bright, c.tip },
		from = "up",
		spread = 50,
		gravity = -2.4,
		drag = 0.7,
		glow = 1,
		n = 24,
	})
	s.smoke = Hop.new(kit, tips, 18, {
		sprite = "puff",
		life = { 0.5, 0.9 },
		speed = { 0.4, 1.2 },
		size = { { 0, 0.2 }, { 1, 0.75 } },
		see = { { 0, 0.55 }, { 0.4, 0.6 }, { 1, 1 } },
		colour = mix(c.tip, 0x3A3044, 0.8),
		from = "up",
		spread = 30,
		glow = 0,
	})
	if kit.own then
		s.lamp = kit:Point()
		s.light = kit:Light(s.lamp, { range = 9, strength = 0.8, colour = c.hair })
	end
	return s
end

function Fire.step(s: any, dt: number)
	local kit = s.kit
	local speed, fall, lift = kit:Feel()
	local dive = math.clamp((fall - 26) / 30, 0, 1)
	local before = s.low
	s.low += (dive - s.low) * (1 - math.exp(-dt * (if dive > s.low then 5 else 11)))
	if before > 0.5 and s.low <= 0.5 then
		s.roar = 1
	end
	s.roar = math.max(s.roar - dt / 0.9, 0)
	local on = kit.strength
	local great = math.max(s.roar, math.clamp(lift * 1.6 - 0.2, 0, 1))
	local flight = math.clamp(math.max(speed, -fall) / 30, 0, 1)
	s.flames:Step(
		dt,
		on * (0.62 + 0.75 * great) * (1 - 0.6 * s.low),
		(0.7 + 0.3 * math.max(great, flight)) * (1 - 0.6 * s.low)
	)
	s.embers:Step(dt, on * (1 - s.low) * (1 + 2.4 * flight + 2 * great))
	s.smoke:Step(dt, on * math.max(s.low - 0.3, 0))
	if s.light then
		kit:Put(s.lamp, kit.hero:Head() * CFrame.new(0, 1.2, 0))
		s.light.Brightness = on * (0.8 + 0.22 * Move.wave(kit.time * 9, 1) + 1.6 * great) * (1 - 0.75 * s.low)
	end
end

return Fire
