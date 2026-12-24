--!native
--[[
	Visor: a light that runs to and fro along the upper rim of the visor, and two lines of light behind the pods when she is fast.
	Wants the spots "rim" (from her left to her right) and "pod" (two).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Streak = require(script.Parent.Streak)

local trails = Streak({ spot = "pod", colour = "glow", tip = "main", width = 0.26, life = 0.6, from = 12 })
local Visor = { budget = { particles = 0 } }

function Visor.start(kit: any): any
	local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
	local glow = kit.colours.glow
	local s: any = { rim = kit:Spots("rim"), pods = trails.start(kit), dots = {} }
	s.pods.kit = kit
	for i = 1, 4 do
		s.dots[i] = Toon.thing(kit, "head.visor" .. i, function(w)
			local card = Toon.card(w)
			card:Fill(Toon.oval(0, 0, 0.2, 0.085, 0), kit.mix(glow, 0xFFFFFF, 0.25))
			card:Fill(Toon.oval(0, 0, 0.13, 0.045, 0), 0xFFFFFF)
			return card.shape
		end, { line = 0, tones = false })
	end
	return s
end

function Visor.step(s: any, dt: number)
	local kit, rim = s.kit, s.rim
	trails.step(s.pods, dt)
	if #rim < 2 then
		return
	end
	local speed, _, lift = kit:Feel()
	s.at = (s.at or 0) + dt * (0.55 + 0.02 * speed + 1.4 * lift)
	for i, dot in s.dots do
		-- The first is the lamp, the others are what the eye keeps of it.
		local t = math.abs((s.at - (i - 1) * 0.045) % 2 - 1)
		t = t * t * (3 - 2 * t)
		local f = t * (#rim - 1)
		local k = math.min(math.floor(f), #rim - 2)
		local at = kit:Where(rim[k + 1]):Lerp(kit:Where(rim[k + 2]), f - k)
		local out = kit:Frame(rim[k + 1]).Rotation
		dot._hidden = false
		dot:Put(
			CFrame.new(at) * out * CFrame.Angles(0, math.rad(-(k - (#rim - 1) / 2) * 12), 0),
			(1 - 0.21 * (i - 1)) * (0.8 + 0.6 * lift) * kit.strength
		)
	end
end

return Visor
