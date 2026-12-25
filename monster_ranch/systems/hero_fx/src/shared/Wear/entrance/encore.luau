--!native
--[[
	Stage Elevator: two spotlights look for her. They cross, stop, and the floor opens where they meet: she comes up on a round
	stage with her back to us, whirls round, and the club goes mad.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Fans = require(Build.Fans)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, pi = math.sin, math.cos, math.pi
local at, soft, out = Ease.at, Ease.soft, Ease.out

local MEET, OPEN, RISE, TOP, POSE, SINK, DOWN = 1.0, 1.15, 1.35, 2.0, 2.15, 2.95, 3.35
local HIGH = 1.45
-- Where the fans wait: to the side and to the front, seen by whoever looks.
local CLUB = { { -3.3, 0.6, 1.2, 1 }, { 3.2, 0.5, 1.3, 2 }, { -2.5, 1.9, 1.05, 4 }, { 2.4, 2.0, 1.1, 3 } }

return {
	id = "encore",
	slot = "entrance",
	name = "Stage Elevator",
	line = "Two spotlights look for you, the floor opens and the stage lifts you up.",
	set = "encore",
	tier = 3,
	seconds = 3.6,
	channels = { "main", "second", "accent", "glow", "metal", "hair" },
	budget = { particles = 48, parts = 30, lights = 1 },
	start = function(kit)
		local c = kit.colours
		local state: any = { done = {}, fans = {}, beams = {}, pools = {}, lamps = {}, jets = {} }
		for i = 1, 2 do
			state.beams[i], state.pools[i], state.lamps[i] = Fans.beam(kit, i), Fans.pool(kit), Fans.lamp(kit)
		end
		state.hole, state.drum = Fans.hole(kit), Fans.drum(kit)
		state.disc = Toon.flip(kit, { Fans.disc(kit, 1), Fans.disc(kit, 2) })
		state.lids = { Fans.lid(kit, 1), Fans.lid(kit, -1) }
		for i, row in CLUB do
			if kit.own or i <= 2 then
				state.fans[i] = {
					body = Fans.body(kit, row[4]),
					face = Toon.flip(
						kit,
						{ Fans.face(kit, "star"), Fans.face(kit, if i == 4 then "cry" else "cheer") }
					),
					stick = Fans.stick(kit, i % 3 + 1),
				}
			end
		end
		state.spot = kit:Point()
		state.paper = kit:Spray(state.spot, {
			sprite = "paper",
			n = 18,
			life = { 0.8, 1.4 },
			speed = { 8, 15 },
			size = { { 0, 0.36 }, { 0.8, 0.32 }, { 1, 0 } },
			colour = { c.accent, c.glow, 0xFFFFFF },
			from = "up",
			spread = 70,
			gravity = 12,
			drag = 2,
			turn = 320,
			glow = 0,
			behind = 1,
		})
		for i = 1, 2 do
			local point = kit:Point()
			state.jets[i] = {
				point = point,
				spray = kit:Spray(point, {
					sprite = "spark",
					rate = 20,
					life = { 0.35, 0.55 },
					speed = { 11, 15 },
					size = { { 0, 0.5 }, { 1, 0 } },
					colour = { 0xFFFFFF, if i == 1 then c.glow else c.accent },
					from = "up",
					spread = 9,
					gravity = 22,
					glow = 0.8,
				}),
			}
			state.jets[i].spray:Rate(0)
		end
		state.light = kit:Light(state.spot, { range = 14, strength = 0, colour = c.glow })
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
		local look = kit:Facing(ground + V(0, 3, 0)).LookVector * V(1, 0, 1)
		look = if look.Magnitude > 0.05 then look.Unit else V(0, 0, 1)
		local flat = CFrame.lookAt(ground, ground + look)
		local gone = at(t, SINK + 0.15, 3.55)

		-- The two lights: wide loops, one after the other over the middle, then they have her.
		local calm = soft(at(t, MEET - 0.4, MEET))
		for i = 1, 2 do
			local side = if i == 1 then 1 else -1
			local a = t * 5.2 + i * 1.9
			local x = side * (3.6 * cos(a * 0.8) + 1.2) * (1 - calm)
			local z = (1.6 * sin(a) + 0.4) * (1 - calm)
			local come = out(at(t, 0.05 * i, 0.25 + 0.05 * i)) * (1 - soft(gone))
			local wide = (1.25 + 0.75 * calm) * come
			local high = if t > OPEN
				then HIGH * soft(at(t, RISE + 0.3, TOP)) * (1 - soft(at(t, SINK, DOWN)))
				else 0
			local spot = (flat * CFrame.new(x, 0, -z)).Position
			local top = (flat * CFrame.new(side * 5.4, 10.6, 1.2)).Position
			if wide > 0.05 then
				if high < 0.05 then
					state.pools[i]:Put(
						CFrame.new(spot + V(0, 0.05 + 0.02 * i, 0)) * flat.Rotation,
						V(wide, 1, wide)
					)
				else
					state.pools[i]:Hide()
				end
				local down = spot + V(0, high, 0) - top
				local way = Toon.along(kit, top, top + down)
				state.beams[i]:Put(way, V(wide * 2, down.Magnitude, 0.5))
				state.lamps[i]:Put(way * CFrame.new(0, 0, -0.1), V(1.5, 1.5, 0.5) * come)
			else
				state.pools[i]:Hide()
				state.beams[i]:Hide()
				state.lamps[i]:Hide()
			end
		end

		-- The hatch, and what comes up through it.
		local open = soft(at(t, OPEN, OPEN + 0.22))
		local shut = 1 - soft(at(t, DOWN + 0.02, 3.55))
		if t > OPEN - 0.12 and shut > 0.02 then
			state.hole:Put(flat * CFrame.new(0, 0.1, 0), V(1.95, 1, 1.95) * shut)
			for i, side in { 1, -1 } do
				if open < 1 then
					state.lids[i]:Put(
						flat * CFrame.new(-side * 1.95 * open, 0.13, 0),
						V(1.95 * (1 - open) + 0.01, 1, 1.95 * out(at(t, OPEN - 0.12, OPEN)))
					)
				else
					state.lids[i]:Hide()
				end
			end
		else
			state.hole:Hide()
			state.lids[1]:Hide()
			state.lids[2]:Hide()
		end
		local rise = at(t, RISE, TOP)
		local up = -7 + (7 + HIGH) * (1 - (1 - rise) ^ 3) + 0.25 * sin(rise * pi) * rise
		up -= HIGH * soft(at(t, SINK, DOWN))
		if t > RISE and shut > 0.02 then
			if up > 0.1 then
				state.drum:Put(CFrame.new(ground + V(0, up, 0)) * flat.Rotation, V(1.75, 1, 1.75))
			else
				state.drum:Hide()
			end
			state.disc:Show(
				if up > -0.2 then math.floor(t / 0.25) % 2 + 1 else 0,
				CFrame.new(ground + V(0, math.max(up, 0.06) + 0.05, 0)) * flat.Rotation,
				V(1.75, 1, 1.75) * shut
			)
			-- Her back first.
			local turn = pi * (1 - soft(at(t, TOP - 0.12, POSE)))
			hero.Shift = if t < DOWN then CFrame.new(0, up + 0.08, 0) * CFrame.Angles(0, turn * 3, 0) else nil
		else
			state.drum:Hide()
			state.disc:Hide()
			if t >= DOWN then
				hero.Shift = nil
			end
		end

		-- The club: it holds its breath, then it does not.
		for i, one in state.fans do
			local row = CLUB[i]
			local size = row[3] * Ease.pop(t - 0.1 - i * 0.06, 0.8) * (1 - Ease.into(at(t, 3.3, 3.58)))
			if size < 0.05 then
				one.body:Hide()
				one.face:Hide()
				one.stick:Hide()
				continue
			end
			local wild = t > TOP
			local jump = if wild
				then 0.75 * Ease.hop(((t - TOP) / 0.36 + i * 0.5) % 1)
				else 0.12 * Ease.hop((t / 0.5 + i * 0.5) % 1)
			local place = (flat * CFrame.new(-row[1], 0.06 + jump, -row[2])).Position
			local lean = 0.12 * sin(t * 6 + i)
			local own = Toon.upright(kit, place) * CFrame.Angles(0, 0, lean)
			local scale = V(size, size, 0.4)
			one.body:Put(own, scale)
			one.face:Show(if wild then 2 else 1, one.body:On(own, scale), scale)
			one.stick:Put(
				own
					* CFrame.new(-0.44 * size, 0.55 * size, -0.12)
					* CFrame.Angles(0, 0, if wild then 0.7 * sin(t * 12 + i) else 0.2),
				scale
			)
		end

		for i, jet in state.jets do
			local side = if i == 1 then 1 else -1
			kit:Put(jet.point, flat * CFrame.new(side * 2.2, 0.1, 0.3))
			jet.spray:Rate(if t > TOP and t < TOP + 0.7 then 1 else 0)
		end
		kit:Put(state.spot, CFrame.new(ground + V(0, 2.2, 0)))
		state.light.Brightness = 1.1 * calm * (1 - gone)
		if once("search", 0.02) then
			sound("whoosh")
		elseif once("meet", MEET) then
			sound("clunk")
		elseif once("open", OPEN) then
			sound("slide")
		elseif once("rise", RISE) then
			hero:Show(1)
			hero:Pose("arrow")
			hero:Face("determined")
			sound("ratchet")
		elseif once("top", TOP) then
			sound("cheer")
		elseif once("pose", POSE) then
			hero:Pose("star")
			hero:Face("wink")
			sound("star")
			state.paper:Burst(18)
		elseif once("sink", SINK) then
			hero:Pose("wave")
			hero:Face("joy")
			sound("ratchet")
		elseif once("down", DOWN) then
			sound("tick")
		end
	end,
	stop = function(state)
		state.kit.hero.Shift = nil
		state.kit.hero:Face(nil)
		state.kit.hero:Show(1)
	end,
}
