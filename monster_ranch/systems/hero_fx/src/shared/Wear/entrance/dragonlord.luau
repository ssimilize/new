--!native
--[[
	Laundry Day: a washing machine lands, in a very bad mood. Something red with horns goes round in it. It shakes, it foams, it
	opens its mouth: out she comes. Then it burps, and a sock lands on her head. Not the right one, of course.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Socks = require(Build.Socks)
local Toon = require(Build.Toon)
require(Build.Moves)

local V = Vector3.new
local sin, pi, exp, clamp = math.sin, math.pi, math.exp, math.clamp
local at, out, into, soft, pop, hop = Ease.at, Ease.out, Ease.into, Ease.soft, Ease.pop, Ease.hop

local LAND, SPIN, OPEN, DOWN, BURP, HAT, AWAY = 0.26, 0.5, 1.5, 2.0, 2.4, 2.78, 3.1
local BIG, BEHIND = 1.5, 3.2

return {
	id = "dragonlord",
	slot = "entrance",
	name = "Laundry Day",
	line = "A washing machine lands, shakes, foams and spits you out.",
	set = "dragonlord",
	tier = 3,
	seconds = 3.6,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 36, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { done = {} }
		state.box = Toon.flip(kit, { Socks.machine(kit, false), Socks.machine(kit, true) })
		state.load, state.sock = Socks.load(kit), Socks.sock(kit, 1)
		state.foam = { Socks.foam(kit, 1), Socks.foam(kit, 2), Socks.foam(kit, 1), Socks.foam(kit, 2) }
		state.shade = Toon.shade(kit)
		state.spot = kit:Point()
		state.bubbles = kit:Spray(state.spot, {
			sprite = "bubble",
			rate = 16,
			n = 16,
			life = { 0.7, 1.4 },
			speed = { 3, 9 },
			size = { { 0, 0.1 }, { 0.3, 0.5 }, { 0.9, 0.55 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xBFE4FF, 0xFFD0EC },
			from = "ball",
			drag = 2.4,
			gravity = -1.5,
			glow = 0.1,
			behind = 1,
		})
		state.bubbles:Rate(0)
		kit.hero:Show(0)
		return state
	end,
	step = function(state)
		local kit = state.kit
		local hero, t = kit.hero, kit.time
		local ground = (hero:Feet()).Position
		if hero.Shift then
			-- Her place, not where the arc has her.
			ground = (hero:Feet() * hero.Shift:Inverse()).Position
		end
		state.ground = state.ground or ground
		ground = state.ground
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
		local function flat(x: number, y: number, near: number): CFrame
			return face * CFrame.new(-x, y, -near)
		end

		-- The machine.
		local s = t - LAND
		local fall = into(clamp(t / LAND, 0, 1))
		local gone = into(at(t, AWAY, AWAY + 0.28))
		local spin = at(t, SPIN, SPIN + 0.6) * (if t < OPEN then 1 else 0)
		local wide, tall = 1, 1
		if s > 0 then
			wide, tall = Ease.squash(s, 0.28)
		end
		if t >= OPEN and t < OPEN + 0.5 then
			local kick = exp(-(t - OPEN) * 8) * sin((t - OPEN) * 26)
			wide, tall = 1 + 0.18 * kick, 1 - 0.18 * kick
		elseif t > BURP then
			local kick = exp(-(t - BURP) * 9) * sin((t - BURP) * 24)
			wide, tall = 1 - 0.09 * kick, 1 + 0.12 * kick
		end
		local shake = spin * 0.13 * sin(t * 47)
		local lift = 13 * (1 - fall)
			+ spin * 0.22 * math.abs(sin(t * 23))
			+ 0.4 * hop(at(t, AWAY - 0.1, AWAY + 0.05))
		local size = BIG * (1 - gone)
		local own = flat(shake, lift + 0.1, -BEHIND) * CFrame.Angles(0, 0, spin * 0.05 * sin(t * 31))
		local scale = V(size * wide, size * tall, 0.5)
		if gone < 0.98 then
			state.box:Show(if t < OPEN then 1 else 2, own, scale)
		else
			state.box:Hide()
		end
		if t < OPEN then
			local door = own * CFrame.new(0, Socks.DOOR.Y * size * tall, -0.32)
			local round = -4 * t - 20 * into(clamp((t - SPIN) / 1.0, 0, 1))
			state.load:Put(door * CFrame.Angles(0, 0, round), V(0.84 * size * wide, 0.84 * size * tall, 0.2))
		else
			state.load:Hide()
		end
		state.shade:Put(
			CFrame.new(ground + V(0, 0.04, 0) - (face.LookVector * BEHIND)),
			V(2.3, 1, 1.1) * fall * (1 - gone)
		)

		-- She: out of the door in an arc, once round.
		if t >= OPEN and t < DOWN then
			local r = at(t, OPEN, DOWN)
			local from = Socks.DOOR.Y * BIG - 1.6
			local back = hero:Feet().Rotation:Inverse() * -face.LookVector
			hero.Shift = CFrame.new(back * (BEHIND - 0.4) * (1 - r))
				* CFrame.new(0, from * (1 - r) + 3.0 * hop(r) + 2.6 * sin(r * pi), 0)
				* CFrame.new(0, 2.4, 0)
				* CFrame.Angles(-2 * pi * soft(r), 0, 0)
				* CFrame.new(0, -2.4, 0)
		elseif t >= DOWN and hero.Shift then
			hero.Shift = nil
		end

		-- Foam: more and more of it, and then it runs away.
		for i, foam in state.foam do
			local when = SPIN + 0.18 + i * 0.17
			local grow = pop(t - when, 0.6) * (1 - into(at(t, AWAY - 0.05 + 0.06 * i, AWAY + 0.32)))
			local x = ({ -2.3, 2.2, 0.2, -0.9 })[i]
			local near = ({ -2.6, -2.4, -2.0, 0.7 })[i]
			local much = ({ 1.3, 1.35, 1.7, 1.0 })[i]
				* (1 + 0.04 * sin(t * 8 + i))
				* (if t > OPEN and i == 3 then 1.25 else 1)
			if t > when and grow > 0.03 then
				foam:Put(flat(x * (0.7 + 0.3 * grow), -0.12, near), V(much * grow, much * 0.95 * grow, 0.4))
			else
				foam:Hide()
			end
		end

		-- The sock it kept for itself.
		if t > BURP and t < 3.56 then
			local r = at(t, BURP, HAT)
			local head = hero:Head().Position
			-- On her right horn, as on a hook.
			local top = V(0.98, head.Y - ground.Y + 1.75, 0)
			local door = V(0, Socks.DOOR.Y * BIG, -BEHIND + 0.4)
			local place = door:Lerp(V(top.X, top.Y, 1.1), r) + V(0, 2.8 * hop(r), 1.2 * hop(r))
			local lies = if r >= 1 then 1 else 0
			local flop = lies * 0.3 * exp(-(t - HAT) * 6) * sin((t - HAT) * 22)
			state.sock:Put(
				flat(place.X, place.Y, place.Z) * CFrame.Angles(0, 0, 9 * (1 - r) - 0.12 + flop),
				1.25 * (0.5 + 0.5 * out(r)) * (1 - into(at(t, 3.42, 3.55)))
			)
		else
			state.sock:Hide()
		end

		kit:Put(state.spot, flat(0, Socks.DOOR.Y * BIG, -BEHIND + 1))
		state.bubbles:Rate(if t > SPIN and t < OPEN then 1 else 0)
		if once("fall", 0.02) then
			sound("fall")
		elseif once("land", LAND) then
			sound("land")
			sound("clank")
			if kit.own and kit.stage then
				kit.stage.Camera:Shake(0.4)
			end
		elseif once("spin", SPIN) then
			sound("chuff")
		elseif once("spin2", SPIN + 0.45) then
			sound("wobble")
		elseif once("spin3", SPIN + 0.8) then
			sound("alarm")
		elseif once("open", OPEN) then
			hero:Show(1)
			hero:Pose("open")
			hero:Face("shout", 0.5)
			state.bubbles:Burst(16)
			sound("pop")
			sound("splash")
		elseif once("down", DOWN) then
			hero:Pose("land")
			hero:Face("dizzy", 0.75)
			sound("thud")
		elseif once("burp", BURP) then
			hero:Pose("stand")
			sound("gulp")
			state.bubbles:Burst(5)
		elseif once("hat", HAT) then
			hero:Pose("power")
			hero:Face("sad", 0.5)
			sound("plink")
		elseif once("away", AWAY) then
			hero:Face("smirk")
			sound("poof")
		end
	end,
	stop = function(state)
		state.kit.hero.Shift = nil
		state.kit.hero:Face(nil)
		state.kit.hero:Show(1)
	end,
}
