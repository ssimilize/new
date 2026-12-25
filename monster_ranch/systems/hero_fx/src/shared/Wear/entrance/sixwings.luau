--!native
--[[
	Going Down: a lift with golden doors comes down out of the sky on its own cloud. The hand of the dial arrives at the ground
	floor, ding, the doors slide apart, and she steps out as if she did this every day. A blue bird works the lift. Going up!
]]
local Build = script.Parent.Parent.Parent.Build
local Choir = require(Build.Choir)
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, exp, abs = math.sin, math.exp, math.abs
local at, out, into, soft = Ease.at, Ease.out, Ease.into, Ease.soft

local LAND, DING, OPEN, WALK, HERE, SHUT, UP = 0.55, 0.62, 0.75, 0.98, 1.5, 1.72, 2.05
local BIG, BEHIND = 1.5, 3.4

return {
	id = "sixwings",
	slot = "entrance",
	name = "Going Down",
	line = "A golden elevator comes down on a cloud. Ding. Your floor.",
	set = "sixwings",
	tier = 3,
	seconds = 2.9,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 24, parts = 16, lights = 0 },
	start = function(kit)
		local state: any = { done = {} }
		state.lift, state.hand = Choir.lift(kit), Choir.hand(kit)
		state.doors = { Choir.panel(kit), Choir.panel(kit, true) }
		state.bird = Toon.flip(kit, { Choir.bird(kit, 2, "shut"), Choir.bird(kit, 2, "joy") })
		state.wings = { Choir.wing(kit, 2), Choir.wing(kit, 2, true) }
		state.cloud, state.shade = Choir.cloud(kit, 1), Toon.shade(kit)
		state.spot = kit:Point()
		state.feathers = kit:Spray(state.spot, {
			sprite = "feather",
			n = 14,
			life = { 1, 1.7 },
			speed = { 3, 7 },
			size = { { 0, 0 }, { 0.1, 0.5 }, { 0.85, 0.42 }, { 1, 0 } },
			colour = { 0xFFFFFF, kit.colours.second },
			from = "ball",
			gravity = 3,
			drag = 2.5,
			turn = 160,
			glow = 0,
			behind = 1,
		})
		kit.hero:Show(0)
		return state
	end,
	step = function(state)
		local kit = state.kit
		local hero, t = kit.hero, kit.time
		state.ground = state.ground or hero:Feet().Position
		local ground = state.ground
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
		local face = Toon.upright(kit, ground)
		local s = t - LAND
		local down = out(at(t, 0, LAND))
		local up = into(at(t, UP, UP + 0.75))
		local soft2 = if s > 0 then 0.35 * exp(-s * 6) * sin(s * 17) else 0
		local high = 17 * (1 - down)
			+ 20 * up
			+ 0.55
			- soft2 * 0.6
			- 0.3 * Ease.hop(at(t, UP - 0.2, UP + 0.05))
		if t < UP + 0.75 then
			local own = face * CFrame.new(0, high, BEHIND) * CFrame.Angles(0, 0, 0.012 * sin(t * 5))
			state.lift:Put(own, V(BIG, BIG, 0.4))
			-- The dial: from the clouds to the ground floor and back.
			local floor = (1 - soft(at(t, 0, DING))) + soft(at(t, UP - 0.1, UP + 0.6))
			state.hand:Put(
				own
					* CFrame.new(0, (Choir.DIAL.Y - 0.6) * BIG, -0.25)
					* CFrame.Angles(0, 0, 1.25 - 2.5 * floor * 0.99),
				V(1.15, 1.15, 0.3)
			)
			-- The doors run into the wall: they grow narrow towards their own side.
			local open = soft(at(t, OPEN, WALK + 0.05)) - soft(at(t, SHUT, SHUT + 0.22))
			for i, door in state.doors do
				local side = if i == 1 then 1 else -1
				local wide = 1 - 0.9 * open
				door:Put(own * CFrame.new(-side * 1.4 * BIG * (1 - wide), 0, -0.12), V(BIG * wide, BIG, 0.2))
			end
			state.cloud:Put(
				own * CFrame.new(0, 0.3, -0.5),
				V(4.3 * (1 + 0.12 * soft2), 2.1 * (1 - 0.35 * soft2), 0.4)
			)
			local bird = own * CFrame.new(-1.05 * BIG, 6.3 * BIG - 0.55, -0.2)
			local flutter = t > UP - 0.15 or t < LAND - 0.1
			state.bird:Show(
				if t > DING and t < SHUT + 0.3 then 2 else 1,
				bird * CFrame.new(0, 0.12 * abs(sin(t * 9)), 0),
				0.62
			)
			for i, wing in state.wings do
				local side = if i == 1 then 1 else -1
				if flutter then
					wing:Put(
						bird * CFrame.new(-side * 0.5, 0, 0.1) * CFrame.Angles(0, 0, side * 0.7 * sin(t * 32)),
						0.8
					)
				else
					wing:Hide()
				end
			end
		else
			for _, thing in
				{
					state.lift,
					state.hand,
					state.doors[1],
					state.doors[2],
					state.cloud,
					state.bird,
					state.wings[1],
					state.wings[2],
				}
			do
				thing:Hide()
			end
		end
		state.shade:Put(
			CFrame.new(ground + V(0, 0.04, 0) - face.LookVector * BEHIND),
			V(2.6, 1, 1.2) * math.max(down - up * 1.4, 0) * (0.5 + 0.5 * down)
		)

		-- She steps out.
		if t >= OPEN and t < HERE then
			local r = soft(at(t, WALK, HERE - 0.05))
			local back = hero:Feet().Rotation:Inverse() * -face.LookVector
			hero.Shift = CFrame.new(back * (BEHIND - 0.55) * (1 - r))
				* CFrame.new(0, 0.6 * (1 - r) + 0.22 * abs(sin(r * 6.28)), 0)
		elseif t >= HERE and hero.Shift then
			hero.Shift = nil
		end
		kit:Put(state.spot, face * CFrame.new(0, 3, BEHIND - 1))
		if once("come", 0.02) then
			sound("slide")
		elseif once("land", LAND) then
			sound("floor")
		elseif once("ding", DING) then
			sound("ding")
		elseif once("open", OPEN) then
			hero:Show(1)
			hero:Pose("stand")
			hero:Face("smile")
			sound("open")
		elseif once("walk", WALK) then
			hero:Pose("run")
		elseif once("here", HERE) then
			hero:Pose("royal")
			hero:Face("happy", 1.1)
			state.feathers:Burst(6)
			sound("star")
		elseif once("shut", SHUT) then
			sound("close")
		elseif once("up", UP) then
			sound("ding")
			sound("whoosh")
			state.feathers:Burst(8)
		end
	end,
	stop = function(state)
		state.kit.hero.Shift = nil
		state.kit.hero:Face(nil)
		state.kit.hero:Show(1)
	end,
}
