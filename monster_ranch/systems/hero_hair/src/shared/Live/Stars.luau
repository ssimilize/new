--!native
--[[
	Stars: a night sky for hair. The stars pinned in it twinkle, every few seconds one falls across it, dust stays behind in the
	flight, and in the awakening lines of light run from star to star until the picture stands: a constellation of her own.
	Wants the spots "star" (the pinned ones, in the order the lines go) and "sky" (places on the hair, from above down).
]]

local ReplicatedStorage = game:GetService("ReplicatedStorage")
local Glint = require(script.Parent.Glint)
local Hop = require(script.Parent.Hop)

local twinkle = Glint({ spot = "star", every = 1.5, size = 0.62, colour = "metal" })
local Stars = { budget = { particles = 40 } }
local LONG = 0.85 -- a falling star, seconds

function Stars.start(kit: any): any
	local Toon = (require :: any)(ReplicatedStorage.Systems.HeroFx.Build.Toon)
	local gold = kit.colours.metal
	local s: any = {
		Toon = Toon,
		stars = kit:Spots("star"),
		sky = kit:Spots("sky"),
		wait = 2.2,
		turn = 0,
		lines = {},
		grown = 0,
	}
	s.twinkle = twinkle.start(kit)
	s.twinkle.kit = kit
	s.dust = Hop.new(kit, s.sky, 9, {
		sprite = "star",
		life = { 0.8, 1.6 },
		speed = { 0.1, 0.5 },
		size = { { 0, 0.05 }, { 0.2, 0.22 }, { 1, 0 } },
		see = { { 0, 0.1 }, { 0.7, 0.2 }, { 1, 1 } },
		colour = { 0xFFFFFF, gold },
		gravity = 0.4,
		turn = 90,
		glow = 1,
		n = 26,
	})
	s.fall = Toon.thing(kit, "head.fallstar", function(w)
		local card = Toon.card(w)
		local function star(r: number): { number }
			local path = {}
			for i = 0, 9 do
				local a, far = i / 10 * 2 * math.pi, if i % 2 == 0 then r else r * 0.5
				table.insert(path, math.sin(a) * far)
				table.insert(path, math.cos(a) * far)
			end
			return path
		end
		card:Fill(star(0.24), gold)
		card:Fill(star(0.14), 0xFFFFFF)
		return card.shape
	end, { line = 0, tones = false })
	-- Its tail is drawn: a trail would stay behind in the world, a beam as long as her dive.
	s.tail = Toon.thing(kit, "head.falltail", function(w)
		local card = Toon.card(w)
		card:Fill({ -0.11, 0, 0, -0.08, 0.11, 0, 0.055, 0.5, 0, 1, -0.055, 0.5 }, gold)
		card:Fill({ -0.05, 0.02, 0.05, 0.02, 0.022, 0.4, 0, 0.72, -0.022, 0.4 }, 0xFFFFFF)
		return card.shape
	end, { line = 0, tones = false })
	for i = 1, if kit.own then #s.stars - 1 else 0 do
		s.lines[i] = Toon.thing(kit, "head.starline", function(w)
			local card = Toon.card(w)
			card:Fill({ -0.035, 0, 0.035, 0, 0.035, 1, -0.035, 1 }, kit.mix(gold, 0xFFFFFF, 0.3))
			card:Fill({ -0.013, 0, 0.013, 0, 0.013, 1, -0.013, 1 }, 0xFFFFFF)
			return card.shape
		end, { line = 0, tones = false })
	end
	return s
end

function Stars.step(s: any, dt: number)
	local kit = s.kit
	local speed, fall, lift = kit:Feel()
	local fast = math.clamp((math.max(speed, math.abs(fall)) - 8) / 24, 0, 1)
	twinkle.step(s.twinkle, dt)
	s.dust:Step(dt, kit.strength * (0.14 + fast + 1.2 * lift))
	-- One falls: from the crown across the hair, in a bow, and out.
	local sky = s.sky
	if #sky >= 2 then
		s.wait -= dt * (1 + 2 * fast + 3 * lift)
		if not s.at and s.wait <= 0 then
			s.at, s.wait = 0, 4.2 + 2.4 * (s.turn * 0.618034 % 1)
			s.turn += 1
		end
		if s.at then
			s.at += dt / LONG
			if s.at >= 1 then
				s.at = nil
				s.fall:Hide()
				s.tail:Hide()
			else
				local head = kit.hero:Head()
				local side = if s.turn % 2 == 0 then 1 else -1
				local from = head * Vector3.new(-1.1 * side, 1.9, 0.4)
				local to = head * Vector3.new(2 * side, -0.9, 0.9)
				local u = s.at
				local function way(t: number): Vector3
					return from:Lerp(to, t)
						+ head:VectorToWorldSpace(Vector3.new(0, 0.7 * math.sin(math.pi * t), 0))
				end
				local at = way(u)
				local past = way(math.max(u - 0.42 * math.min(1, 3 * (1 - u)), 0)) - at
				s.fall._hidden = false
				s.fall:Put(
					kit:Facing(at) * CFrame.new(0, 0, -0.2) * CFrame.Angles(0, 0, u * 7 * side),
					1.25 * math.min(1, 5 * u, 4 * (1 - u)) * kit.strength
				)
				if past.Magnitude > 0.05 then
					s.tail._hidden = false
					s.tail:Put(s.Toon.upright(kit, at, past), Vector3.new(1, past.Magnitude, 1))
				end
			end
		end
	end
	s.grown += ((if lift > 0.25 then 1 else 0) - s.grown) * (1 - math.exp(
		-dt * (if lift > 0.25 then 1.9 else 6)
	))
	local count = #s.lines
	for i, line in s.lines do
		local much = math.clamp(s.grown * 1.06 * count - (i - 1), 0, 1)
		if much < 0.02 then
			line:Hide()
			continue
		end
		local a, b = kit:Where(s.stars[i]), kit:Where(s.stars[i + 1])
		local way = b - a
		line._hidden = false
		line:Put(
			s.Toon.upright(kit, a, way),
			Vector3.new(1 + 0.4 * math.sin(kit.time * 6 + i), way.Magnitude * much, 1)
		)
	end
end

return Stars
