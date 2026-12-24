--!native
--[[
	Made-Up Constellations: she joins the stars as she likes. That one is the Teapot. That one is the Left Sock, no, the Whale.
	That one is the Cat Who Would Not Move, and it is moving.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Pals = require(Build.Pals)
local Toon = require(Build.Toon)
local Wake = require(Build.Wake)

local V = Vector3.new
local sin, max = math.sin, math.max
local CARD = { line = 0, tones = false }

local PICTURES = {
	-- The teapot: a way round, and which of its stars are large.
	{
		points = {
			{ -0.62, 0.3 },
			{ 0.42, 0.34 },
			{ 0.62, -0.1 },
			{ 0.4, -0.66 },
			{ -0.5, -0.66 },
			{ -0.72, -0.14 },
			{ -0.62, 0.3 },
		},
		more = {
			{ { -0.66, -0.34 }, { -1.06, 0.1 }, { -1.2, 0.34 } },
			{ { 0.54, 0.2 }, { 1.06, 0.16 }, { 0.96, -0.4 }, { 0.5, -0.42 } },
			{ { -0.3, 0.32 }, { -0.1, 0.72 }, { 0.16, 0.33 } },
		},
		face = { -0.06, -0.12 },
	},
	-- The whale.
	{
		points = {
			{ -1.0, -0.1 },
			{ -0.78, 0.42 },
			{ -0.1, 0.52 },
			{ 0.62, 0.1 },
			{ 0.98, 0.2 },
			{ 1.2, 0.7 },
			{ 1.36, 0.14 },
			{ 1.0, -0.16 },
			{ 0.5, -0.56 },
			{ -0.6, -0.56 },
			{ -1.0, -0.1 },
		},
		more = { { { -0.5, 0.48 }, { -0.62, 0.94 } }, { { -0.5, 0.48 }, { -0.3, 0.96 } } },
		face = { -0.52, 0.06 },
	},
	-- The cat.
	{
		points = {
			{ -0.66, 0.96 },
			{ -0.4, 0.6 },
			{ 0.12, 0.6 },
			{ 0.38, 0.96 },
			{ 0.42, 0.22 },
			{ 0.16, -0.06 },
			{ 0.52, -0.84 },
			{ -0.62, -0.84 },
			{ -0.42, -0.04 },
			{ -0.7, 0.24 },
			{ -0.66, 0.96 },
		},
		more = { { { 0.5, -0.8 }, { 1.02, -0.66 }, { 0.92, -0.1 }, { 1.16, 0.14 } } },
		face = { -0.14, 0.3 },
	},
}

local function sign(kit: any, kind: number): any
	return Toon.thing(kit, "stars.sign" .. kind, function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		local row = PICTURES[kind]
		local colour = ({ k.glow, 0x9BE4FF, 0xFFB8E0 })[kind]
		-- A bit of night inside, so that it can be seen by day as well.
		local flat = {}
		for i = 1, #row.points - 1 do
			table.insert(flat, row.points[i][1])
			table.insert(flat, row.points[i][2])
		end
		local lines = { row.points }
		for _, more in row.more do
			table.insert(lines, more)
		end
		for _, line in lines do
			card:Line(line, 0.2, 0x2B2560, 1)
		end
		card:Fill(flat, 0x3D3585)
		for _, line in lines do
			card:Line(line, 0.07, colour, 1)
		end
		for _, line in lines do
			for i, p in line do
				local r = if i % 2 == 0 then 0.09 else 0.17
				card:Fill(Toon.Brush.star(p[1], p[2], r + 0.08, 0.45, 5), 0x2B2560)
				card:Fill(Toon.Brush.star(p[1], p[2], r, 0.45, 5), 0xFFFFFF)
			end
		end
		Pals.face(card, w, {
			x = row.face[1],
			y = row.face[2],
			size = 0.5,
			mood = ({ "smile", "happy", "sleep" })[kind],
			ink = colour,
			cheek = false,
		})
		return card.shape
	end, CARD)
end

local function dash(kit: any): any
	return Toon.thing(kit, "stars.dash", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		for i = 0, 1 do
			local v = -0.25 - i * 0.5
			card:Fill(Pals.box(-0.5, v - 0.17, 0.5, v + 0.17, 0.12), 0x2B2560)
			card:Fill(Pals.box(-0.26, v - 0.12, 0.26, v + 0.12, 0.1), k.glow)
		end
		return card.shape
	end, CARD)
end

local function star(kit: any): any
	return Toon.thing(kit, "stars.star", function(w, c)
		local card, k = Toon.card(w), Pals.colours(w, c)
		card:Fill(Toon.Brush.star(0, 0, 1.2, 0.5, 5), 0x2B2560)
		card:Fill(Toon.Brush.star(0, 0, 0.94, 0.5, 5), k.glow)
		card:Fill(Toon.Brush.star(0, 0, 0.5, 0.5, 5), 0xFFFFFF)
		return card.shape
	end, CARD)
end

return {
	id = "stars",
	slot = "trail",
	name = "Made-Up Constellations",
	line = "The Teapot, the Whale, and the Cat Who Would Not Move.",
	set = "moonwitch",
	tier = 5,
	channels = { "glow" },
	budget = { particles = 24, parts = 28, lights = 0 },
	start = function(kit)
		local state: any = { kit = kit, dashes = {}, stars = {}, signs = {} }
		state.wake = Wake.new(kit, { every = 2.5, long = if kit.own then 20 else 15, flow = 7, from = 2 })
		for i = 1, 13 do
			state.dashes[i] = dash(kit)
		end
		for i = 1, 6 do
			state.stars[i] = star(kit)
		end
		Toon.rest()
		for i = 1, 6 do
			state.signs[i] = sign(kit, (i - 1) % 3 + 1)
			if i % 2 == 0 then
				Toon.rest()
			end
		end
		state.spot = kit:Point()
		state.dust = kit:Spray(state.spot, {
			sprite = "spark",
			n = 24,
			rate = 16,
			life = { 0.7, 1.3 },
			speed = { 1, 4 },
			size = { { 0, 0 }, { 0.3, 0.42 }, { 1, 0 } },
			colour = { 0xFFFFFF, kit.colours.glow, 0x9BE4FF },
			from = "ball",
		})
		return state
	end,
	step = function(state, dt)
		local kit, wake = state.kit, state.wake
		wake:Step(dt)
		local t, scale = kit.time, wake.scale
		wake:Band(state.dashes, { wide = 0.2 })
		local signs, small, count = {}, {}, 0
		for _, mark in wake.marks do
			if mark.s < wake.long and wake.shown > 0 then
				local share = Ease.pop(mark.age / 0.5, 1)
					* (1 - Ease.into(Ease.at(mark.s, wake.long * 0.75, wake.long)))
					* wake.shown
				local size = max(share, 0.01) * scale
				if mark.id % 2 == 0 then
					local index = mark.id // 2 % #state.signs + 1
					if not signs[index] and count < 5 then
						signs[index] = true
						count += 1
						local own = Toon.upright(
							kit,
							mark.place + V(0, 0.16 * sin(t * 2 + mark.id) * scale, 0)
						) * CFrame.new(
							0,
							0,
							-0.16 - (if wake.near > 0.5 then 0.04 * mark.s else 0.03 * (count % 2))
						)
						state.signs[index]:Put(
							own * CFrame.Angles(0, 0, 0.12 * sin(t * 1.7 + mark.id * 2)),
							V(1.45, 1.45, 0.3) * size * (if wake.near > 0.5 then 0.9 else 1)
						)
					end
				else
					local index = mark.id // 2 % #state.stars + 1
					if not small[index] then
						small[index] = true
						state.stars[index]:Put(
							Toon.upright(kit, mark.place)
								* CFrame.new(0, 0, -0.1)
								* CFrame.Angles(0, 0, 0.4 * sin(t * 2 + mark.id)),
							V(0.46, 0.46, 0.3) * size * (1 + 0.12 * sin(t * 5 + mark.id))
						)
					end
				end
			end
		end
		for i, one in state.signs do
			if not signs[i] then
				one:Hide()
			end
		end
		for i, one in state.stars do
			if not small[i] then
				one:Hide()
			end
		end
		kit:Put(state.spot, wake:At(wake.long * 0.4))
		state.dust:Rate(if wake.shown > 0 then 1 else 0)
	end,
}
