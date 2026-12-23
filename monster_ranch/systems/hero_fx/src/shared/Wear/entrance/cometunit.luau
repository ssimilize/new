--!native
--[[
	Some Assembly Required: a cardboard box falls from the sky. It opens, a plan rolls out, helmet, chest, arms and boots fly
	out and snap together, click, click, click, until she stands there. She poses. Then something small falls on the ground
	before her: a screw. One is always left over. She looks at it, and would rather not have seen it.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)
local Unit = require(Build.Unit)
require(Build.Moves)

local V = Vector3.new
local sin, cos, exp, abs, pi = math.sin, math.cos, math.exp, math.abs, math.pi
local at, into, pop, hop = Ease.at, Ease.into, Ease.pop, Ease.hop

local LAND, OPEN, CLICK, HERE, LEFT, DOWN, GONE = 0.32, 0.55, 1.0, 1.72, 2.1, 2.42, 3.1
local BEHIND, SIZE = 2.9, 1.18

-- What comes when: name, left?, the moment it snaps in.
local ROWS = {
	{ "boot", false, 0 },
	{ "boot", true, 0.09 },
	{ "chest", false, 0.2 },
	{ "wing", false, 0.31 },
	{ "wing", true, 0.36 },
	{ "arm", false, 0.45 },
	{ "arm", true, 0.5 },
	{ "helmet", false, 0.62 },
}

return {
	id = "cometunit",
	slot = "entrance",
	name = "Some Assembly Required",
	line = "Delivered in a box, with a plan. There is always one screw left over.",
	set = "cometunit",
	tier = 3,
	seconds = 3.7,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 30, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { done = {}, parts = {} }
		state.box = Toon.flip(kit, { Unit.box(kit, false), Unit.box(kit, true) })
		state.plan, state.screw = Unit.plan(kit), Unit.screw(kit)
		state.shades = { Toon.shade(kit), Toon.shade(kit) }
		for i, row in ROWS do
			state.parts[i] = Unit.part(kit, row[1], row[2])
		end
		state.spot = kit:Point()
		state.snaps = kit:Spray(state.spot, {
			sprite = "star",
			n = 10,
			life = { 0.25, 0.5 },
			speed = { 3, 8 },
			size = { { 0, 0.5 }, { 1, 0 } },
			colour = { 0xFFFFFF, kit.colours.glow, kit.colours.accent },
			from = "ball",
			drag = 4,
			glow = 0.8,
			behind = 1,
		})
		state.dust = kit:Spray(state.spot, {
			sprite = "puff",
			n = 8,
			life = { 0.35, 0.7 },
			speed = { 4, 9 },
			size = { { 0, 0.5 }, { 0.4, 1.1 }, { 1, 0 } },
			colour = { 0xE8D3B0, 0xD9A066 },
			from = "ring",
			drag = 4,
			glow = 0,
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

		-- The box.
		if t < GONE + 0.35 then
			local s = t - LAND
			local high = 15 * (1 - into(at(t, 0, LAND)))
			local flat = if s > 0 then exp(-s * 9) * cos(s * 24) else 0
			local kick = if t > OPEN then exp(-(t - OPEN) * 8) * sin((t - OPEN) * 26) else 0
			local small = 1 - into(at(t, GONE, GONE + 0.3))
			state.box:Show(
				if t < OPEN then 1 else 2,
				face
					* CFrame.new(0, high, BEHIND)
					* CFrame.Angles(0, 0, 0.12 * (1 - at(t, 0, LAND)) + 0.03 * kick),
				V(
					1.65 * (1 + 0.22 * flat - 0.1 * kick) * small,
					1.65 * (1 - 0.25 * flat + 0.14 * kick) * small,
					0.4
				)
			)
			state.shades[1]:Put(
				CFrame.new(ground + V(0, 0.03, 0) - face.LookVector * BEHIND),
				V(3.3, 1, 1.3) * at(t, 0, LAND) * small
			)
		else
			state.box:Hide()
			state.shades[1]:Hide()
		end
		-- The plan stands in the air as long as one builds.
		local shown = pop(t - OPEN - 0.05, 0.6) * (1 - into(at(t, HERE + 0.1, HERE + 0.35)))
		if t > OPEN + 0.05 and shown > 0.02 then
			state.plan:Put(
				face
					* CFrame.new(-3.6, 1.2 + 3.0 * shown + 0.1 * sin(t * 3), BEHIND - 0.8)
					* CFrame.Angles(0, 0, 0.09 + 0.04 * sin(t * 2.3)),
				V(1.15 * math.min(shown * 1.4, 1.05), 1.15 * shown, 0.3)
			)
		else
			state.plan:Hide()
		end

		-- The parts: up out of the box, once around, and in.
		for i, thing in state.parts do
			local row = ROWS[i]
			local snap = CLICK + row[3]
			local from = OPEN + 0.02 * i
			if t < from or t >= HERE then
				thing:Hide()
				continue
			end
			local side = if row[2] then -1 else 1
			local own = Unit.PLACES[row[1]]
			local home = V(-side * own[1], own[2], -own[3]) * SIZE
			local place, turn, size
			if t < snap then
				local s = at(t, from, snap)
				local a = i * 2.4 + 5 * s
				local wide = 3.1 * sin(s * pi) ^ 0.6
				local loose = V(
					cos(a) * wide,
					3.0 + 2.6 * hop(math.min(s * 1.1, 1)) + 0.7 * sin(a),
					BEHIND * (1 - s) - 0.6 * s
				)
				place = loose:Lerp(home, into(s))
				turn = (1 - s) * (6 + i) * side
				size = SIZE * (0.35 + 0.65 * math.min(s * 3, 1))
			else
				local s = t - snap
				place = home
				turn = 0.12 * exp(-s * 10) * sin(s * 40)
				size = SIZE * (1 + 0.28 * exp(-s * 12) * cos(s * 26))
				if once("snap" .. i, snap) then
					kit:Put(state.spot, face * CFrame.new(home))
					state.snaps:Burst(if i == #ROWS then 8 else 4)
					sound(if i == #ROWS then "clank" elseif i % 2 == 0 then "tick" else "plink")
				end
			end
			thing:Put(face * CFrame.new(place) * CFrame.Angles(0, 0, turn), V(size, size, 0.35))
		end

		-- The one that is left over.
		if t > LEFT and t < GONE + 0.4 then
			local s = at(t, LEFT, DOWN)
			local r = t - DOWN
			local x = -1.5
			local high = if r < 0 then 5.2 * (1 - s * s) else 1.1 * abs(sin(r * 7.5)) * exp(-r * 4)
			local turn = if r < 0
				then 7 * s
				else 7 + 0.95 * math.min(r * 3, 1) + 0.25 * sin(r * 14) * exp(-r * 2)
			local small = 1 - into(at(t, GONE + 0.1, GONE + 0.35))
			state.screw:Put(face * CFrame.new(x, 0.55 + high, -1.5) * CFrame.Angles(0, 0, turn), 1.0 * small)
			state.shades[2]:Put(
				CFrame.new((face * CFrame.new(x, 0.04, -1.5)).Position),
				V(0.6, 1, 0.45) * (if r < 0 then s else 1) * small
			)
		else
			state.screw:Hide()
			state.shades[2]:Hide()
		end

		if once("land", LAND) then
			kit:Put(state.spot, CFrame.new(ground + V(0, 0.4, 0) - face.LookVector * (BEHIND - 0.6)))
			state.dust:Burst(8)
			sound("thud")
		elseif once("open", OPEN) then
			sound("unwrap")
			sound("pop")
		elseif once("here", HERE) then
			hero:Show(1)
			hero:Pose("power")
			hero:Face("smirk", 0.9)
			kit:Put(state.spot, face * CFrame.new(0, 2.4, 0.4))
			state.snaps:Burst(10)
			sound("perfect")
		elseif once("left", DOWN) then
			hero:Pose("stand")
			hero:Face("surprised", 0.55)
			sound("plink")
		elseif once("oh", DOWN + 0.55) then
			hero:Face("wobble", 0.7)
			sound("wobble")
		end
	end,
	stop = function(state)
		state.kit.hero:Face(nil)
		state.kit.hero:Show(1)
	end,
}
