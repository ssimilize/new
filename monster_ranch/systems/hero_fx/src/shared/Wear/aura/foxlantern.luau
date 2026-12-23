--!native
--[[
	Nobody Looked: five fox masks hang in the air around her. Every now and then one turns round, and when it is back it makes
	another face: calm, sly, surprised, cross, laughing. Whoever looks closely finds that it was none of them. Three small
	fires go round her feet. In the air the masks follow her in a row like birds.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Fox = require(Build.Fox)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, cos, pi, abs, floor, clamp = math.sin, math.cos, math.pi, math.abs, math.floor, math.clamp

local ROWS = {
	{ at = V(-2.45, 3.7, 0.5), air = V(-1.9, 0.5, 2.4), size = 1.3, moods = { 1, 4, 3 } },
	{ at = V(2.55, 3.0, 0.4), air = V(1.9, 0.8, 2.2), size = 1.35, moods = { 2, 1, 5 } },
	{ at = V(-3.0, 1.4, -0.3), air = V(-3.0, -0.5, 3.6), size = 1.1, moods = { 5, 3, 2 } },
	{ at = V(3.0, 0.95, -0.4), air = V(3.0, -0.2, 3.4), size = 1.05, moods = { 1, 3, 4 } },
	{ at = V(2.3, 5.45, 0.9), air = V(0.2, -1.2, 4.6), size = 1.0, moods = { 3, 5, 1 } },
}
local TURN = 3.6

return {
	id = "foxlantern",
	slot = "aura",
	name = "Nobody Looked",
	line = "Five fox masks hang around you and change their faces when they turn.",
	set = "foxlantern",
	tier = 3,
	channels = { "main", "second", "accent", "glow", "metal" },
	budget = { particles = 12, parts = 45, lights = 1 },
	start = function(kit)
		local state: any = { ones = {}, fires = {} }
		local rows = {}
		for i = 1, if kit.own then 5 else 3 do
			rows[i] = ROWS[i]
			local faces = {}
			for k, mood in ROWS[i].moods do
				faces[k] = Fox.mask(kit, mood)
			end
			faces[4] = Fox.back(kit)
			state.ones[i] = { flip = Toon.flip(kit, faces) }
			Toon.rest()
		end
		for i = 1, if kit.own then 3 else 2 do
			state.fires[i] = Toon.flip(kit, { Fox.wisp(kit, 1), Fox.wisp(kit, -1) })
		end
		state.pack = Pack.new(kit, rows, "float")
		state.low = kit:Point()
		state.low.Size = V(4, 1, 4)
		state.sparks = kit:Spray(state.low, {
			sprite = "glow",
			rate = 3,
			life = { 1.2, 2 },
			speed = { 0.6, 1.4 },
			size = { { 0, 0 }, { 0.2, 0.16 }, { 0.8, 0.12 }, { 1, 0 } },
			colour = { kit.colours.glow, kit.colours.accent },
			from = "up",
			spread = 20,
			glow = 0.8,
		})
		state.light = kit:Light(state.low, { range = 10, strength = 0, colour = kit.colours.glow })
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t, shown, much = kit.time, pack.shown, pack.much
		local air = pack.air
		for i, one in state.ones do
			local mine = pack.ones[i]
			local size = mine.row.size * shown * (0.6 + 0.4 * much)
			if size < 0.05 then
				one.flip:Hide()
				continue
			end
			-- Most of the time still; then once round, quickly, and a little too far.
			local p = t / TURN + i * 0.37
			local round = floor(p)
			local r = clamp((p % 1 - 0.8) / 0.2, 0, 1)
			local a = Ease.soft(r) * 2 * pi
			local wide = cos(a)
			local face = (round + (if a > pi then 1 else 0)) % 3 + 1
			local wobble = 0.16 * sin(t * 7 + i) * math.exp(-(p % 1) * 9)
			local lean = 0.07 * sin(t * 1.3 + i * 2) + wobble
			if air then
				lean += clamp(mine.fast.X * 0.01, -0.3, 0.3)
			end
			one.flip:Show(
				if wide < 0 then 4 else face,
				Toon.upright(kit, mine.place + V(0, 0.12 * sin(r * pi), 0)) * CFrame.Angles(0, 0, lean),
				V(size * math.max(abs(wide), 0.04), size, 0.4)
			)
		end
		-- The small fires.
		for i, fire in state.fires do
			local a = t * 1.1 + i * 2 * pi / #state.fires
			local far = if air then 1.1 else 1.9
			local place = pack.here
				+ V(cos(a) * far, (if air then -1.6 else 0.35) + 0.2 * sin(t * 2 + i), sin(a) * far)
			if air then
				place -= pack.way * 0.09
			end
			local s = 0.62 * shown * much * (1 + 0.1 * sin(t * 11 + i * 3))
			if s > 0.05 then
				fire:Show(floor(t * 5 + i) % 2 + 1, Toon.upright(kit, place), V(s, s, 0.3))
			else
				fire:Hide()
			end
		end
		state.sparks:Rate(much * shown)
		kit:Put(state.low, CFrame.new(pack.here + V(0, 0.6, 0)))
		state.light.Brightness = 0.6 * much * shown
	end,
}
