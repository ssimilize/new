--!native
--[[
	Three, Two, One: the picture every old film begins with stands on the ground, a hand goes round, 3, 2. At 1 there is somebody
	behind the paper, one sees her shade grow. She does not wait for the zero. The figure 1 falls out with her, lands on
	its foot, stands, and falls over. Behind them the screen rolls up.
]]
local Build = script.Parent.Parent.Parent.Build
local Come = require(Build.Come)
local Ease = require(Build.Ease)
local Nitrate = require(Build.Nitrate)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, exp, floor, min = math.sin, math.cos, math.exp, math.floor, math.min
local at, out, into, pop, hop = Ease.at, Ease.out, Ease.into, Ease.pop, Ease.hop

local FIRST, EACH = 0.2, 0.62
local BURST = FIRST + 3 * EACH - 0.1
local LAND, FALLS, FLAT, ROLL, GONE = BURST + 0.36, BURST + 0.95, BURST + 1.25, 3.05, 3.4
local BEHIND = -1.6

return {
	id = "taketwo",
	slot = "entrance",
	name = "Three, Two, One",
	line = "Old films count down before they begin. You do not wait for the zero.",
	set = "taketwo",
	tier = 3,
	seconds = 3.6,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 36, parts = 24, lights = 0 },
	start = function(kit)
		local c = kit.colours
		local state: any = { come = Come.new(kit) }
		state.leader = Nitrate.leader(kit)
		Toon.rest()
		state.sweep, state.one = Nitrate.sweep(kit), Nitrate.one(kit)
		Toon.rest()
		state.scratch, state.shade = Nitrate.scratch(kit), Toon.shade(kit)
		state.spot = kit:Point()
		state.spot.Size = V(3, 4, 0.3)
		state.bits = kit:Spray(state.spot, {
			sprite = "paper",
			n = 36,
			life = { 0.7, 1.3 },
			speed = { 7, 15 },
			size = { { 0, 0.55 }, { 0.8, 0.45 }, { 1, 0 } },
			colour = { c.second, c.metal, c.accent },
			from = "ball",
			drag = 1.6,
			gravity = 16,
			spin = 260,
			glow = 0,
		})
		return state
	end,
	step = function(state)
		local kit, come = state.kit, state.come
		come:Step()
		local t = come.t
		local tick = Nitrate.tick(t)

		-- ─── The picture. It snaps down like a blind, and up again ───
		local open = min(pop(t, 0.9), 1.06) * (1 - into(at(t, ROLL, GONE)))
		local count = t - FIRST
		local which = if t >= BURST then 4 else math.clamp(floor(count / EACH) + 1, 1, 3)
		-- Every picture stands a hair beside the one before.
		local shiver = 0.05 * (((tick * 12) * 5) % 3 - 1)
		if open > 0.02 then
			local place = come:At(shiver, 0.02, BEHIND)
			state.leader:Show(which, place, V(1, open, 0.5))
			local s = (count % EACH) / EACH
			if count > 0 and t < BURST and open > 0.95 then
				state.sweep:Show(
					min(floor(s * 8) + 1, 8),
					place * CFrame.new(0, 3.2 * open, -0.06),
					V(1, open, 0.3)
				)
			else
				state.sweep:Hide()
			end
		else
			state.leader:Hide()
			state.sweep:Hide()
		end
		if t > 0.1 and t < ROLL and floor(tick * 12) % 5 < 2 then
			state.scratch:Put(come:At(2.4 * sin(floor(tick * 12) * 2.3), 0.5, BEHIND + 0.5), V(2, 5.4, 0.3))
		else
			state.scratch:Hide()
		end

		-- ─── Somebody comes nearer behind the paper ───
		local shade = at(t, BURST - 0.5, BURST)
		if shade > 0 and t < BURST then
			local size = 0.4 + 1.7 * Nitrate.tick(shade * 0.5) * 2
			state.shade:Put(
				come:At(0, 3.1, BEHIND + 0.35) * CFrame.Angles(-math.pi / 2, 0, 0),
				V(size * 0.8, 1, size)
			)
		elseif t >= BURST then
			state.shade:Put(come:Flat(0, 0), V(1.5, 1, 1.5) * (1 - at(t, ROLL, GONE) * 0.98))
		else
			state.shade:Hide()
		end

		-- ─── She ───
		if t >= BURST and t < LAND then
			local s = at(t, BURST, LAND)
			come:She(0, 1.1 * (1 - s) + 1.3 * hop(s))
		elseif t >= LAND and not state.home then
			state.home = true
			come:Home()
		end

		-- ─── The figure ───
		if t > BURST then
			local s = at(t, BURST, BURST + 0.5)
			local x, y = 3.0 * out(s), 2.2 * (1 - s) + 3.2 * hop(s)
			local tall, turn = 1, 6.283 * s
			if s >= 1 then
				local since = t - BURST - 0.5
				tall = 1 - 0.3 * exp(-since * 9) * cos(since * 30)
				-- It stands. It does not.
				turn = 0.12 * sin(since * 13) * at(since, 0.05, 0.3) + 1.5 * into(at(t, FALLS, FLAT)) -- away from her
				if t > FLAT then
					turn = 1.5 - 0.16 * hop(at(t, FLAT, FLAT + 0.16))
				end
			end
			local size = 1 - into(at(t, GONE - 0.1, GONE + 0.12))
			if size > 0.03 then
				state.one:Show(
					if t > FLAT then 2 else 1,
					come:At(x, y, 1.0)
						* CFrame.new(0, if s < 1 then 1.3 else 0, 0)
						* CFrame.Angles(0, 0, turn)
						* CFrame.new(0, if s < 1 then -1.3 else 0, 0),
					V(size / tall, size * tall, 0.3)
				)
			else
				state.one:Hide()
			end
		else
			state.one:Hide()
		end

		kit:Put(state.spot, come:At(0, 3, BEHIND + 0.6))
		if come:Once("snap", 0) then
			come:Sound("unwrap", 0.8)
		elseif come:Once("three", FIRST) then
			come:Sound("blip")
		elseif come:Once("two", FIRST + EACH) then
			come:Sound("blip")
			come:Sound("ratchet", 0.5)
		elseif come:Once("one", FIRST + 2 * EACH) then
			come:Sound("blip", 1.2)
		elseif come:Once("burst", BURST) then
			come:She(0, 1.1)
			come:Here("star", "joy", 0.9)
			come:Sound("rip")
			come:Sound("cheer", 0.6)
			state.bits:Burst(36)
		elseif come:Once("land", LAND) then
			come:Sound("land")
			kit.hero:Pose("cheer")
		elseif come:Once("plonk", BURST + 0.5) then
			come:Sound("clunk", 0.8)
		elseif come:Once("over", FLAT) then
			come:Sound("clank", 0.7)
			kit.hero:Pose("wave")
			kit.hero:Face("wink", 0.6)
		elseif come:Once("roll", ROLL) then
			come:Sound("roll", 0.8)
		end
	end,
	stop = function(state)
		state.come:Away()
	end,
}
