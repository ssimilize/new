--!native
--[[
	Reads Along: her book flies beside her, open, and reads itself aloud. Letters climb out of the page in a row, and before her
	knees they are what they say: a ship, a whale, a mushroom, a comet. On the other side they fall apart into letters again and
	hurry back behind her into the book, which turns the page.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)
local Witch = require(Build.Witch)

local V = Vector3.new
local sin, cos, abs, exp, clamp, floor, pi =
	math.sin, math.cos, math.abs, math.exp, math.clamp, math.floor, math.pi
local at, soft, pop, into = Ease.at, Ease.soft, Ease.pop, Ease.into

local CHAPTER = 4.2
local TOLD = { "ship", "whale", "mushroom", "comet" }
local BEGIN, ACT, BREAK, HOME = 0.35, 1.15, 2.75, 3.75

return {
	id = "moonwitch",
	slot = "aura",
	name = "Reads Along",
	line = "Your book reads itself aloud, and what it says sails round your knees.",
	set = "moonwitch",
	tier = 4,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 14, parts = 14, lights = 1 },
	start = function(kit)
		local state: any = { letters = {}, chapter = -1 }
		state.pack = Pack.new(kit, { { at = V(2.75, 2.35, -0.25), air = V(2.2, -0.9, 2.2) } }, "float")
		state.book = Toon.flip(kit, { Witch.book(kit, 1), Witch.book(kit, 2), Witch.book(kit, 3) })
		state.page = Witch.page(kit)
		for i = 1, if kit.own then 4 else 3 do
			state.letters[i] = Witch.scribble(kit, i)
		end
		local actors = {}
		for i, kind in TOLD do
			actors[i] = Witch.actor(kit, kind)
		end
		state.actor = Toon.flip(kit, actors)
		state.low = kit:Point()
		state.dust = kit:Spray(state.low, {
			sprite = "star",
			n = 7,
			life = { 0.35, 0.7 },
			speed = { 1.5, 4 },
			size = { { 0, 0.1 }, { 0.3, 0.42 }, { 1, 0 } },
			colour = { kit.colours.glow, 0xFFFFFF, kit.colours.accent },
			from = "ball",
			drag = 4,
			glow = 0.5,
		})
		state.light = kit:Light(state.low, { range = 8, strength = 0, colour = kit.colours.glow })
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t, shown = kit.time, pack.shown
		local much = shown * (0.75 + 0.25 * pack.much)
		local here = pack.here
		local view = Toon.upright(kit, here)
		local right, out = -view.RightVector, view.LookVector
		local chapter, p = floor(t / CHAPTER), t % CHAPTER
		local kind = chapter % #TOLD + 1

		-- The book: it flies with its covers, the faster the more.
		local one = pack.ones[1]
		local busy = clamp(pack.speed / 8, 0, 1)
		if pack.air then
			busy = 1
		end
		state.busy = (state.busy or 0) + (busy - (state.busy or 0)) * (1 - exp(-dt * 6))
		local flap = 1 - (0.05 + 0.4 * state.busy) * (0.5 + 0.5 * sin(t * (3 + 13 * state.busy)))
		local size = 0.72 * much
		local lean = clamp(-one.fast:Dot(right) * 0.025, -0.35, 0.35) + 0.05 * sin(t * 1.7)
		local own = Toon.upright(kit, one.place) * CFrame.Angles(0, 0, -lean)
		local shown_page = (chapter + (if p > HOME + 0.2 then 1 else 0)) % 3 + 1
		if size > 0.03 then
			local scale = V(size * flap, size * (1.06 - 0.06 * flap), 0.4)
			state.book:Show(shown_page, own, scale)
			local turn = at(p, HOME, HOME + 0.4)
			if turn > 0 and turn < 1 then
				state.page:Put(
					own * CFrame.new(0, 0.04 * size, -0.12),
					V(
						scale.X * math.max(abs(cos(turn * pi)), 0.04),
						scale.Y * (1 + 0.12 * sin(turn * pi)),
						0.3
					)
				)
			else
				state.page:Hide()
			end
		else
			state.book:Hide()
			state.page:Hide()
		end

		-- Its way: s 0 the page, 0.5 before her knees, 1 beyond her, and behind her back again to 2.
		local function way(s: number): Vector3
			local base = one.place + V(0, 0.8 * size, 0)
			local a = pi * (1 - s)
			local place
			if s <= 1 then
				local dip = sin(a) ^ 1.5
				place = here + right * (2.8 * cos(a)) + out * (2.1 * sin(a)) + V(0, 2.7 - 1.75 * dip, 0)
			else
				place = here + right * (3.1 * cos(a)) + out * (1.7 * sin(a)) + V(0, 2.7 - 1.1 * sin(a), 0)
			end
			if pack.air then
				place -= pack.way * 0.11 + V(0, 2.4, 0)
			end
			-- Near the book it is the book's place that counts.
			local near = math.max(1 - s * 5, (s - 1.8) * 5, 0)
			return place:Lerp(base, near)
		end
		for i, letter in state.letters do
			local late = 0.13 * (i - 1)
			local s, big = 0, 0
			if p < ACT + 0.12 then
				s = 0.36 * soft(at(p, BEGIN + late, ACT + late * 0.4))
				big = pop(p - BEGIN - late, 0.8) * (1 - at(p, ACT, ACT + 0.12))
			elseif p > BREAK then
				s = 0.72 + 1.28 * soft(at(p, BREAK + late, HOME - 0.35 + late))
				big = pop(p - BREAK, 0.9) * (1 - into(at(p, HOME - 0.45 + late, HOME - 0.3 + late)))
			end
			local wide = 0.72 * much * big
			if wide > 0.03 then
				local bounce = 0.14 * sin(t * 8 + i * 1.4)
				letter:Put(
					Toon.upright(kit, way(s) + V(0, bounce, 0) + out * 0.06 * i)
						* CFrame.Angles(0, 0, 0.3 * sin(t * 5 + i * 2)),
					V(wide, wide, 0.3)
				)
			else
				letter:Hide()
			end
		end
		local big = pop(p - ACT, 0.7) * (1 - into(at(p, BREAK - 0.08, BREAK + 0.06)))
		local wide = (if kind == 4 then 0.95 else 0.88) * much * big
		if wide > 0.03 then
			local r = at(p, ACT, BREAK)
			local s = 0.3 + 0.42 * r
			local place, roll, stretch = way(s), 0, 1
			local slope = -0.4 * cos(pi * s)
			if kind == 1 then
				roll = 0.16 * sin(t * 4)
				place += V(0, 0.12 * sin(t * 4 + 1), 0)
			elseif kind == 2 then
				roll = -slope + 0.22 * sin(t * 5)
				place += V(0, 0.28 * sin(t * 5 + 1.2), 0)
			elseif kind == 3 then
				-- It hops.
				local h = abs(sin(t * 6.5))
				place += V(0, 0.5 * h - 0.15, 0)
				stretch = 0.86 + 0.24 * h
			else
				roll = -slope
			end
			state.actor:Show(
				kind,
				Toon.upright(kit, place + out * 0.2) * CFrame.Angles(0, 0, roll),
				V(wide / math.sqrt(stretch), wide * stretch, 0.3)
			)
			kit:Put(state.low, CFrame.new(place))
		else
			state.actor:Hide()
			kit:Put(state.low, CFrame.new(way(if p < ACT then 0.3 else 0.72)))
		end
		-- A puff of stars when the letters become a thing, and when it becomes letters.
		local now = if p >= BREAK then 2 elseif p >= ACT then 1 else 0
		if now ~= state.now then
			if now > 0 and shown > 0.5 then
				state.dust:Burst(7)
			end
			state.now = now
		end
		state.light.Brightness = 0.55 * much * pack.much
	end,
}
