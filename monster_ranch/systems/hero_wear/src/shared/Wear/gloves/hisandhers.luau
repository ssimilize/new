--!native
--[[
	His and Hers: two woollen mittens on one string. His is as large as a pillow and she has it on the left, hers is as small as an egg cosy
	and leaves the right hand free for what it holds. The big one is slow: whatever she does, it arrives a moment later, and nods.
	For whoever beats Bolster and Bolstrid. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Clay = require(Build.Clay)
local Plush = require(Build.Plush)
local Small = require(Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, abs, max, min, sqrt = math.rad, math.sin, math.abs, math.max, math.min, math.sqrt

return {
	id = "hisandhers",
	slot = "gloves",
	name = "His and Hers",
	tier = 3,
	channels = {},
	make = function(w, look)
		local far, mix, Cut, Field = w.far, w.Colour.mix, w.Cut, w.Field
		local wool, pink, cream, string_ = 0x4E86E8, 0xFF7FA8, 0xFFF4DE, 0xF2B84B

		-- ── The big one hangs on a bone below her left wrist: it comes later than the arm ──
		local bone = w.Figure.bind("leftshoulder")
		local wrist = bone * V(0, -0.98, 0)
		local slow = w:Chain({
			name = "big",
			kind = "own",
			above = "leftwrist",
			points = { wrist, bone * V(0, -1.7, 0) },
			from = { 0 },
			move = function(_, s)
				local own, dt = s.own, s.dt
				local x = w.Move.spring(
					own,
					"x",
					math.clamp(s.jolt.X * 0.09 + s.air.X * 0.9 - s.turn * 0.05, -26, 26),
					6,
					0.16,
					dt
				)
				local z =
					w.Move.spring(own, "z", math.clamp(s.jolt.Z * 0.09 + s.air.Z * 0.9, -26, 26), 6, 0.16, dt)
				local y = w.Move.spring(own, "y", math.clamp(s.jolt.Y * -0.0012, -0.06, 0.1), 9, 0.18, dt)
				return CFrame.new(0, y, 0) * CFrame.Angles(rad(z + 1.6 * sin(s.time * 1.4)), 0, rad(-x))
			end,
		})

		-- One mitten: k = its size against her hand, `ribs` = how many ribs go round its cuff.
		local function mitten(k: number, colour: number, other: number, big: boolean)
			local side = if big then -1 else 1 -- (+X of an arm looks away from her on the right, towards her on the left)
			local low = -0.98 -- where the cuff ends and the hand begins
			local h = if big then 1.02 else 0.72
			local rows = {
				{ low - h, 0.02 * k, 0.02 * k, 0.02 * k },
				{ low - h * 0.97, 0.13 * k, 0.17 * k, 0.17 * k },
				{ low - h * 0.84, 0.22 * k, 0.3 * k, 0.3 * k },
				{ low - h * 0.58, 0.27 * k, 0.36 * k, 0.36 * k },
				{ low - h * 0.28, 0.255 * k, 0.33 * k, 0.33 * k },
				{ low - 0.03, 0.2 * k, 0.25 * k, 0.25 * k },
			}
			if far then
				rows = { rows[1], rows[3], rows[4], rows[6] }
			end
			local thick = if big then 0.16 else 0.1
			local thumb = Field.rod(
				{ -0.12 * k * side, low - 0.16 * h, -0.2 * k },
				{ -0.16 * k * side, low - 0.5 * h, -0.37 * k },
				thick * 0.95,
				thick
			)
			local paw = w.Loft.make(rows, {
				sides = if far then 7 else if big then 15 else 12,
				crisp = 70,
				top = false,
				bottom = false,
				colour = colour,
			})
			if not far then
				-- Knitted: rows of drops, and the tip in the other one's colour, so that one sees they belong together.
				Cut.split(paw, function(_, y)
					return low - h * 0.8 - y
				end, other)
				local stitch, row = if big then 0.15 else 0.12, if big then 0.13 else 0.11
				Cut.split(paw, function(x, y, z)
					if y < low - h * 0.8 or y > low - 0.06 then
						return -1
					end
					local r = max(sqrt(x * x + z * z), 0.05)
					local turn = math.atan2(x, z)
					local many = math.floor(2 * math.pi * 0.3 * k / stitch + 0.5)
					local p = (turn / (2 * math.pi) * many) % 1 - 0.5
					local q = ((y - low) / row + abs(p) * 0.9) % 1 - 0.5
					return min(0.017 - abs(q) * row, (0.4 - abs(p)) * stitch) + 0 * r
				end, mix(Plush.tone(colour), colour, 0.35))
				Cut.split(paw, function(x, y, z)
					return 0.024 - abs(thumb(x, y, z) - 0.01)
				end, w.ink)
			end
			local cuff = w.Loft.make({
				{ low - 0.07, 0.2 * k, 0.24 * k, 0.24 * k },
				{ low - 0.06, 0.255 * k, 0.31 * k, 0.31 * k },
				{ low + 0.04, 0.275 * k, 0.33 * k, 0.33 * k },
				{ low + 0.17, 0.27 * k, 0.32 * k, 0.32 * k },
				{ low + 0.23, 0.22 * k, 0.27 * k, 0.27 * k },
				{ low + 0.235, 0.17, 0.19, 0.19 },
			}, {
				sides = if far then 7 else if big then 15 else 12,
				crisp = 60,
				bottom = false,
				top = false,
				colour = cream,
			})
			if not far then
				Cut.split(cuff, function(x, y, z)
					if y > low + 0.2 then
						return -1
					end
					local many = if big then 14 else 11
					local p = (math.atan2(x, z) / (2 * math.pi) * many) % 1 - 0.5
					return 0.12 - abs(p)
				end, Plush.tone(cream))
			end
			local function put(shape: any, name: string, more: any?)
				local own = {
					name = name,
					on = "arm",
					side = side,
					bind = "limb",
					line = 0.036,
					thin = false,
					far = true,
					tones = { tint = Plush.tone },
				} :: any
				if big then
					own.on, own.side = nil, nil
					own.bind, own.home = w.Hair.pin(slow, 1), "waist"
					shape = Small.move(w, shape, bone)
				end
				for key, v in more or {} do
					own[key] = v
				end
				w:Put(shape, own)
			end
			put(paw, "mitten")
			put(cuff, "cuff")
			if not far then
				local a, b =
					V(-0.12 * k * side, low - 0.14 * h, -0.2 * k),
					V(-0.17 * k * side, low - 0.5 * h, -0.39 * k)
				local long = (b - a).Magnitude
				local thumbs = w.Loft.make(
					{
						{ 0, thick * 0.8 },
						{ long * 0.45, thick * 1.04 },
						{ long * 0.85, thick * 0.92 },
						{ long + thick * 0.45, thick * 0.5 },
						{ long + thick * 0.62, 0.01 },
					},
					{
						sides = if big then 10 else 8,
						crisp = 80,
						bottom = false,
						top = false,
						colour = colour,
					}
				)
				Cut.split(thumbs, function(_, y)
					return y - long * 0.88
				end, other)
				put(
					Small.move(w, thumbs, CFrame.lookAt(a, b) * CFrame.Angles(rad(-90), 0, 0)),
					"thumb",
					{ line = 0.03 }
				)
				-- A heart on the back of the hand: a small one on his, a large one on hers.
				local s = if big then 0.16 else 0.13
				local heart = Small.plate(
					w,
					Small.smooth({
						{ 0, 0.5 * s },
						{ 0.45 * s, 0.95 * s },
						{ 1 * s, 0.6 * s },
						{ 0.75 * s, -0.2 * s },
						{ 0, -1 * s, true },
						{ -0.75 * s, -0.2 * s },
						{ -1 * s, 0.6 * s },
						{ -0.45 * s, 0.95 * s },
					}, 1),
					{ thick = 0.07, rings = 2, middle = { 0, 0.1 * s }, colour = other }
				)
				put(
					Small.move(
						w,
						heart,
						CFrame.new(0.268 * k * side, low - h * 0.46, 0)
							* CFrame.Angles(0, rad(-90 * side), 0)
							* CFrame.Angles(0, 0, rad(-8))
					),
					"heart",
					{ line = 0.024 }
				)
			end
		end
		mitten(1.72, wool, pink, true)
		mitten(1.0, pink, wool, false)

		-- ── The string: from the cuff up into each sleeve ──
		if not far then
			local path = {}
			for i = 0, 5 do
				local t = i / 5
				path[i + 1] = V(0.25 - 0.02 * t, -0.8 + 0.42 * t, 0.05 + 0.03 * sin(t * 9))
			end
			w:Put(Clay.roll(w, path, 0.03, { colour = string_, sides = 4, uneven = 0 }), {
				name = "string",
				on = "arm",
				bind = "limb",
				line = 0.022,
			})
		end

		w:Cover(
			Field.pair(
				Field.put(
					Field.column({ { -1.8, 0.34, 0.4, 0.4 }, { -0.9, 0.24, 0.27, 0.27 } }, 0.02),
					w.Figure.bind("rightshoulder")
				)
			)
		)
		look.body = look.body or {}
		look.body.gloves = true
	end,
}
