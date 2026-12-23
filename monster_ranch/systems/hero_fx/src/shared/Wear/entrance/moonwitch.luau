--!native
--[[
	Wrong Page: a book as large as a bed falls from the sky and opens. Out comes a frog in a hat that is too large. It looks at
	us; it looks to the side; this cannot be right. The page turns: a mushroom. The page turns again: she. The frog has another
	look, they wear the same hat, and then the book eats it and shuts.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Toon = require(Build.Toon)
local Witch = require(Build.Witch)
require(Build.Moves)

local V = Vector3.new
local sin, cos, exp, abs, pi = math.sin, math.cos, math.exp, math.abs, math.pi
local at, into, pop, hop = Ease.at, Ease.into, Ease.pop, Ease.hop

local LAND, OPEN, FROG, DOUBT, TURN, WRONG, AGAIN, SHE = 0.4, 0.5, 0.62, 1.2, 1.5, 1.68, 2.02, 2.22
local BESIDE, SNAP, GONE = 2.62, 3.25, 3.45
local BIG = 2.75

return {
	id = "moonwitch",
	slot = "entrance",
	name = "Wrong Page",
	line = "Your book opens. A frog. It turns the page.",
	set = "moonwitch",
	tier = 4,
	seconds = 3.8,
	channels = { "main", "second", "accent", "metal", "glow" },
	budget = { particles = 30, parts = 16, lights = 0 },
	start = function(kit)
		local state: any = { done = {} }
		state.book =
			Toon.flip(kit, { Witch.book(kit, 0), Witch.book(kit, 2), Witch.book(kit, 3), Witch.book(kit, 1) })
		state.page, state.shade = Witch.page(kit), Toon.shade(kit)
		state.frog = Toon.flip(kit, {
			Witch.frog(kit, "calm"),
			Witch.frog(kit, "croak"),
			Witch.frog(kit, "blink"),
			Witch.frog(kit, "side"),
		})
		state.shroom = Witch.actor(kit, "mushroom")
		state.spot = kit:Point()
		state.spot.Size = V(4, 0.6, 1)
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 30,
			life = { 0.5, 1.0 },
			speed = { 6, 13 },
			size = { { 0, 0.2 }, { 0.3, 0.7 }, { 1, 0 } },
			colour = { kit.colours.glow, 0xFFFFFF, 0xFF8FC0, kit.colours.accent },
			from = "up",
			spread = 60,
			drag = 2,
			gravity = 9,
			glow = 0.4,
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
		end
		local ground, face = state.ground, state.face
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

		-- The book.
		local fall = into(at(t, 0.04, LAND))
		local s = t - LAND
		local squash = if s > 0 then 0.22 * exp(-s * 8) * cos(s * 24) else 0
		local shut = into(at(t, GONE + 0.08, GONE + 0.32))
		local size = BIG * (1 - shut)
		local place = face
			* CFrame.new(0, 17 * (1 - fall) + 5 * shut, 1.5)
			* CFrame.Angles(0, 0, 0.5 * (1 - fall) + 2.5 * shut)
		if size > 0.04 then
			if t < OPEN then
				state.book:Show(1, place, V(size * 0.85 * (1 + squash), size * 0.85 * (1 - squash), 0.3))
			elseif t < SNAP + 0.05 then
				local o = pop(t - OPEN, 0.8)
				local shake = if t > SNAP - 0.12 then 0.05 * sin(t * 70) else 0
				state.book:Show(
					if t < TURN + 0.13 then 2 elseif t < AGAIN + 0.13 then 3 else 4,
					place * CFrame.Angles(0, 0, shake),
					V(size * (0.45 + 0.55 * o), size * (1 - 0.6 * squash), 0.3)
				)
			else
				local r = t - SNAP - 0.05
				local jolt = 0.16 * exp(-r * 12) * cos(r * 34)
				state.book:Show(1, place, V(size * 0.85 * (1 - jolt), size * 0.85 * (1 + jolt), 0.3))
			end
		else
			state.book:Hide()
		end
		state.shade:Put(
			CFrame.new(ground + V(0, 0.03, 0) - face.LookVector * 1.4),
			V(3.3, 1, 1.5) * (0.3 + 0.7 * fall) * at(t, 0, 0.1) * (1 - shut)
		)
		-- A page goes over everything, from the right to the left.
		local turn = 0
		for _, when in { TURN, AGAIN } do
			if t >= when and t < when + 0.27 then
				turn = (t - when) / 0.27
			end
		end
		if turn > 0 then
			local a = turn * pi
			local c = cos(a)
			-- (the other half of the way it lies on the left: turned round the hinge)
			local own = place
				* CFrame.new(0, 0.1, -1.1 - 0.7 * sin(a))
				* CFrame.Angles(0, if c < 0 then pi else 0, 0)
			state.page:Put(own, V(BIG * math.max(abs(c), 0.03), BIG * (1 + 0.35 * sin(a)), 0.3))
		else
			state.page:Hide()
		end

		-- The frog: out of the fold, a doubt, away with the page; later beside her.
		local f, own, mood = 0, face, 1
		if t >= FROG and t < TURN + 0.12 then
			f = pop(t - FROG, 0.7)
			own = face * CFrame.new(0, 0.75 + 0.7 * hop(at(t, FROG, FROG + 0.3)), 0.5)
			mood = if t < FROG + 0.2
				then 1
				elseif t < FROG + 0.42 then 2
				elseif t > DOUBT - 0.12 and t < DOUBT then 3
				elseif t >= DOUBT then 4
				else 1
			f *= 0.92
		elseif t >= BESIDE and t < SNAP + 0.06 then
			local r = t - BESIDE
			local back = into(at(t, SNAP - 0.14, SNAP + 0.05))
			f = 0.68 * pop(r, 0.8) * (1 - 0.8 * back)
			own = face
				* CFrame.new(
					-2.5 * (1 - back),
					0.03 + 1.1 * hop(at(r, 0, 0.28)) + 1.4 * back,
					0.1 + 1.0 * back
				)
			mood = if r < 0.2 then 1 elseif r < 0.4 then 4 else 2
		end
		if f > 0.03 then
			local puff = if mood == 2 then 0.05 * sin(t * 40) else 0
			state.frog:Show(mood, own, V(f * (1 + puff), f * (1 - puff), 0.3))
		else
			state.frog:Hide()
		end
		-- The mushroom has no idea either.
		local m = if t >= WRONG and t < AGAIN + 0.12 then pop(t - WRONG, 0.9) else 0
		if m > 0.03 then
			local h = abs(sin((t - WRONG) * 9))
			state.shroom:Put(
				face * CFrame.new(0, 2.15 + 0.5 * h, 0.5),
				V(1.45 * m, 1.45 * m * (0.9 + 0.2 * h), 0.3)
			)
		else
			state.shroom:Hide()
		end

		-- She: up out of the page, down on her feet.
		if t >= SHE and t < SHE + 0.36 then
			local r = at(t, SHE, SHE + 0.36)
			local mine = hero:Feet().Rotation:Inverse() * -face.LookVector
			hero.Shift = CFrame.new(mine * 0.6 * (1 - r) + V(0, 0.8 * (1 - r) + 1.9 * hop(r), 0))
		elseif t >= SHE + 0.36 and hero.Shift then
			hero.Shift = nil
		end
		kit:Put(state.spot, CFrame.new(ground + V(0, 1.2, 0) - face.LookVector * 0.6))

		if once("turn", TURN) or once("again", AGAIN) then
			sound("page")
		elseif once("falls", 0.04) then
			sound("fall")
		elseif once("land", LAND) then
			sound("land")
		elseif once("open", OPEN) then
			sound("page")
			state.stars:Burst(12)
		elseif once("frog", FROG) then
			sound("pop")
		elseif once("croak", FROG + 0.2) then
			sound("burp")
		elseif once("doubt", DOUBT) then
			sound("asks")
		elseif once("wrong", WRONG) then
			sound("nope")
		elseif once("she", SHE) then
			hero:Show(1)
			hero:Pose("cheer")
			hero:Face("happy")
			state.stars:Burst(18)
			sound("star")
		elseif once("beside", BESIDE) then
			sound("bounce")
			hero:Pose("stand")
			hero:Face("surprised", 0.7)
		elseif once("snap", SNAP) then
			sound("gulp")
			hero:Face("laugh", 0.6)
		elseif once("shut", SNAP + 0.07) then
			sound("thud")
		elseif once("gone", GONE) then
			sound("whoosh")
		end
	end,
	stop = function(state)
		state.kit.hero.Shift = nil
		state.kit.hero:Face(nil)
		state.kit.hero:Show(1)
	end,
}
