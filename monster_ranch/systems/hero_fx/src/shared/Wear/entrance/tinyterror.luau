--!native
--[[
	Stomp: a shadow grows on the ground, houses look up, and a giant foot with three claws comes down. The ground shakes, its toes
	wiggle. Then the leg sinks together like a sock, and out of the opening looks: she. It was a slipper. She hops out, it follows
	her with a hop of its own, and she roars as well as she can.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)
local Toys = require(Build.Toys)
require(Build.Moves)

local V = Vector3.new
local sin, cos, exp = math.sin, math.cos, math.exp
local at, soft, into, pop, hop = Ease.at, Ease.soft, Ease.into, Ease.pop, Ease.hop

local LAND, WIGGLE, SINK, PEEK, JUMP, HERE, GONE = 0.5, 0.85, 1.25, 1.55, 2.1, 2.42, 2.55
local BEHIND, SIZE, HIGH = 1.9, 1.05, 2.15
local HOUSES = { { -4.1, 0.4, 1, 1.0 }, { 4.2, 0.3, 4, 1.05 }, { -5.6, 1.4, 2, 1.1 } }

return {
	id = "tinyterror",
	slot = "entrance",
	name = "Stomp",
	line = "A giant foot comes down on the town. Somebody looks out of it.",
	set = "tinyterror",
	tier = 3,
	seconds = 3.7,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 34, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { done = {}, houses = {} }
		state.foot, state.leg, state.shade = Toys.slipper(kit), Toys.leg(kit), Toon.shade(kit)
		for i, row in HOUSES do
			state.houses[i] = Toon.flip(kit, {
				Toys.house(kit, row[3], "calm"),
				Toys.house(kit, row[3], "oh"),
				Toys.house(kit, row[3], "run1"),
				Toys.house(kit, row[3], "run2"),
			})
		end
		state.burst = Toys.burst(kit)
		state.spot = kit:Point()
		state.spot.Size = V(5, 0.4, 2)
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 22,
			life = { 0.5, 1.1 },
			speed = { 7, 16 },
			size = { { 0, 0.6 }, { 0.35, 1.7 }, { 1, 0 } },
			colour = { 0xF3E4C6, 0xD9B07A },
			from = "ring",
			drag = 3.6,
			glow = 0,
		})
		state.bits = kit:Spray(state.spot, {
			sprite = "paper",
			n = 10,
			life = { 0.7, 1.2 },
			speed = { 9, 17 },
			size = { { 0, 0.4 }, { 0.8, 0.35 }, { 1, 0 } },
			colour = { 0xC98A52, 0xE8C48E, kit.colours.glow },
			from = "up",
			spread = 50,
			gravity = 34,
			spin = { -400, 400 },
			glow = 0,
		})
		kit.hero:Show(0)
		return state
	end,
	step = function(state)
		local kit = state.kit
		local hero, t = kit.hero, kit.time
		if not state.ground then
			state.ground = hero:Feet().Position
			state.face = Toon.upright(kit, state.ground)
			local away = -state.face.LookVector
			local mine = hero:Feet():VectorToObjectSpace(V(away.X, 0, away.Z).Unit)
			state.back = V(mine.X, 0, mine.Z).Unit
		end
		local ground, face = state.ground, state.face
		local out = V(face.LookVector.X, 0, face.LookVector.Z).Unit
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

		-- The foot.
		local s = t - LAND
		local gone = 1 - into(at(t, GONE + 0.3, GONE + 0.62))
		if t > 0.12 and gone > 0.03 then
			local high = 24 * (1 - into(at(t, 0.12, LAND)))
			local flat = if s > 0 then exp(-s * 6) * cos(s * 19) else -0.25
			local wiggle = if t > WIGGLE and t < SINK then 0.045 * sin((t - WIGGLE) * 32) else 0
			local kick = if t > SINK
				then 0.16 * exp(-(t - SINK - 0.2) * 7) * sin(math.max(t - SINK - 0.2, 0) * 24)
				else 0
			local jumped = if t > JUMP then 0.22 * exp(-(t - JUMP) * 7) * cos((t - JUMP) * 22) else 0
			local wide, tall =
				SIZE * (1 + 0.2 * flat + kick + jumped) * gone,
				SIZE * (1 - 0.22 * flat - kick - jumped + wiggle) * gone
			local own = face * CFrame.new(0, high, BEHIND) * CFrame.Angles(0, 0, wiggle * 0.6)
			state.foot:Put(own, V(wide, tall, 0.4))
			-- The leg: it goes up to where nobody sees it, and then falls in on itself.
			local long = 1 - into(at(t, SINK, SINK + 0.3))
			if long > 0.02 then
				state.leg:Put(
					own * CFrame.new(0, 2.3 * tall, 0.12),
					V(wide * (1 + 0.25 * (1 - long)), long * (1 + 0.03 * wiggle), 0.2)
				)
			else
				state.leg:Hide()
			end
		else
			state.foot:Hide()
			state.leg:Hide()
		end
		state.shade:Put(
			CFrame.new(ground + V(0, 0.03, 0) - out * BEHIND),
			V(3.1, 1, 1.6) * (0.25 + 0.75 * at(t, 0, LAND)) * at(t, 0, 0.1) * gone
		)
		-- Rays where it comes down, for a moment.
		local ray = at(t, LAND, LAND + 0.12) * (1 - into(at(t, LAND + 0.16, LAND + 0.36)))
		if ray > 0.02 then
			state.burst:Put(
				face * CFrame.new(0, 0.9, BEHIND + 0.8) * CFrame.Angles(0, 0, 0.1),
				V(6.2 * ray, 3.1 * ray, 0.2)
			)
		else
			state.burst:Hide()
		end

		-- The houses: they look up, hop, and run away.
		for i, flip in state.houses do
			local row = HOUSES[i]
			local size = row[4] * pop(t - 0.03 * i, 0.6)
			local x, lift, mood = row[1], 0, if t > 0.22 then 2 else 1
			if s > 0 then
				lift = 1.5 * hop(at(s, 0.02 * i, 0.45))
				if t > WIGGLE + 0.08 * i then
					local r = t - WIGGLE - 0.08 * i
					mood = 3 + math.floor(r * 13) % 2
					x += (if x > 0 then 1 else -1) * 7 * r * r
					lift = 0.12 * math.abs(sin(r * 26))
					size *= 1 - at(r, 0.55, 0.85)
				end
			end
			if size > 0.04 then
				flip:Show(mood, face * CFrame.new(-x, 0.03 + lift, row[2]), V(size, size, 0.3))
			else
				flip:Hide()
			end
		end

		-- She: first only her eyes over the rim, then all of her.
		if t >= PEEK and t < HERE then
			local rise = pop(t - PEEK, 0.42)
			local r = at(t, JUMP, HERE)
			local up = -2.6 + HIGH * math.min(rise, 1.1)
			-- (where she stands is counted from her: her back is +Z)
			local back = state.back
			local place = back * (BEHIND + 1.7) * (1 - soft(r))
			hero.Shift = CFrame.new(place + V(0, up * (1 - r) + 2.3 * hop(r), 0))
		elseif t >= HERE and hero.Shift then
			hero.Shift = nil
		end
		kit:Put(state.spot, CFrame.new(ground + V(0, 0.3, 0) - out * (BEHIND - 0.8)))

		if once("falls", 0.05) then
			sound("fall")
		elseif once("land", LAND) then
			state.dust:Burst(22)
			state.bits:Burst(10)
			sound("land")
			sound("thunder")
			if kit.own and kit.stage and kit.stage.Camera and kit.stage.Camera.Shake then
				kit.stage.Camera:Shake(0.7)
			end
		elseif once("wiggle", WIGGLE) then
			sound("squeak")
		elseif once("sink", SINK) then
			sound("deflate")
		elseif once("peek", PEEK) then
			hero:Show(1)
			hero:Pose("hide")
			hero:Face("surprised", 0.5)
			sound("pop")
		elseif once("jump", JUMP) then
			hero:Pose("tuck")
			hero:Face("happy")
			sound("jump")
		elseif once("here", HERE) then
			hero:Pose("flare")
			hero:Face("shout", 0.75)
			sound("squeak")
			sound("burp")
		elseif once("glad", HERE + 0.8) then
			hero:Pose("stand")
			hero:Face("smirk", 0.5)
		end
	end,
	stop = function(state)
		state.kit.hero.Shift = nil
		state.kit.hero:Face(nil)
		state.kit.hero:Show(1)
	end,
}
