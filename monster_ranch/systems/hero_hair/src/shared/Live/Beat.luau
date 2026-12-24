--!native
--[[
	Beat: headphones one can see: drawn waves of sound out of both pads, three after each other on every beat, bigger while she
	flies and in the awakening. Wants two spots called "pad", on the outside of the pads.

		live = Beat({ every = 1, colour = "glow", big = 1, sleepy = true })      sleepy: the pads also breathe out a small z
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Hop = require(script.Parent.Hop)
local Sense = require(script.Parent.Sense)

local function arc(r: number, wide: number, open: number): { number }
	local path, many = {}, 8
	for side = 1, -1, -2 do
		for i = 0, many do
			local a = math.rad(open) * (i / many * 2 - 1) * side
			local thin = wide * (1 - (math.abs(i / many * 2 - 1)) ^ 2.4)
			table.insert(path, math.sin(a) * (r + side * thin))
			table.insert(path, math.cos(a) * (r + side * thin))
		end
	end
	return path
end

return function(o: any): any
	local live = { budget = { particles = if o.sleepy then 14 else 8 } }

	function live.start(kit: any): any
		local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
		local colour = kit.colours[o.colour or "glow"]
		local s: any = { Toon = Toon, pads = kit:Spots("pad"), waves = {} }
		for pad = 1, math.min(#s.pads, 2) do
			local row = {}
			for i = 1, 3 do
				row[i] = Toon.thing(kit, "head.beat" .. i .. (o.colour or "glow"), function(w, c)
					local card = Toon.card(w)
					local r = 0.12 + 0.2 * i
					card:Fill(arc(r, 0.07, 34 + 3 * i), Toon.ink(c))
					card:Fill(arc(r, 0.036, 31 + 3 * i), colour)
					return card.shape
				end, { line = 0, tones = false })
			end
			s.waves[pad] = row
		end
		if o.sleepy then
			s.zzz = Hop.new(kit, s.pads, 0.5, {
				sprite = "z",
				life = { 1.4, 2 },
				speed = { 0.5, 0.8 },
				size = { { 0, 0.12 }, { 0.3, 0.42 }, { 1, 0.6 } },
				see = { { 0, 1 }, { 0.15, 0 }, { 0.7, 0.1 }, { 1, 1 } },
				colour = kit.mix(colour, 0xFFFFFF, 0.4),
				from = "up",
				gravity = -0.6,
				glow = 0.6,
			})
		end
		return s
	end

	function live.step(s: any, dt: number)
		local kit = s.kit
		local speed, _, lift = kit:Feel()
		local loud = math.clamp(speed / 26, 0, 1)
		local loved = Sense.felt(kit, "pet", "love", "kiss", "cheer", "gift")
		if loved and loved < 2 then
			loud = math.max(loud, 0.7)
		end
		local head = kit.hero:Head()
		s.at = ((s.at or 0) + dt / (o.every or 1) * (1 + 0.7 * lift)) % 1
		for pad, row in s.waves do
			local at = kit:Where(s.pads[pad])
			local out = head:VectorToWorldSpace(Vector3.new(if pad == 1 then 1 else -1, 0.12, 0))
			local place = s.Toon.upright(kit, at, out)
			for i, wave in row do
				-- One after another, each swells and is gone.
				local t = (s.at - (i - 1) * 0.13) / 0.42
				local big = if t > 0 and t < 1 then math.sin(math.pi * t) ^ 0.5 else 0
				-- Quiet, she hears it alone: one small wave.
				local much = math.max(if i == 1 then 0.55 else 0, loud, lift)
				if big * much * kit.strength < 0.15 then
					wave:Hide()
				else
					wave._hidden = false
					local size = (o.big or 1) * (0.72 + 0.34 * much + 0.55 * lift)
					wave:Put(
						place * CFrame.new(0, 0.1 * t, 0),
						Vector3.new(size, size * (0.9 + 0.2 * t), 1) * big ^ 0.4
					)
				end
			end
		end
		if s.zzz then
			s.zzz:Step(dt, if loud > 0.4 or lift > 0.2 then 0 else kit.strength)
		end
	end

	return live
end
