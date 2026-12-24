--!native
--[[
	Tongues: drawn flames that lick out of the tips of burning hair: one grows, streams with the wind, tears off and is gone,
	and the next tip has its turn. Meshes with a dark rim like the hair itself, not particles: they stay on her at any speed.

		local tongues = Tongues.new(kit, spots, count, key, { rim, body, core })
		tongues:Step(dt, size, much)      size in studs; much 0..1: how many of them burn
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Move = require(ReplicatedStorage.Packages.Wear.Move)

local Tongues = {}
Tongues.__index = Tongues

function Tongues.new(kit: any, spots: { any }, count: number, key: string, tones: any): any
	local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
	local forms = {}
	for form = 1, 2 do
		local lean = if form == 1 then 0.34 else -0.28
		forms[form] = function()
			return Toon.thing(kit, key .. form, function(w)
				local card = Toon.card(w)
				card:Fill(Toon.grow(Toon.flame(lean, 1, 0.66), 0.045), tones.rim)
				card:Fill(Toon.flame(lean, 1, 0.66), tones.edge)
				card:Fill(Toon.flame(lean * 0.8, 0.74, 0.46), tones.body)
				card:Fill(Toon.flame(lean * 0.5, 0.44, 0.26), tones.core)
				return card.shape
			end, { line = 0, tones = false })
		end
	end
	local self = setmetatable({ kit = kit, Toon = Toon, spots = spots, list = {}, turn = 0 }, Tongues)
	for i = 1, if #spots > 0 then count else 0 do
		self.list[i] =
			{ thing = forms[i % 2 + 1](), n = i, at = i / count, long = 0.4 + 0.07 * (i % 4), size = 0 }
	end
	return self
end

function Tongues:Step(dt: number, size: number, much: number)
	local kit, spots, list = self.kit, self.spots, self.list
	local head = kit.hero:Head().Position
	local pace = if self.was and dt > 0 then (head - self.was) / dt else Vector3.zero
	self.was = head
	if pace.Magnitude > 200 then
		pace = Vector3.zero
	end
	self.pace = (self.pace or pace):Lerp(pace, 1 - math.exp(-dt * 10))
	local count = #list
	for i, one in list do
		one.at += dt / one.long
		if one.at >= 1 or not one.spot then
			one.at %= 1
			self.turn += 1
			one.n += 1
			one.spot = spots[math.floor(self.turn * 0.618034 % 1 * #spots) + 1]
			one.size = if i <= much * count + 0.5 then size * (0.78 + 0.22 * (one.n * 0.37 % 1) * 2) else 0
		end
		local p = one.at
		local big = one.size * (math.sin(math.pi * p) ^ 0.75) * (if p > 0.6 then 1.15 - 0.4 * p else 1)
		if big < 0.05 then
			one.thing:Hide()
			continue
		end
		local at = kit:Where(one.spot)
		-- Away from the head and up; the wind of her own way bends it.
		local out = (at - head) * Vector3.new(0.45, 0.25, 0.45)
		local up = Vector3.yAxis + out - self.pace * 0.05
		up = if up.Magnitude > 0.05 then up.Unit else Vector3.yAxis
		local side = 0.24 * Move.wave(kit.time * 8 + i * 2.1, i)
		local place = self.Toon.upright(kit, at + up * (big * 0.75 * p * p - 0.22 * big), up)
		one.thing:Put(
			place * CFrame.Angles(0, 0, side),
			Vector3.new(big * (1 - 0.25 * p), big * (0.9 + 0.5 * p), 1)
		)
	end
end

return Tongues
