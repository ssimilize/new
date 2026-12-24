--!native
--[[
	Tiny Fleet: three ships as large as hands sail round her and are at war. It is about a biscuit. Whoever has it is shot at
	with a cork, shows a white flag and hands it over; the next one has loaded already. In the air they come along, all sails up.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Pals = require(Build.Pals)
local Ship = require(Build.Ship)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, pi, floor, exp = math.sin, math.cos, math.pi, math.floor, math.exp
local at, hop, pop = Ease.at, Ease.hop, Ease.pop

local ROUND = 4.2
local FIRE, HIT, GIVE, TAKEN = 1.3, 1.72, 2.2, 2.7

local function biscuit(kit: any): any
	return Toon.thing(kit, "crosswind.biscuit", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local path = {}
		for i = 0, 35 do
			local a = i / 36 * 2 * pi
			local r = 0.94 + 0.08 * cos(a * 12)
			table.insert(path, r * cos(a))
			table.insert(path, r * sin(a))
		end
		card:Rim(path, 0.17, k.ink)
		card:Fill(path, 0xE9A24C)
		card:Fill(Toon.oval(-0.05, 0.06, 0.78, 0.78), 0xFFC878)
		for _, p in { { -0.36, 0.3 }, { 0.32, 0.36 }, { 0.42, -0.24 }, { -0.12, -0.42 }, { 0.02, 0.02 } } do
			card:Fill(Toon.oval(p[1], p[2], 0.14, 0.12), 0x7A4328)
		end
		return card.shape
	end, { line = 0, tones = false })
end

local function flag(kit: any): any
	return Toon.thing(kit, "crosswind.flag", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Line({ { 0, 0 }, { 0, 1.5 } }, 0.2, k.ink, 1)
		card:Line({ { 0, 0.05 }, { 0, 1.45 } }, 0.09, 0xA8623A, 1)
		local cloth = Toon.Brush.smooth(
			{ { 0.05, 1.45 }, { 0.5, 1.56 }, { 1.0, 1.38 }, { 1.0, 0.72 }, { 0.5, 0.86 }, { 0.05, 0.74 } },
			true,
			3
		)
		card:Rim(cloth, 0.09, k.ink)
		card:Fill(cloth, 0xFFFFFF)
		return card.shape
	end, { line = 0, tones = false })
end

local function cork(kit: any): any
	return Toon.thing(kit, "crosswind.cork", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Rim({ -0.5, -0.36, 0.5, -0.28, 0.5, 0.28, -0.5, 0.36 }, 0.16, k.ink)
		card:Fill({ -0.5, -0.36, 0.5, -0.28, 0.5, 0.28, -0.5, 0.36 }, 0xD9A066)
		card:Fill({ 0.18, -0.3, 0.5, -0.28, 0.5, 0.28, 0.18, 0.3 }, 0xF7DDB0)
		return card.shape
	end, { line = 0, tones = false })
end

return {
	id = "crosswind",
	slot = "aura",
	name = "Tiny Fleet",
	line = "Three small ships sail around you. They are at war about a biscuit.",
	set = "crosswind",
	tier = 3,
	channels = { "main", "second", "metal" },
	budget = { particles = 20, parts = 20, lights = 0 },
	start = function(kit)
		local state: any = { ones = {}, rows = {}, angle = 0 }
		for i = 1, 3 do
			state.ones[i] = Toon.flip(kit, { Ship.boat(kit, i), Ship.boat(kit, i, true) })
			state.rows[i] = { at = V(0, 1, 0), air = V(0, 0, 0), size = 0.74, late = 0.05 }
			Toon.rest()
		end
		state.pack = Pack.new(kit, state.rows, "float")
		state.biscuit, state.flag, state.cork, state.star = biscuit(kit), flag(kit), cork(kit), Ship.bonk(kit)
		state.gun, state.wake = kit:Point(), kit:Point()
		state.smoke = kit:Spray(state.gun, {
			sprite = "puff",
			n = 6,
			life = { 0.3, 0.6 },
			speed = { 1, 2.5 },
			size = { { 0, 0.16 }, { 0.4, 0.44 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xE9E2F4 },
			from = "ball",
			drag = 2,
		})
		state.foam = kit:Spray(state.wake, {
			sprite = "puff",
			rate = 6,
			n = 8,
			life = { 0.5, 0.9 },
			speed = { 0.1, 0.4 },
			size = { { 0, 0.12 }, { 0.3, 0.32 }, { 1, 0 } },
			colour = { 0xFFFFFF, 0xDDEBFF },
			from = "ball",
		})
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		local t = kit.time
		state.angle += dt * 0.75
		for i, row in state.rows do
			local a = state.angle + i * 2 * pi / 3
			row.at = V(2.5 * cos(a), 1.35 + 0.16 * sin(t * 2.2 + i * 2), 2.2 * sin(a))
			row.air = V(2.6 * cos(a), 0.5 + 0.9 * sin(a), 1.4 + 1.2 * sin(a))
		end
		pack:Step(dt)
		local p, round = t % ROUND, floor(t / ROUND)
		local shooter, target = round % 3 + 1, (round - 1) % 3 + 1
		local size = pack.shown * (0.75 + 0.25 * pack.much)
		if size < 0.05 then
			for _, one in state.ones do
				one:Hide()
			end
			state.biscuit:Hide()
			state.flag:Hide()
			state.cork:Hide()
			state.star:Hide()
			return
		end
		local places = {}
		for i, one in state.ones do
			local mine = pack.ones[i]
			local own = Toon.upright(kit, mine.place)
			-- Which way it goes, as one sees it.
			local a = state.angle + i * 2 * pi / 3
			local way = CFrame.Angles(0, pack.look, 0) * V(-sin(a), 0, cos(a))
			local right = -own.XVector:Dot(way)
			local tilt = 0.09 * sin(t * 2.6 + i * 1.7)
			if i == shooter and p > FIRE then
				tilt += 0.4 * exp(-(p - FIRE) * 6) * (if right > 0 then 1 else -1)
			elseif i == target and p > HIT then
				tilt += 0.5 * exp(-(p - HIT) * 3.5) * sin((p - HIT) * 20)
			end
			own *= CFrame.Angles(0, 0, tilt)
			places[i] = own
			-- It turns: narrow for a moment.
			local s = 0.74 * size
			local thin = math.clamp(math.abs(right) * 2.4, 0.22, 1)
			one:Show(if right > 0 then 1 else 2, own, V(s * thin, s, 0.3))
		end
		local from, to = places[shooter], places[target]
		-- The biscuit rides over the mast of whoever has it, until it has to be given away.
		local high = V(0, 1.42 * size, 0)
		local place = to.Position + high
		if p > GIVE then
			local s = at(p, GIVE, TAKEN)
			place = (to.Position + high):Lerp(from.Position + high, s)
				+ V(0, if s > 0 and s < 1 then 1.1 * hop(s) else 0, 0)
		end
		local glad = if p > TAKEN then 1 + 0.35 * exp(-(p - TAKEN) * 6) * sin((p - TAKEN) * 24) else 1
		state.biscuit:Put(
			Toon.upright(kit, place) * CFrame.Angles(0, 0, 0.2 * sin(t * 2)),
			V(0.33, 0.33 * glad, 0.3) * size
		)
		if p > FIRE and p < HIT then
			local s = at(p, FIRE, HIT)
			local way = from.Position:Lerp(to.Position, s) + V(0, 0.35 + 0.9 * 4 * s * (1 - s), 0)
			state.cork:Put(Toon.upright(kit, way) * CFrame.Angles(0, 0, -s * 14), V(0.2, 0.2, 0.3) * size)
		else
			state.cork:Hide()
		end
		local hit = p - HIT
		if hit > 0 and hit < 0.28 then
			local much = 0.55 * pop(hit, 0.25) * (1 - at(hit, 0.18, 0.28)) * size
			state.star:Put(
				Toon.upright(kit, to.Position + V(0, 0.4, 0)) * CFrame.new(0, 0, -0.2),
				V(much, much, 0.3)
			)
		else
			state.star:Hide()
		end
		if hit > 0.15 and p < 3.7 then
			local much = 0.55 * math.min(pop(hit - 0.15, 0.4), 1.15) * (1 - at(p, 3.5, 3.7)) * size
			state.flag:Put(
				to * CFrame.new(0.35, 0.05, -0.12) * CFrame.Angles(0, 0, 0.35 * sin(t * 13)),
				V(much, much, 0.3)
			)
		else
			state.flag:Hide()
		end
		kit:Put(state.gun, from * CFrame.new(0, 0.1, 0))
		if state.shot ~= round and p > FIRE then
			state.shot = round
			state.smoke:Burst(6)
		end
		kit:Put(state.wake, places[floor(t * 6) % 3 + 1] * CFrame.new(0, -0.42 * size, 0))
	end,
}
