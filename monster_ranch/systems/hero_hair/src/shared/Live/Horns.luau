--!native
--[[
	Horns: heavy horns that smoulder: embers off their points while she flies, and in the awakening each burns like a torch.
	Wants two spots called "horn", the points.
]]

local Hop = require(script.Parent.Hop)
local Tongues = require(script.Parent.Tongues)

local Horns = { budget = { particles = 30 } }

function Horns.start(kit: any): any
	local c, mix = kit.colours, kit.mix
	local spots = kit:Spots("horn")
	local hot = c.glow or 0xFF8A2A
	return {
		fire = Tongues.new(kit, spots, if kit.own then 6 else 2, "head.horn", {
			rim = mix(hot, 0x5A0A2A, 0.6),
			edge = mix(hot, 0xD9321E, 0.35),
			body = mix(hot, 0xFFC23C, 0.4),
			core = 0xFFF6C4,
		}),
		embers = Hop.new(kit, spots, 3, {
			sprite = "spark",
			life = { 0.5, 1 },
			speed = { 0.6, 1.8 },
			size = { { 0, 0.26 }, { 1, 0 } },
			see = { { 0, 0 }, { 0.7, 0.1 }, { 1, 1 } },
			colour = { 0xFFE9A0, hot },
			from = "up",
			gravity = -1.4,
			glow = 1,
			n = 26,
		}),
	}
end

function Horns.step(s: any, dt: number)
	local kit = s.kit
	local speed, fall, lift = kit:Feel()
	local fast = math.clamp((math.max(speed, math.abs(fall)) - 10) / 24, 0, 1)
	s.embers:Step(dt, kit.strength * (0.12 + 1.6 * fast + 5 * lift))
	s.fire:Step(dt, (0.45 + 0.6 * lift) * kit.strength, if lift > 0.12 then lift else 0)
end

return Horns
