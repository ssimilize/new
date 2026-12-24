--!native
--[[
	Tongues: drawn flames that lick out of the tips of burning hair: one grows, streams with the wind, tears off and is gone,
	and the next tip has its turn. Meshes with a dark rim like the hair itself, not particles: they stay on her at any speed.

		local tongues = Tongues.new(kit, spots, count, key, { rim, body, core }, { lick = true, sink = 0.22 })
		tongues:Step(dt, size, much, calm)      size in studs; much 0..1: how many of them burn; calm 0..1: upright, whatever the wind does
		lick: a flame with a second, small tongue. sink: how deep (of its size) its foot sits in the tip it burns on.
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Brush = require(ReplicatedStorage.Packages.Wear.Brush)
local Move = require(ReplicatedStorage.Packages.Wear.Move)

-- A flame that licks: one long tongue that swings to and fro, a small one beside it.
local function lick(lean: number, tall: number, wide: number): { any }
	local s = if lean < 0 then -1 else 1
	local points = {}
	for _, p in
		{
			{ 0, 0 },
			{ 0.3, 0.05 },
			{ 0.5, 0.2 },
			{ 0.46, 0.36 },
			{ 0.5, 0.5 },
			{ 0.66, 0.66 }, -- the small tongue
			{ 0.4, 0.58 },
			{ 0.24, 0.52 },
			{ 0.16, 0.66 },
			{ 0.22, 0.82 },
			{ 0.44, 1 }, -- the long one
			{ 0.06, 0.88 },
			{ -0.14, 0.7 },
			{ -0.26, 0.52 },
			{ -0.46, 0.36 },
			{ -0.46, 0.2 },
			{ -0.28, 0.05 },
		}
	do
		table.insert(points, { p[1] * wide * s * tall + 0.3 * lean * p[2] ^ 2, p[2] * tall })
	end
	return points
end

local Tongues = {}
Tongues.__index = Tongues

function Tongues.new(kit: any, spots: { any }, count: number, key: string, tones: any, o: any?): any
	local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
	local licks = o ~= nil and o.lick == true
	local function outer(lean: number): { number }
		return if licks then Brush.smooth(lick(lean, 1, 0.66), true, 3) else Toon.flame(lean, 1, 0.66)
	end
	local forms = {}
	for form = 1, 2 do
		local lean = if form == 1 then 0.34 else -0.28
		forms[form] = function()
			return Toon.thing(kit, key .. form, function(w)
				local card = Toon.card(w)
				card:Fill(Toon.grow(outer(lean), 0.045), tones.rim)
				card:Fill(outer(lean), tones.edge)
				card:Fill(Toon.flame(lean * 0.8, 0.74, 0.46), tones.body)
				card:Fill(Toon.flame(lean * 0.5, 0.44, 0.26), tones.core)
				return card.shape
			end, { line = 0, tones = false })
		end
	end
	local self = setmetatable({
		kit = kit,
		Toon = Toon,
		spots = spots,
		list = {},
		turn = 0,
		sink = o and o.sink or 0.22,
		tall = o and o.tall or 1,
		slim = o and o.slim or 1,
	}, Tongues)
	for i = 1, if #spots > 0 then count else 0 do
		self.list[i] =
			{ thing = forms[i % 2 + 1](), n = i, at = i / count, long = 0.4 + 0.07 * (i % 4), size = 0 }
	end
	return self
end

function Tongues:Step(dt: number, size: number, much: number, calm: number?)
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
		local still = 1 - 0.85 * (calm or 0)
		local out = (at - head) * Vector3.new(0.45, 0.25, 0.45) * (0.4 + 0.6 * still)
		local up = Vector3.yAxis + out - self.pace * (0.05 * still)
		up = if up.Magnitude > 0.05 then up.Unit else Vector3.yAxis
		local side = 0.24 * Move.wave(kit.time * 8 + i * 2.1, i)
		local place =
			self.Toon.upright(kit, at + up * (big * (0.75 - self.sink) * p * p - self.sink * big), up)
		one.thing:Put(
			place * CFrame.Angles(0, 0, side),
			Vector3.new(big * (1 - 0.25 * p) * self.slim, big * (0.9 + 0.5 * p) * self.tall, 1)
		)
	end
end

return Tongues
