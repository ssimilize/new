--!native
--[[
	Look This Way: wherever she puts a foot, somebody with a camera has been waiting for it. Hat straight, one eye shut, click;
	and the picture comes out on top. It is always a good one. Only every other one has his flash with him.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Steps = require(Build.Steps)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, abs, clamp = math.sin, math.abs, math.clamp
local CARD = { line = 0, tones = false }
local KINDS = { "frog", "mouse", "duck" }

-- Someone in a trench coat, his feet at the origin, 1.6 high; how 1 waits, 2 presses.
local function snapper(kit: any, kind: string, how: number): any
	return Toon.thing(kit, "press.snapper" .. kind .. how, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local mix = w.Colour.mix
		local coat = 0xE2C08A
		for side = -1, 1, 2 do
			card:Fill(Toon.oval(side * 0.2, 0.08, 0.2, 0.12), k.ink)
		end
		local body =
			Toon.Brush.smooth({ { -0.42, 0.1 }, { 0.42, 0.1 }, { 0.32, 0.8 }, { -0.32, 0.8 } }, true, 3)
		card:Rim(body, 0.08, k.ink)
		card:Fill(body, coat)
		card:Fill({ -0.42, 0.34, 0.42, 0.34, 0.4, 0.46, -0.4, 0.46 }, mix(coat, k.ink, 0.45))
		card:Line({ { 0, 0.32 }, { 0, 0.12 } }, 0.05, mix(coat, k.ink, 0.45), 1)
		Pals.head(
			card,
			w,
			{ kind = kind, y = 1.1, size = 0.46, mood = if how == 1 then "smile" else "happy", ink = k.ink }
		)
		-- The hat, with the card that lets him in everywhere.
		card:Fill(Toon.oval(0, 1.46, 0.6, 0.13), k.ink)
		card:Fill(Toon.oval(0, 1.47, 0.53, 0.08), k.accent)
		local hat = Pals.box(-0.34, 1.46, 0.34, 1.82, 0.12)
		card:Rim(hat, 0.07, k.ink)
		card:Fill(hat, k.accent)
		card:Fill({ -0.34, 1.52, 0.34, 1.52, 0.34, 1.6, -0.34, 1.6 }, k.main)
		card:Rim({ 0.12, 1.54, 0.4, 1.6, 0.34, 1.94, 0.06, 1.88 }, 0.05, k.ink)
		card:Fill({ 0.12, 1.54, 0.4, 1.6, 0.34, 1.94, 0.06, 1.88 }, k.white)
		-- What it is all about.
		local v = if how == 1 then 0.62 else 1.0
		for side = -1, 1, 2 do
			card:Line({ { side * 0.34, 0.6 }, { side * 0.36, v - 0.06 } }, 0.24, k.ink, 1)
			card:Line({ { side * 0.34, 0.6 }, { side * 0.36, v - 0.06 } }, 0.13, coat, 1)
		end
		local camera = Pals.box(-0.4, v - 0.24, 0.4, v + 0.2, 0.09)
		card:Rim(camera, 0.08, k.ink)
		card:Fill(camera, 0x5A5476)
		card:Fill(Pals.box(-0.4, v + 0.04, 0.4, v + 0.2, 0.05), 0xD8DCEC)
		card:Fill(Toon.oval(0, v - 0.03, 0.2, 0.2), k.ink)
		card:Fill(Toon.oval(0, v - 0.03, 0.14, 0.14), if how == 1 then 0x6FB4F0 else 0xFFFFFF)
		card:Fill(Toon.oval(-0.05, v + 0.03, 0.04, 0.04), k.white)
		return card.shape
	end, CARD)
end

local function photo(kit: any): any
	return Toon.thing(kit, "press.photo", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local frame = { -0.36, -0.4, 0.36, -0.4, 0.36, 0.42, -0.36, 0.42 }
		card:Rim(frame, 0.06, k.ink)
		card:Fill(frame, k.white)
		card:Fill({ -0.29, -0.22, 0.29, -0.22, 0.29, 0.35, -0.29, 0.35 }, k.pale)
		card:Fill(Toon.Brush.star(0, 0.07, 0.24, 0.45, 5), k.main)
		Pals.face(card, w, { y = 0.07, size = 0.16, mood = "happy", ink = k.ink })
		return card.shape
	end, CARD)
end

local function flash(kit: any): any
	return Toon.thing(kit, "press.flash", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.Brush.star(0, 0, 1, 0.32, 8), k.glow)
		card:Fill(Toon.Brush.star(0, 0, 0.7, 0.36, 8), 0xFFFFFF)
		return card.shape
	end, CARD)
end

return {
	id = "press",
	slot = "steps",
	name = "Look This Way",
	line = "Somebody with a camera has been waiting for exactly this foot.",
	set = "gemqueen",
	tier = 4,
	channels = { "main", "accent", "glow" },
	budget = { particles = 0, parts = 26, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit }
		state.steps = Steps.new(kit, { most = 6, life = 2.3, few = 4 })
		state.people = state.steps:Make(function(i)
			local kind = KINDS[i % 3 + 1]
			return Toon.flip(kit, { snapper(kit, kind, 1), snapper(kit, kind, 2) })
		end)
		state.photos = state.steps:Make(function()
			return photo(kit)
		end)
		state.flash = flash(kit)
		return state
	end,
	step = function(state, dt)
		local kit, steps = state.kit, state.steps
		steps:Step(dt)
		local t = kit.time
		local lit = false
		steps:Each(state.people, function(one, print)
			local s = print.age - 0.1
			local size = Steps.life(print, 0.1, 0.3) * clamp((s + 0.1) / 0.1, 0.02, 1)
			local click = s > 0.34 and s < 0.7
			local foot = steps:Up(print, print.side * -0.95, 0, 0)
			-- Down on one knee for it, and up again.
			local h = if click then 0.86 else 1 + 0.04 * abs(sin(t * 9 + print.id))
			local lean = 0.12 * print.side * (if s > 0.2 and s < 0.9 then 1 else 0)
			one:Show(if click then 2 else 1, foot * CFrame.Angles(0, 0, lean), V(1.05, 1.05 * h, 0.3) * size)
			if print.id % 2 == 0 and s > 0.36 and s < 0.52 then
				lit = true
				local r = 0.62 * sin((s - 0.36) / 0.16 * 3.14)
				state.flash:Put(foot * CFrame.new(0, 1.0, -0.22) * CFrame.Angles(0, 0, s * 4), V(r, r, 0.2))
			end
			local out = Ease.out(clamp((s - 0.62) / 0.5, 0, 1))
			local card = state.photos[print.slot]
			if out > 0.02 and size > 0.05 then
				card:Put(
					foot
						* CFrame.new(0.3 * sin(t * 2.4 + print.id) * out, 1.4 + 1.1 * out, -0.12)
						* CFrame.Angles(0, 0, 0.24 * sin(t * 3 + print.id)),
					V(1.1, 1.1, 0.3) * (0.4 + 0.6 * out) * clamp(print.left / 0.3, 0.02, 1)
				)
			else
				card:Hide()
			end
		end)
		steps:Rest(state.photos)
		if not lit then
			state.flash:Hide()
		end
	end,
}
