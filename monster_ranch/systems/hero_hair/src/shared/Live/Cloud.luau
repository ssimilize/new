--!native
--[[
	Cloud: a cloud for hair has weather. Wisps come off it, more in the flight; it rains when she is sad or has bumped into
	something; and when power comes, the sun does, and a rainbow stands over her head. Wants the spots "wisp" (its outside)
	and "under" (its lower side).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Hop = require(script.Parent.Hop)
local Sense = require(script.Parent.Sense)

local Cloud = { budget = { particles = 70 } }
local BOW = { 0xFF6B7A, 0xFFB04A, 0xFFE76A, 0x7EDB8A, 0x6FB8FF, 0xB08CFF }

function Cloud.start(kit: any): any
	local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
	local c, mix = kit.colours, kit.mix
	local wisps, under = kit:Spots("wisp"), kit:Spots("under")
	local s: any = { bow = 0, rain = 0 }
	s.wisps = Hop.new(kit, wisps, 9, {
		sprite = "puff",
		life = { 0.8, 1.5 },
		speed = { 0.2, 0.7 },
		size = { { 0, 0.25 }, { 0.4, 0.62 }, { 1, 0.8 } },
		see = { { 0, 0.5 }, { 0.3, 0.35 }, { 1, 1 } },
		colour = { 0xFFFFFF, mix(c.hair, c.tip, 0.3) },
		drag = 1.2,
		glow = 0.25,
		n = 24,
	})
	s.drops = Hop.new(kit, under, 34, {
		sprite = "drop",
		life = { 0.55, 0.75 },
		speed = { 0, 0.5 },
		size = { { 0, 0.18 }, { 1, 0.16 } },
		see = { { 0, 0.1 }, { 0.85, 0.15 }, { 1, 1 } },
		colour = 0x8FC4FF,
		gravity = 16,
		upright = true,
		glow = 0.3,
		n = 24,
	})
	s.arch = Toon.thing(kit, "head.rainbow", function(w)
		local card = Toon.card(w)
		for i, colour in BOW do
			local r, path, many = 2.75 - 0.13 * i, {}, 20
			for side = 1, -1, -2 do
				for k = 0, many do
					local a = math.rad(-88 + 176 * (if side > 0 then k else many - k) / many)
					table.insert(path, math.sin(a) * (r + side * 0.075))
					table.insert(path, math.cos(a) * (r + side * 0.075))
				end
			end
			card:Fill(path, colour)
		end
		return card.shape
	end, { line = 0, tones = false })
	return s
end

function Cloud.step(s: any, dt: number)
	local kit = s.kit
	local speed, fall, lift = kit:Feel()
	local fast = math.clamp((math.max(speed, math.abs(fall)) - 8) / 24, 0, 1)
	s.wisps:Step(dt, kit.strength * (0.07 + fast + 0.5 * lift))
	local sad = Sense.felt(kit, "fail", "bump", "cross")
	s.rain += ((if sad and sad > 0.3 and sad < 2.8 and lift < 0.2 then 1 else 0) - s.rain) * (1 - math.exp(
		-dt * 6
	))
	s.drops:Step(dt, if s.rain > 0.1 then s.rain * kit.strength else 0)
	-- After rain, and with power: the bow grows out of the cloud, stands, and goes back into it.
	local after = sad ~= nil and sad > 2.8 and sad < 5
	local goal = if after or lift > 0.25 then 1 else 0
	s.bow += (goal - s.bow) * (1 - math.exp(-dt * (if goal > 0 then 3.4 else 6)))
	if s.bow < 0.05 then
		s.arch:Hide()
	else
		local head = kit.hero:Head()
		local at = head * Vector3.new(0, 0.15, 0.9)
		local out = kit:Facing(at)
		s.arch._hidden = false
		s.arch:Put(
			CFrame.new(at) * out.Rotation,
			Vector3.new(s.bow, s.bow * (1 + 0.03 * math.sin(kit.time * 5)), 1) * kit.strength
		)
	end
end

return Cloud
