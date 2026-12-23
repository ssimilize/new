--!native
--[[
	Unfolded: something flat comes down on a cord. It unfolds: a paper lantern, larger than she is, and a light goes on in it.
	Somebody sits in there. Moths come to look. Then the paper opens like a flower, and she sits in the middle of it with shut eyes.
	She opens them: every petal beats twice, is a moth, and flies away.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Moths = require(Build.Moths)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, cos, abs, exp = math.sin, math.cos, math.abs, math.exp
local at, soft, into, out3, pop, hop = Ease.at, Ease.soft, Ease.into, Ease.out, Ease.pop, Ease.hop

local DOWN, OPEN, LIT, FLOWER, WAKE, FLY = 0.42, 0.55, 0.95, 1.75, 2.35, 2.5
local BIG, TOP = 2.35, 6.75
local PETALS = 7
local COATS = { 1, 3, 1, 2, 1, 3, 1 }

return {
	id = "lanternmoth",
	slot = "entrance",
	name = "Unfolded",
	line = "A lantern opens like a flower, and its petals fly away.",
	set = "lanternmoth",
	tier = 4,
	seconds = 3.6,
	channels = { "main", "second", "accent", "glow" },
	budget = { particles = 26, parts = 32, lights = 1 },
	start = function(kit)
		local state: any = { done = {}, petals = {}, moths = {} }
		state.dim, state.lit = Moths.lantern(kit, "plain"), Moths.lantern(kit, "shade")
		state.cord = Toon.thing(kit, "moths.cord", function(w, c)
			local card = Toon.card(w)
			card:Fill({ -0.05, 0, 0.05, 0, 0.05, 16, -0.05, 16 }, Moths.colours(w, c).ink)
			return card.shape
		end, { line = 0, tones = false })
		Toon.rest()
		for i = 1, PETALS do
			state.petals[i] = Moths.petal(kit)
			state.moths[i] = { wings = Moths.wings(kit, COATS[i]), body = Moths.body(kit) }
		end
		state.shade = Toon.shade(kit)
		state.spot = kit:Point()
		state.spot.Size = V(3, 3, 1)
		state.motes = kit:Spray(state.spot, {
			sprite = "spark",
			n = 26,
			life = { 0.7, 1.4 },
			speed = { 2, 6 },
			size = { { 0, 0.1 }, { 0.3, 0.42 }, { 1, 0 } },
			colour = { kit.colours.glow, 0xFFF6D8, 0xFFFFFF },
			from = "ball",
			drag = 2.4,
			glow = 0.6,
		})
		state.light = kit:Light(state.spot, { range = 13, strength = 0, colour = kit.colours.glow })
		kit.hero:Show(0)
		return state
	end,
	step = function(state)
		local kit = state.kit
		local hero, t = kit.hero, kit.time
		if not state.ground then
			state.ground = hero:Feet().Position
			state.face = Toon.upright(kit, state.ground)
		end
		local ground, face = state.ground, state.face
		local function once(name: string, when: number): boolean
			if t >= when and not state.done[name] then
				state.done[name] = true
				return true
			end
			return false
		end
		local function sound(name: string)
			if kit.stage then
				kit.stage.Sound:Play(name, { at = hero.Parts[1], volume = if kit.own then 1 else 0.35 })
			end
		end

		-- The lantern: flat, then down to the ground, with a swing.
		local s = t - DOWN
		local high = 15 * (1 - out3(at(t, 0.02, DOWN)))
		local swing = if s > 0 then 0.07 * exp(-s * 2) * sin(s * 8) else 0.1
		local fold = 0.13 + 0.87 * (if t > OPEN then math.min(pop(t - OPEN, 0.75), 1.12) else 0)
		local breath = if t > LIT then 0.02 * sin((t - LIT) * 9) else 0
		local tense = into(at(t, FLOWER - 0.16, FLOWER))
		local gone = t >= FLOWER
		local cf = face * CFrame.new(0, TOP + high, 0) * CFrame.Angles(0, 0, swing)
		if not gone then
			local scale =
				V(BIG * (1.06 - 0.06 * fold + breath - 0.1 * tense), BIG * fold * (1 + 0.06 * tense), 0.4)
			state.dim:Hide()
			state.lit:Hide()
			-- The light goes on, off, on: it is an old lamp.
			local on = t > LIT + 0.16 or (t > LIT and t < LIT + 0.07)
			local lamp = if on then state.lit else state.dim
			lamp:Put(cf, scale)
		else
			state.dim:Hide()
			state.lit:Hide()
		end
		local away = into(at(t, FLOWER + 0.05, FLOWER + 0.45))
		if away < 1 then
			state.cord:Put(cf * CFrame.new(0, 16 * away, 0.05), V(1, 1, 0.3))
		else
			state.cord:Hide()
		end

		-- The flower: strips of its paper fall open to both sides.
		for i, petal in state.petals do
			local side = (i - (PETALS + 1) / 2) / ((PETALS - 1) / 2)
			local moth = state.moths[i]
			local late = 0.05 * abs(i - (PETALS + 1) / 2)
			local fly = t - FLY - 0.07 * ((i * 3) % PETALS)
			if gone and fly < 0 then
				local o = pop(t - FLOWER + 0.02 - late * 0.4, 0.6)
				local turn = side * (0.25 + 1.2 * o) + 0.03 * sin(t * 5 + i)
				local shake = if fly > -0.2 then 0.09 * sin(t * 60) else 0
				local size = 1.75 * (0.75 + 0.25 * math.min(o, 1.1))
				petal:Put(
					face
						* CFrame.new(-side * 0.35, 0.12, 0.75 + 0.1 * abs(side))
						* CFrame.Angles(0, 0, turn + shake),
					V(size * (0.8 + 0.2 * o), size, 0.3)
				)
			else
				petal:Hide()
			end
			if fly >= 0 and fly < 1.05 then
				-- Up and away in a curl.
				local r = fly / 1.05
				local a = side * 1.45
				local foot = V(-sin(a) * 2.6, 0.4 + cos(a) * 2.6, 0.6)
				local curl = 1.1 * sin(fly * 6 + i)
				local place = foot
					+ V(
						-side * 2.6 * r - curl * r,
						7.5 * r * (0.4 + 0.6 * r) + 0.4 * sin(fly * 9 + i),
						-0.8 * r
					)
				local size = 0.85 * (1 - into(at(r, 0.72, 1))) * (0.5 + 0.5 * math.min(fly * 9, 1))
				local flap = 0.28 + 0.72 * abs(cos(fly * 15 + i))
				local own = face
					* CFrame.new(place)
					* CFrame.Angles(0, 0, 0.5 * cos(fly * 6 + i) + side * 0.4)
				if size > 0.04 then
					moth.wings:Put(own, V(size * flap, size, 0.3))
					moth.body:Put(moth.wings:On(own, V(size, size, 0.3)), V(size, size, 0.3))
				else
					moth.wings:Hide()
					moth.body:Hide()
				end
			else
				moth.wings:Hide()
				moth.body:Hide()
			end
		end
		state.shade:Put(
			CFrame.new(ground + V(0, 0.03, 0)),
			V(2.2, 1, 1.3) * at(t, 0.1, DOWN) * (1 - at(t, FLY, FLY + 0.4))
		)

		-- She sits in the air, as she sat in the lantern; then she comes down.
		if t >= FLOWER and t < WAKE + 0.35 then
			local r = soft(at(t, WAKE, WAKE + 0.35))
			hero.Shift = CFrame.new(0, 1.05 * (1 - r) + 0.5 * hop(r) + 0.08 * sin(t * 4) * (1 - r), 0)
		elseif t >= WAKE + 0.35 and hero.Shift then
			hero.Shift = nil
		end
		kit:Put(state.spot, CFrame.new(ground + V(0, 3, 0)))
		state.light.Brightness = 1.6 * at(t, LIT, LIT + 0.1) * (1 - at(t, FLY, FLY + 0.6))

		if once("falls", 0.02) then
			sound("slide")
		elseif once("open", OPEN) then
			sound("unwrap")
		elseif once("lit", LIT) then
			sound("tick")
		elseif once("lit2", LIT + 0.16) then
			sound("ding")
		elseif once("flower", FLOWER) then
			hero:Show(1)
			hero:Pose("sit")
			hero:Face("sleepy")
			state.motes:Burst(26)
			sound("poof")
		elseif once("wake", WAKE) then
			hero:Face("neutral")
			hero:Pose("still")
			sound("star")
		elseif once("fly", FLY) then
			sound("flap")
		elseif once("glad", WAKE + 0.4) then
			hero:Pose("stand")
			hero:Face("smile", 0.8)
		end
	end,
	stop = function(state)
		state.kit.hero.Shift = nil
		state.kit.hero:Face(nil)
		state.kit.hero:Show(1)
	end,
}
