--!native
--[[
	Once Upon A Step: a book opens under every foot, and out of the paper stands up a castle, a ship, a dragon that is made of two
	folds and takes it very seriously. Then it shuts. To be continued.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, min, max, clamp, exp = math.sin, math.cos, math.min, math.max, math.clamp, math.exp
local CARD = { line = 0, tones = false }

local PAPER, SHADE = 0xFFF6E2, 0xE4D2AC

local function pages(kit: any, kind: number): any
	return Toon.thing(kit, "book.pages" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local cover = Pals.box(-1.22, -0.84, 1.22, 0.84, 0.1)
		card:Rim(cover, 0.08, k.ink)
		card:Fill(cover, if kind == 1 then k.main else k.accent)
		for side = -1, 1, 2 do
			local x0, x1 = min(side * 0.02, side * 1.1), max(side * 0.02, side * 1.1)
			card:Fill(Pals.box(x0, -0.72, x1, 0.72, 0.06), SHADE)
			card:Fill(Pals.box(x0, -0.66, x1, 0.72, 0.06), PAPER)
			for i = 0, 3 do
				card:Line(
					{ { side * 0.22, -0.16 - i * 0.13 }, { side * (0.9 - 0.2 * (i % 2)), -0.16 - i * 0.13 } },
					0.045,
					0xB9A47C,
					1
				)
			end
		end
		card:Fill({ -0.05, 0.72, 0.05, 0.72, 0.05, -0.7, -0.05, -0.7 }, SHADE)
		return card.shape
	end, CARD)
end

-- What stands up, its foot at 0
local function tale(kit: any, kind: number): any
	return Toon.thing(kit, "book.tale" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local function piece(path: any, colour: number)
			card:Rim(path, 0.13, k.ink)
			card:Rim(path, 0.06, 0xFFFFFF)
			card:Fill(path, colour)
		end
		if kind == 1 then
			-- The castle, with somebody in it.
			for side = -1, 1, 2 do
				piece(
					{ side * 0.46, 0, side * 0.96, 0, side * 0.96, 1.2, side * 0.46, 1.2 },
					mix(k.accent, 0xFFFFFF, 0.55)
				)
				piece({ side * 0.36, 1.2, side * 1.06, 1.2, side * 0.71, 1.86 }, Pals.bright(w, k.main))
			end
			piece({
				-0.52,
				0,
				0.52,
				0,
				0.52,
				1.0,
				0.3,
				1.0,
				0.3,
				1.2,
				0.1,
				1.2,
				0.1,
				1.0,
				-0.1,
				1.0,
				-0.1,
				1.2,
				-0.3,
				1.2,
				-0.3,
				1.0,
				-0.52,
				1.0,
			}, mix(k.accent, 0xFFFFFF, 0.75))
			card:Fill(
				Toon.Brush.smooth(
					{ { -0.22, 0 }, { -0.22, 0.3 }, { 0, 0.46 }, { 0.22, 0.3 }, { 0.22, 0 } },
					true,
					2
				),
				k.ink
			)
			Pals.face(card, w, { y = 0.74, size = 0.5, mood = "smile", ink = k.ink })
		elseif kind == 2 then
			-- The ship, on two waves.
			card:Line({ { 0, 0.4 }, { 0, 1.8 } }, 0.16, k.ink, 1)
			piece(
				Toon.Brush.smooth({ { 0.06, 1.7 }, { 0.92, 1.14 }, { 0.8, 0.8 }, { 0.06, 0.8 } }, true, 2),
				0xFFFFFF
			)
			piece(
				Toon.Brush.smooth({ { -0.06, 1.5 }, { -0.7, 1.06 }, { -0.66, 0.8 }, { -0.06, 0.8 } }, true, 2),
				Pals.bright(w, k.main)
			)
			piece({ 0, 1.78, 0.46, 1.94, 0, 2.06 }, k.glow)
			piece(
				Toon.Brush.smooth({ { -1.0, 0.72 }, { 1.06, 0.72 }, { 0.7, 0.12 }, { -0.7, 0.12 } }, true, 2),
				0xD98A4A
			)
			Pals.face(card, w, { y = 0.5, size = 0.46, mood = "happy", ink = k.ink })
			piece(
				Toon.Brush.smooth({
					{ -1.16, 0 },
					{ -1.0, 0.24 },
					{ -0.7, 0.08 },
					{ -0.36, 0.26 },
					{ 0, 0.08 },
					{ 0.36, 0.26 },
					{ 0.7, 0.08 },
					{ 1.0, 0.24 },
					{ 1.16, 0 },
				}, true, 3),
				0x5CB8F2
			)
		else
			-- The dragon.
			for side = -1, 1, 2 do
				piece({
					side * 0.4,
					0.62,
					side * 1.24,
					1.34,
					side * 1.16,
					0.86,
					side * 1.3,
					0.62,
					side * 0.94,
					0.5,
					side * 0.92,
					0.28,
					side * 0.4,
					0.34,
				}, Pals.bright(w, k.main))
			end
			piece(
				Toon.Brush.smooth({
					{ -0.5, 0 },
					{ -0.56, 0.4 },
					{ -0.36, 0.86 },
					{ 0.36, 0.86 },
					{ 0.56, 0.4 },
					{ 0.5, 0 },
				}, true, 2),
				0x7FD968
			)
			card:Fill(Toon.oval(0, 0.3, 0.3, 0.3), 0xE4F7C8)
			for side = -1, 1, 2 do
				piece({ side * 0.2, 1.56, side * 0.52, 2.0, side * 0.52, 1.4 }, k.glow)
			end
			piece(
				Toon.Brush.smooth({
					{ -0.6, 1.2 },
					{ -0.4, 1.62 },
					{ 0.4, 1.62 },
					{ 0.6, 1.2 },
					{ 0.4, 0.8 },
					{ -0.4, 0.8 },
				}, true, 2),
				0x7FD968
			)
			Pals.face(card, w, { y = 1.28, size = 0.58, mood = "grr", ink = k.ink })
		end
		return card.shape
	end, CARD)
end

return {
	id = "book",
	slot = "steps",
	name = "Once Upon A Step",
	line = "A castle, a ship, a dragon with two folds. To be continued.",
	set = "paperwind",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 24, parts = 28, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		local steps = Steps.new(kit, { most = 7, life = 2.4 })
		state.steps = steps
		state.books = steps:Make(function(i)
			return pages(kit, i % 2 + 1)
		end)
		state.tales = steps:Make(function(i)
			return tale(kit, i % 3 + 1)
		end)
		state.spot = kit:Point()
		state.stars = kit:Spray(state.spot, {
			sprite = "star",
			n = 24,
			life = { 0.5, 0.8 },
			speed = { 4, 8 },
			size = { { 0, 0 }, { 0.25, 0.42 }, { 1, 0 } },
			colour = { kit.colours.glow, 0xFFFFFF },
			from = "up",
			gravity = 8,
			spin = { -120, 120 },
		})
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		if steps.fresh then
			kit:Put(state.spot, CFrame.new(steps.fresh.place + V(0, 0.4, 0)))
			state.stars:Burst(4)
		end
		steps:Each(state.books, function(one, print)
			local a = print.age
			-- It opens from the middle, and at the end it shuts like one.
			local open = Ease.pop(a * 1.3, 0.8) * Ease.soft(clamp(print.left / 0.22, 0, 1))
			one:Put(steps:Flat(print, 0.01), V(max(0.98 * open, 0.01), 0.98 * clamp(open * 5, 0.01, 1), 0.05))
			-- Paper that stands up: too far, back, still.
			local b = a - 0.12
			local up = Ease.pop(b, 1.2) * Ease.soft(clamp((print.left - 0.2) / 0.25, 0, 1))
			state.tales[print.slot]:Put(
				steps:Up(print, 0, 0.02, 0)
					* CFrame.Angles(
						0.5 * exp(-max(b, 0) * 6) * cos(max(b, 0) * 20),
						0,
						0.03 * sin(t * 4 + print.id)
					),
				V(0.9, max(0.9 * up, 0.01), 0.3) * clamp(up * 4, 0.01, 1)
			)
		end)
		steps:Rest(state.tales)
	end,
}
