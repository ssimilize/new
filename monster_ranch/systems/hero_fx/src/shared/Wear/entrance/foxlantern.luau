--!native
--[[
	Leaf Trick: a leaf sails down. Puff: a tea kettle, quite ordinary, if it had no ears. It notices that somebody is looking,
	holds its breath, a tail slips out, it goes red. Puff: well then, it is she.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Fox = require(Build.Fox)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, exp, clamp = math.sin, math.exp, math.clamp
local at, out, into, pop, hop = Ease.at, Ease.out, Ease.into, Ease.pop, Ease.hop

local FIRST, SEEN, TAIL, BLUSH, SECOND = 0.6, 1.12, 1.45, 1.6, 2.2
local BIG = 1.75

return {
	id = "foxlantern",
	slot = "entrance",
	name = "Leaf Trick",
	line = "A leaf, a puff, a tea kettle with fox ears. It was you all along.",
	set = "foxlantern",
	tier = 2,
	seconds = 3.4,
	channels = { "main", "second", "accent", "glow", "metal" },
	budget = { particles = 24, parts = 20, lights = 0 },
	start = function(kit)
		local c = kit.colours
		local state: any = { done = {} }
		state.leaf = Fox.leaf(kit)
		state.puff = Toon.flip(kit, { Fox.puff(kit, 1), Fox.puff(kit, 2), Fox.puff(kit, 3) })
		state.pot = Fox.pot(kit)
		state.face = Toon.flip(
			kit,
			{ Fox.potFace(kit, "calm"), Fox.potFace(kit, "caught"), Fox.potFace(kit, "blush") }
		)
		state.tail, state.shade = Fox.potTail(kit), Toon.shade(kit)
		state.spot = kit:Point()
		state.bits = kit:Spray(state.spot, {
			sprite = "petal",
			n = 14,
			life = { 0.6, 1.0 },
			speed = { 5, 10 },
			size = { { 0, 0.4 }, { 0.8, 0.34 }, { 1, 0 } },
			colour = { c.accent, 0x6CC04A, c.metal },
			from = "ball",
			gravity = 7,
			drag = 2.6,
			turn = 260,
			glow = 0,
			behind = 1.2,
		})
		kit.hero:Show(0)
		return state
	end,
	step = function(state)
		local kit = state.kit
		local hero, t = kit.hero, kit.time
		local feet = hero:Feet()
		local ground = feet.Position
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
		local function flat(x: number, y: number, near: number?): CFrame
			local place = ground + V(0, y, 0)
			local face = Toon.upright(kit, place)
			return face * CFrame.new(-x, 0, -(near or 0))
		end

		-- The leaf: down in three swings; at the end from her head to the ground.
		if t < FIRST then
			local s = at(t, 0, FIRST)
			local swing = sin(s * 9.4) * (1 - s * 0.8)
			state.leaf:Put(
				flat(1.9 * swing, 7.5 - 6.6 * s + 0.5 * math.abs(swing)) * CFrame.Angles(0, 0, 0.7 * swing),
				1.7
			)
		elseif t > SECOND + 0.1 and t < 3.3 then
			-- It lies on her head, and slides off.
			local s = at(t, 2.75, 3.25)
			local head = hero:Head().Position
			local face = Toon.upright(kit, head)
			state.leaf:Put(
				face
					* CFrame.new(
						-2.6 * out(s) - 0.4 * sin(s * 7),
						1.35 + 0.7 * hop(clamp(s * 2.2, 0, 1)) - 4.2 * s * s,
						-1.1
					)
					* CFrame.Angles(0, 0, -0.15 + 0.9 * sin(s * 7)),
				1.05 * (1 - into(at(t, 3.12, 3.28)))
			)
		else
			state.leaf:Hide()
		end

		-- The clouds.
		local cloud, since = 0, 0
		for _, when in { FIRST - 0.03, SECOND - 0.03 } do
			if t >= when and t < when + 0.42 then
				cloud, since = if when < 1 then 1 else 2, t - when
			end
		end
		if cloud > 0 then
			local stage = if since < 0.15 then 1 elseif since < 0.28 then 2 else 3
			local size = (if cloud == 1 then 2.3 else 3.5)
				* (0.55 + 0.5 * out(at(since, 0, 0.12)) + 0.22 * at(since, 0.12, 0.42))
			state.puff:Show(
				stage,
				flat(0, if cloud == 1 then 2.2 else 3.6, 1.6) * CFrame.Angles(0, 0, 0.5 * since),
				V(size, size, 0.6) * (if since > 0.36 then 1 - (since - 0.36) / 0.08 else 1)
			)
		else
			state.puff:Hide()
		end

		-- The kettle.
		if t > FIRST + 0.05 and t < SECOND + 0.08 then
			local s = t - FIRST - 0.05
			local wide, tall = Ease.squash(s, 0.3)
			local shiver = if t > BLUSH then 0.05 * sin(t * 55) else 0
			-- When it is seen it jumps a little.
			local up = 0.5 * hop(at(t, SEEN, SEEN + 0.2)) + 0.25 * hop(at(t, TAIL, TAIL + 0.16))
			local own = flat(shiver, up + 0.05)
			local stretch = 1 + 0.16 * exp(-math.max(t - SEEN, 0) * 9) * (if t > SEEN then 1 else 0)
			local scale = V(BIG * wide / stretch, BIG * tall * stretch, 0.5)
			state.pot:Put(own, scale)
			local face = if t < SEEN then 1 elseif t < BLUSH then 2 else 3
			state.face:Show(face, state.pot:On(own, scale), scale)
			local slip = pop(t - TAIL, 0.75)
			if t > TAIL then
				state.tail:Put(
					own
						* CFrame.new(0.5 * BIG, 0.5 * BIG, 0.2)
						* CFrame.Angles(0, 0, -0.95 + 0.2 * sin(t * 13)),
					V(0.95, 0.95, 0.4) * math.max(slip, 0.01)
				)
			else
				state.tail:Hide()
			end
			state.shade:Put(CFrame.new(ground + V(0, 0.04, 0)), V(1.7 - up * 0.5, 1, 1.0 - up * 0.3))
		else
			state.pot:Hide()
			state.face:Hide()
			state.tail:Hide()
			state.shade:Hide()
		end

		kit:Put(state.spot, CFrame.new(ground + V(0, 2, 0)))
		if once("fall", 0.02) then
			sound("slide")
		elseif once("first", FIRST) then
			sound("poof")
			state.bits:Burst(6)
		elseif once("land", FIRST + 0.08) then
			sound("clunk")
		elseif once("seen", SEEN) then
			sound("surprised")
		elseif once("tail", TAIL) then
			sound("bounce")
		elseif once("blush", BLUSH) then
			sound("ratchet")
		elseif once("second", SECOND) then
			hero:Show(1)
			hero:Pose("tiptoe")
			hero:Face("surprised", 0.35)
			sound("poof")
			state.bits:Burst(14)
		elseif once("shrug", SECOND + 0.38) then
			hero:Pose("wave")
			hero:Face("tease")
			sound("giggle")
		elseif once("leaf", 2.8) then
			sound("rustle")
		end
	end,
	stop = function(state)
		state.kit.hero:Face(nil)
		state.kit.hero:Show(1)
	end,
}
