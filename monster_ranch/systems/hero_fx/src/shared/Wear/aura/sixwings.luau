--!native
--[[
	One Too Many: she wears more halos than she needs, one on the other, and a fat bird sits on top. It is one too many: the
	uppermost slides off, falls beside her, dances on the ground like a coin and jumps back up. The bird has seen nothing.
	In flight the halos follow her in a slanting pile, the bird flaps behind them.
]]
local Build = script.Parent.Parent.Parent.Build
local Choir = require(Build.Choir)
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, floor, clamp, pi = math.sin, math.cos, math.exp, math.floor, math.clamp, math.pi
local at, soft, into, hop = Ease.at, Ease.soft, Ease.into, Ease.hop

local ROUND = 6.4
local TIP, FALL, DOWN, JUMP, BACK = 1.7, 2.1, 2.5, 4.35, 4.95
local SIZE = 0.82

return {
	id = "sixwings",
	slot = "aura",
	name = "One Too Many",
	line = "Halos pile up over your head. The top one always falls, dances and jumps back.",
	set = "sixwings",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 10, parts = 20, lights = 1 },
	start = function(kit)
		local state: any = { halos = {}, late = {} }
		for i = 1, if kit.own then 3 else 2 do
			state.halos[i] = Choir.halo(kit)
		end
		state.bird = Toon.flip(kit, {
			Choir.bird(kit, 1, "shut"),
			Choir.bird(kit, 1, "wrong"),
			Choir.bird(kit, 1, "joy"),
			Choir.bird(kit, 1, "left"),
		})
		state.wings = { Choir.wing(kit, 1), Choir.wing(kit, 1, true) }
		state.shade = Toon.shade(kit)
		state.pack = Pack.new(kit, {}, "float")
		state.high = kit:Point()
		state.high.Size = V(4, 2, 4)
		state.feathers = kit:Spray(state.high, {
			sprite = "feather",
			rate = 1.4,
			life = { 2, 3 },
			speed = { 0.4, 1 },
			size = { { 0, 0 }, { 0.1, 0.34 }, { 0.85, 0.3 }, { 1, 0 } },
			colour = { 0xFFFFFF, kit.colours.second },
			from = "down",
			spread = 60,
			gravity = 1.1,
			drag = 1,
			turn = 70,
			glow = 0,
		})
		state.light = kit:Light(state.high, { range = 9, strength = 0, colour = kit.colours.glow })
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t, shown, much = kit.time, pack.shown, pack.much
		local many = #state.halos
		local head = kit.hero:Head().Position
		local face = Toon.upright(kit, head)
		local right, back = -face.RightVector, -face.LookVector
		-- What moves on, leaves the pile a little behind; the higher, the more.
		state.drag = (state.drag or Vector3.zero):Lerp(pack.way * -0.03, 1 - exp(-dt * 7))
		local drag = state.drag
		if drag.Magnitude > 0.95 then
			drag = drag.Unit * 0.95
		end
		local p = t % ROUND
		local side = if floor(t / ROUND) % 2 == 0 then 1 else -1
		-- In the air nothing falls.
		state.calm = (state.calm or 0)
			+ ((if pack.quiet and pack.floor then 1 else 0) - (state.calm or 0)) * (1 - exp(-dt * 10))
		if p < TIP or p > BACK then
			state.plays = pack.quiet and pack.floor ~= nil
		end
		local plays = state.plays and state.calm > 0.5 and p > TIP
		local jolt = if p > BACK and plays then exp(-(p - BACK) * 7) * sin((p - BACK) * 24) else 0
		local size = SIZE * shown * (0.7 + 0.3 * much)
		local top = head
		for i, halo in state.halos do
			if size < 0.04 then
				halo:Hide()
				continue
			end
			local sway = 0.05 * sin(t * 1.7 + i * 1.1)
			local home = head
				+ V(0, 2.5 + 0.36 * i - 0.07 * i * jolt, 0)
				+ right * sway * i
				+ drag * (0.8 + 0.7 * i)
			local lean =
				CFrame.Angles(0.1 * sin(t * 1.3 + i) + 0.05 * i * jolt, 0, 0.1 * cos(t * 1.1 + i * 2))
			if i < many or not plays or p > BACK then
				halo:Put(CFrame.new(home) * lean, size)
				top = home
			elseif p < FALL then
				-- It tips over the edge.
				local s = into(at(p, TIP, FALL))
				halo:Put(
					CFrame.new(home + right * side * 0.9 * s + V(0, 0.12 * s, 0))
						* face.Rotation
						* CFrame.Angles(0, 0, side * 0.75 * s),
					size
				)
			else
				local ground = V(pack.here.X, pack.floor or pack.here.Y, pack.here.Z)
					+ right * side * 2.35
					- back * 0.9
				if p < DOWN then
					local s = at(p, FALL, DOWN)
					local from = home + right * side * 0.9
					local place = from:Lerp(ground + V(0, size * 0.8, 0), s)
					place = V(place.X, from.Y + (ground.Y + size * 0.8 - from.Y) * s * s, place.Z)
					halo:Put(
						CFrame.new(place) * face.Rotation * CFrame.Angles(0, 0, side * (0.75 + 0.35 * s)),
						size
					)
				elseif p < JUMP then
					-- Like a coin: it leans less and less and turns faster and faster.
					local s = at(p, DOWN, JUMP)
					local tilt = 1.05 * (1 - s) ^ 1.4 + 0.05
					local round = side * (4 * (p - DOWN) + 5.5 * (p - DOWN) ^ 2.1)
					local bounce = 0.55 * hop(clamp(s * 5, 0, 1))
					halo:Put(
						CFrame.new(ground + V(0, size * sin(tilt) + 0.12 + bounce, 0))
							* CFrame.Angles(0, round, 0)
							* CFrame.Angles(tilt, 0, 0)
							* CFrame.Angles(0, -round * 0.8, 0),
						size
					)
				else
					local s = at(p, JUMP, BACK)
					local place = (ground + V(0, 0.15, 0)):Lerp(home, soft(s)) + V(0, 2.4 * hop(s), 0)
					halo:Put(CFrame.new(place) * CFrame.Angles(side * 2 * pi * s, 0, 0), size)
				end
			end
		end
		-- The bird sits on what is left.
		local low = head + V(0, 2.5 + 0.36 * (many - 1), 0) + drag * (0.8 + 0.7 * (many - 1))
		local falls = plays and p > TIP + 0.15 and p < BACK
		local flap = pack.air or pack.speed > 6 or (falls and p < DOWN + 0.4)
		local seat = if falls and p > DOWN + 0.4 then low else top
		if falls and p <= DOWN + 0.4 then
			seat = top + V(0, 0.5, 0)
		end
		if pack.air then
			seat = top - pack.way * 0.035 + V(0, 0.5 + 0.25 * sin(t * 6), 0)
		end
		state.seat = (state.seat or seat):Lerp(seat, 1 - exp(-dt * (if pack.air then 16 else 11)))
		if (state.seat - seat).Magnitude > 6 then
			state.seat = seat
		end
		local big = 0.5 * size / SIZE
		if big > 0.04 then
			local mood = if falls and p < DOWN + 0.4
				then 2
				elseif falls and p < JUMP then 4
				elseif p > BACK and p < BACK + 1.1 then 3
				else 1
			local hopping = if p > BACK and plays then 0.35 * hop(at(p, BACK, BACK + 0.3)) else 0
			local own = Toon.upright(kit, state.seat + V(0, big + 0.12 + hopping, 0))
				* CFrame.Angles(0, 0, 0.05 * sin(t * 2.4))
			state.bird:Show(mood, own, V(big * (1 + 0.06 * jolt), big * (1 - 0.1 * jolt), 0.4))
			for i, wing in state.wings do
				local s = if i == 1 then 1 else -1
				if flap then
					wing:Put(
						own * CFrame.new(-s * 0.8 * big, 0, 0.12) * CFrame.Angles(0, 0, s * 0.7 * sin(t * 30)),
						big * 1.3
					)
				else
					wing:Hide()
				end
			end
		else
			state.bird:Hide()
			state.wings[1]:Hide()
			state.wings[2]:Hide()
		end
		if plays and p > FALL and p < BACK - 0.1 and pack.floor then
			local ground = V(pack.here.X, pack.floor + 0.04, pack.here.Z) + right * side * 2.35 - back * 0.9
			local s = if p < DOWN then at(p, FALL, DOWN) else 1 - at(p, JUMP, JUMP + 0.3)
			state.shade:Put(CFrame.new(ground), V(0.95 * s, 1, 0.95 * s))
		else
			state.shade:Hide()
		end
		kit:Put(state.high, CFrame.new(head + V(0, 1.4, 0)))
		state.feathers:Rate(much * shown)
		state.light.Brightness = 0.6 * much * shown
	end,
}
