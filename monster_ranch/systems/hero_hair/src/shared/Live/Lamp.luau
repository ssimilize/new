--!native
--[[
	Lamp: the ceiling light on her head: it hums and flickers, and a moth has fallen in love with it. Wants the spots "lamp" (its
	middle, below) and "corner".
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Flier = require(script.Parent.Flier)
local Move = require(ReplicatedStorage.Packages.Wear.Move)

local Lamp = { budget = { particles = 0 }, WIDE = 1.36, TURN = CFrame.identity }

-- When the light is off, in a round of so many seconds.
local ROUND = 8.3
local OFF = { { 3.1, 3.16 }, { 3.24, 3.27 }, { 3.5, 3.74 }, { 3.8, 3.83 }, { 7.4, 7.45 } }

function Lamp.start(kit: any): any
	local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
	local c, mix = kit.colours, kit.mix
	local s: any = { spot = kit:Spots("lamp")[1], corner = kit:Spots("corner")[1] }
	local wide = Lamp.WIDE
	s.dark = Toon.thing(kit, "head.lampoff", function(w)
		local card = Toon.card(w)
		card:Fill({ -wide, -wide, wide, -wide, wide, wide, -wide, wide }, mix(c.glow, 0x4A4436, 0.72))
		for side = -1, 1, 2 do
			local u = side * 0.62
			card:Fill(
				{ u - 0.2, -wide, u + 0.2, -wide, u + 0.2, wide, u - 0.2, wide },
				mix(c.glow, 0x4A4436, 0.52)
			)
		end
		return card.shape
	end, { line = 0, tones = false })
	s.moth = Flier.new(kit, "moth")
	if kit.own then
		s.lamp = kit:Point()
		s.light = kit:Light(s.lamp, { range = 9, strength = 0.8, colour = c.glow })
	end
	return s
end

function Lamp.step(s: any, dt: number)
	local kit = s.kit
	if not s.spot then
		return
	end
	local time = kit.time
	local speed, _, lift = kit:Feel()
	local t, off = time % ROUND, false
	for _, one in OFF do
		off = off or (t > one[1] and t < one[2])
	end
	-- Power: it cannot take it.
	if lift > 0.3 then
		off = math.sin(time * 47) + math.sin(time * 31) > 1.1
	end
	local frame = kit:Frame(s.spot) * Lamp.TURN
	if off then
		s.dark._hidden = false
		s.dark:Put(frame * CFrame.new(0, 0, -0.02))
	else
		s.dark:Hide()
	end
	if s.light then
		kit:Put(s.lamp, frame * CFrame.new(0, 0, -0.5))
		s.light.Brightness = if off
			then 0.05
			else (0.8 + 1.6 * lift + 0.04 * Move.wave(time * 40, 1)) * kit.strength
	end
	-- The moth: round and round, then it sits down on a corner for a while. In the wind it hangs on.
	local rest = (time % 13 > 9.6 or off) and speed < 10
	local a = time * 2.1 + 0.6 * math.sin(time * 1.3)
	local goal = if rest and s.corner
		then kit:Where(s.corner, Vector3.new(0, 0.12, 0))
		else (frame * CFrame.new(math.cos(a) * 2, math.sin(a) * 2, -0.35 - 0.4 * math.sin(time * 2.9))).Position
	s.moth:Step(dt, goal, {
		beat = if rest then 5 else 26 + speed * 0.4,
		near = if speed > 10 then 9 else 4.5,
		rest = rest,
		size = 1.25,
	})
end

return Lamp
