--!native
--[[
	Gust: the air around her when something on her back opens over the brow of a hill (Feet). Two ribbons that hang from the tips of
	what carries her and draw every bend she flies, a ring where it filled, and at each beat of the wings the air it pushes away. It is
	an effect like all others (hero:Effect) and in her own colours; the trail she wears plays besides.

		local gust = hero:Effect(Gust.of("wings"))       "wings" "cape" "umbrella" "leaf"
		gust.state.Beat = true                           her wings go down now
		gust:Stop()
]]

local Gust = {}

local V = Vector3.new
local clamp = math.clamp

-- Where the ends are, in the space of her chest (right, up, behind); hands = they are in her hands instead.
local ENDS: { [string]: any } = {
	wings = { at = V(4.6, 3.4, 1.9) },
	cape = { hands = true },
	umbrella = { one = "rightwrist", up = 3.5, wide = 1.7 },
	leaf = { one = "both", up = 1.6, wide = 2.3 },
}
local SIDES = { -1, 1 }

local function start(by: string): (any) -> any
	return function(kit: any): any
		local mix = kit.mix
		local colours = kit.colours
		local bright = mix(colours.glow or 0xFFFFFF, 0xFFFFFF, 0.45)
		local state: any = { ends = {}, time = 0, ENDS = ENDS[by] }
		for i in SIDES do
			local part = kit:Point()
			state.ends[i] = part
			kit:Trail(part, {
				width = 0.2,
				life = if kit.own then 0.75 else 0.45,
				colour = 0xFFFFFF,
				tip = bright,
			})
		end
		state.under = kit:Point()
		-- What it takes along: specks that stay behind, thin as long as she is slow.
		state.specks = kit:Spray(state.under, {
			sprite = "glint",
			rate = 14,
			life = { 0.5, 1.1 },
			speed = { 0.5, 2 },
			size = { { 0, 0 }, { 0.2, 0.34 }, { 1, 0 } },
			colour = { bright, colours.accent or bright },
			spread = 180,
			glow = 0.7,
		})
		state.puff = kit:Spray(state.under, {
			sprite = "ring",
			n = 6,
			life = { 0.35, 0.5 },
			speed = { 0, 1 },
			size = { { 0, 0.8 }, { 1, 5.2 } },
			see = { { 0, 0.35 }, { 0.5, 0.7 }, { 1, 1 } },
			colour = 0xFFFFFF,
			glow = 0.4,
		})
		return state
	end
end

local function step(state: any, dt: number)
	local kit, row = state.kit, state.ENDS
	local hero = kit.hero
	state.time += dt
	local chest = hero:At("waist")
	for i, side in SIDES do
		local to
		if row.hands then
			to = hero:At(if side < 0 then "leftwrist" else "rightwrist").Position
		elseif row.one then
			local hand = if row.one == "both"
				then hero:At("leftwrist").Position:Lerp(hero:At("rightwrist").Position, 0.5)
				else hero:At(row.one).Position
			local feet = hero:Feet()
			to = hand + V(0, row.up, 0) + feet.RightVector * (side * row.wide)
		else
			local at = row.at
			to = chest * V(at.X * side, at.Y, at.Z)
		end
		-- Unfolding: they come out of her back.
		local out = clamp(state.time / 0.22, 0, 1)
		out = 1 - (1 - out) ^ 3
		kit:Put(state.ends[i], CFrame.new(chest.Position:Lerp(to, out)))
	end
	kit:Put(state.under, CFrame.new(chest.Position))
	state.specks:Rate(clamp(kit.strength, 0, 1))
	if not state.began then
		state.began = true
		state.puff:Burst(if kit.own then 3 else 1)
	elseif state.Beat then
		state.puff:Burst(1)
	end
	state.Beat = false
end

local pieces: { [string]: any } = {}
function Gust.of(by: string): any
	local piece = pieces[by]
	if not piece then
		piece = {
			slot = "gust",
			budget = { particles = 26, parts = 3, lights = 0 },
			start = start(by),
			step = step,
		}
		pieces[by] = piece
	end
	return piece
end

return Gust
