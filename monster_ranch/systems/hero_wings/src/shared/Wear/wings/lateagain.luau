--!native
--[[
	Late Again: a cape of jelly in five lobes, poured in three layers, raspberry, orange and lemon, with a line of cream
	between them and fruit in it: slices of lemon, a cherry, bubbles; a fringe of small arms
	along its hem. She stands already; it is still arriving. In the air it blows up into a second bell on her back, and it beats as a
	jellyfish swims: shut with a snap, open slowly. (It was mint like her hood: from behind she was one column, and nobody saw a cape.)
	Page: design/hero/lands/jelly.md.
]]
local HeroWear = game:GetService("ReplicatedStorage").Systems.HeroWear
local Jelly = require(HeroWear.Build.Jelly)

local V = Vector3.new
local rad, sin, cos, min, max, clamp = math.rad, math.sin, math.cos, math.min, math.max, math.clamp

local FROM, TO, LOBES = 114, 246, 5
local WIDE = (TO - FROM) / LOBES
local TOP, FOLD = 2.96, 2.02 -- where it hangs, and where every lobe bends once more
local ROUND = 1.62 -- so much farther around her its lobes stand in the air

-- One stroke: shut in the first quarter, open again in the rest.
local function stroke(phase: number): number
	local t = phase % 1
	return if t < 0.26 then sin(t / 0.26 * math.pi / 2) else 0.5 + 0.5 * cos((t - 0.26) / 0.74 * math.pi)
end

return {
	id = "lateagain",
	slot = "wings",
	name = "Late Again",
	set = "wobble",
	tier = 4,
	channels = { "main", "accent", "glow" },
	make = function(w)
		local c, mix, Move = w.colours, w.Colour.mix, w.Move
		local far = w.far
		local cape = Jelly.bell(w, {
			rows = {
				{ TOP, 0.4, 0.3, 0.45, 0.03 },
				{ 2.8, 0.7, 0.4, 0.7, 0.03 },
				{ 2.3, 0.95, 0.5, 0.92, 0.05 },
				{ 1.7, 1.08, 0.6, 1.06, 0.06 },
				{ 1.12, 1.12, 0.7, 1.16, 0.06 },
			},
			from = FROM,
			to = TO,
			flutes = { many = 360 / WIDE, deep = 0.13, from = 0.12, turn = FROM },
			-- Every lobe is round below, the middle ones are longer.
			lift = function(degrees: number): number
				local lobe = ((degrees - FROM) / WIDE) % 1
				local side = math.abs(degrees - 180) / (TO - 180)
				return 0.2 - 0.26 * math.sqrt(max(0, sin(lobe * math.pi))) + 0.2 * side * side
			end,
		})

		-- ── Its bones: every lobe two, all of them on one that lies between her shoulders ──
		local points, from, outs = { V(0, TOP, 0.4) }, { 0 }, {}
		for i = 1, LOBES do
			local degrees = FROM + (i - 0.5) * WIDE
			outs[i] = V(sin(rad(degrees)), 0, -cos(rad(degrees)))
			table.insert(points, cape:At(degrees, 0.1))
			table.insert(from, 1)
			table.insert(points, cape:At(degrees, (TOP - FOLD) / (TOP - 1.12)))
			table.insert(from, #points - 1)
		end
		table.insert(points, points[#points] + V(0, -0.5, 0))
		local function move(b: number, s: any): CFrame
			local own, dt = s.own, s.dt
			if b == 1 then
				return CFrame.identity
			end
			local i, low = b // 2, b % 2 == 1
			local out = outs[i]
			local axis = V(0, -1, 0):Cross(out).Unit -- turning round it swings the lobe outwards
			local flat, t = s.flat, s.time
			local dive = clamp((s.sweep - 26) / 16, 0, 1) * flat
			local air, jolt = s.air, s.jolt
			-- Every lobe a little after its neighbour nearer to the middle.
			local late = math.abs(i - 3) * 0.05 + (if low then 0.13 else 0)
			local goal
			-- What the wind, a stop and a turn do to it.
			local blown = clamp(air:Dot(out) * 1.5 + math.max(air.Y, 0) * 1.7 + jolt:Dot(out) * 0.12, -10, 74)
			local around = clamp(-s.turn * 0.09, -20, 20) * (if low then 1.2 else 0.8)
			local breath = 2.2 * sin(t * 1.7 - i * 0.7 - (if low then 1.1 else 0))
			if low then
				goal = blown * 0.35 + breath + 14 * s.lift
			else
				goal = blown * 0.8 + breath * 0.7 + 5 + 22 * s.lift
			end
			if flat > 0 then
				local beat = stroke(s.phase / (2 * math.pi) - late) * clamp(s.beat / 24, 0.25, 1) * (1 - dive)
				local open = if low then 20 - 40 * beat - 6 * dive else 29 - 16 * beat - 10 * dive
				-- (Open wide it showed only its hem to whoever flies behind her, a wire across her hips: what one must see is its wall.)
				goal += (open - goal) * flat
			end
			local angle = Move.spring(own, "open" .. b, goal, if low then 7.5 else 10, 0.17 + 0.2 * flat, dt)
			local twist = Move.spring(own, "twist" .. b, around * (1 - flat), 6.5, 0.14, dt)
			local swing = CFrame.fromAxisAngle(axis, rad(angle)) * CFrame.Angles(0, rad(twist), 0)
			if low then
				return swing
			end
			local on = Move.spring(own, "round", flat * (1 - 0.5 * dive), 6, 0.6, if i == 1 then dt else 0)
			local yaw = CFrame.Angles(0, rad((FROM + (i - 0.5) * WIDE - 180) * (1 - ROUND) * on), 0)
			local arm = points[b] - points[1]
			return CFrame.new(yaw * arm - arm) * yaw * swing
		end
		local chain = w:Chain({
			name = "bell",
			kind = "own",
			above = "waist",
			points = points,
			from = from,
			move = move,
		})
		local bones = chain.bones
		local function bind(x: number, y: number, z: number, out: { number }): number
			local degrees = math.deg(math.atan2(x, -(z - 0.05))) % 360
			local at = clamp((degrees - FROM) / WIDE + 0.5, 1, LOBES)
			local i = min(math.floor(at), LOBES - 1)
			local t = clamp((at - i - 0.5) * 1.6 + 0.5, 0, 1) -- the seam gives, a lobe stays whole
			local hold = clamp((y - 2.78) / 0.16, 0, 1)
			local low = clamp((FOLD + 0.28 - y) / 0.56, 0, 1)
			low = low * low * (3 - 2 * low)
			if far then
				out[1], out[2], out[3], out[4] = bones[1], hold, bones[i * 2], (1 - hold) * (1 - t)
				out[5], out[6] = bones[i * 2 + 2], (1 - hold) * t
				return 3
			end
			if hold > 0 then
				out[1], out[2], out[3], out[4] = bones[1], hold, bones[i * 2], (1 - hold) * (1 - t)
				out[5], out[6] = bones[i * 2 + 2], (1 - hold) * t
				return 3
			end
			out[1], out[2], out[3], out[4] =
				bones[i * 2], (1 - low) * (1 - t), bones[i * 2 + 1], low * (1 - t)
			out[5], out[6], out[7], out[8] = bones[i * 2 + 2], (1 - low) * t, bones[i * 2 + 3], low * t
			return 4
		end

		-- ── The jelly ──
		local own: any = { name = "cape", bind = bind, far = true }
		local clear = c.main
		local rim = mix(c.main, 0xFFFFFF, 0.62)
		-- (All of raspberry it was gone before a raspberry dress: now it is a dessert in three layers, with cream between them.)
		local orange = mix(c.main, c.accent, 0.62)
		cape:Shell(own, {
			colour = clear,
			rows = 9,
			each = 6,
			layers = {
				{ 0.36, clear },
				{ 0.68, orange, mix(orange, c.main, 0.45) },
				{ 1.1, c.accent, orange },
			},
		})
		own.name = "cream"
		for _, t in { 1 / 3, 2 / 3 } do
			cape:Lip(own, {
				path = { { FROM, t }, { TO, t } },
				colour = clear,
				tone = mix(c.accent, 0xFFFFFF, 0.82),
				r = 0.034,
				step = 0.16,
				sides = 4,
			})
		end
		own.name = "hem"
		cape:Lip(own, { colour = clear, tone = rim, r = 0.05, each = 6, sides = 4 })
		own.name = "collar"
		cape:Lip(own, {
			path = { { FROM, 1 }, { FROM, 0 }, { TO, 0 }, { TO, 1 } },
			colour = clear,
			tone = rim,
			r = 0.045,
			step = 0.2,
			sides = 4,
		})
		if far then
			return
		end
		-- One wet light on each lobe. (Threads of light ran down here once; from behind they were scratches.)
		local lights = {}
		for i = 1, LOBES do
			table.insert(lights, { FROM + (i - 0.5) * WIDE + 9, 0.16, 0.36, 0.03, 2 })
		end
		own.name = "light"
		cape:Light(own, lights)
		own.name = "bubble"
		local list = {}
		for i, b in
			{
				{ 126, 0.55, 0.05 },
				{ 151, 0.72, 0.06 },
				{ 171, 0.5, 0.045 },
				{ 200, 0.66, 0.055 },
				{ 233, 0.48, 0.05 },
				{ 126, 0.36, 0.035 },
				{ 154, 0.4, 0.04 },
				{ 206, 0.38, 0.035 },
				{ 233, 0.3, 0.03 },
			}
		do
			local p = cape:At(b[1], b[2], -0.09)
			list[i] = { p.X, p.Y, p.Z, b[3] }
		end
		Jelly.bubbles(w, own, list)
		-- What was poured in with it: a slice in three lobes, a cherry in the two between them.
		local function caught(name: string, shape: any, base: any, degrees: number, t: number, turn: number)
			local p, out = cape:At(degrees, t, -0.1), V(sin(rad(degrees)), 0, -cos(rad(degrees)))
			w:Put(shape, {
				name = name,
				on = "waist",
				at = w.Figure.bind("waist"):Inverse()
					* CFrame.lookAt(p, p + out)
					* CFrame.Angles(0, 0, rad(turn)),
				bind = bind,
				base = base,
				finish = "satin",
				tones = false,
				line = 0.024,
				far = false,
			})
		end
		for _, one in { { 1, 0.66, 0.2, 20 }, { 3, 0.5, 0.24, 75 }, { 5, 0.7, 0.19, 140 } } do
			local slice, base = Jelly.slice(w, one[3], { thick = 0.07 })
			caught("slice", slice, base, FROM + (one[1] - 0.5) * WIDE, one[2], one[4])
		end
		-- (A pair on its stalks, round by a shade and a light: one alone was a red spot.)
		for _, one in { { 2, 0.6, -8 }, { 4, 0.58, 10 } } do
			for side = -1, 1, 2 do
				local cherry = w.Loft.make({
					{ -0.12, 0.02 },
					{ -0.085, 0.09 },
					{ 0, 0.125 },
					{ 0.08, 0.1 },
					{ 0.1, 0.03 },
				}, { sides = 10, crisp = 180, colour = 0xE8163C })
				w.Cut.split(cherry, function(x, y)
					return x * 0.6 - y - 0.035
				end, 0xA80E3A)
				w.Cut.split(cherry, function(x, y, z)
					return math.min(0.034 - math.sqrt((x + 0.045) ^ 2 + (y - 0.04) ^ 2), -z)
				end, 0xFFFFFF)
				cherry:Move(CFrame.new(side * 0.115, side * 0.03, 0))
				local degrees = FROM + (one[1] - 0.5) * WIDE
				caught("cherry", cherry, nil, degrees, one[2], one[3])
				local stalk = {}
				for k = 0, 4 do
					local t = k / 4
					stalk[k + 1] =
						V(side * 0.115 * (1 - t ^ 1.6), side * 0.03 + 0.09 + (0.3 - side * 0.03) * t, 0)
				end
				caught("stalk", Jelly.bead(w, stalk, false, 0.02, 4, 0x3E7A3A), nil, degrees, one[2], one[3])
			end
		end
		-- The fringe: each arm with a bead at its end.
		for i = 1, LOBES do
			for k = -1, 1, 2 do
				local degrees = FROM + (i - 0.5 + k * 0.2) * WIDE
				local top = cape:At(degrees, 1)
				local out = outs[i]
				local long = 0.3 + 0.07 * sin(i * 2.3 + k)
				local arm = w.Loft.make({
					{ -long - 0.055, 0.012 },
					{ -long - 0.03, 0.05 },
					{ -long + 0.02, 0.055 },
					{ -long + 0.07, 0.024 },
					{ 0.02, 0.03 },
				}, {
					sides = 4,
					crisp = 180,
					colour = function(r: number): number
						return if r <= 3 then mix(c.glow, 0xFFFFFF, 0.3) else rim
					end,
				})
				w:Put(arm, {
					name = "fringe",
					on = "waist",
					at = w.Figure.bind("waist"):Inverse() * CFrame.new(top + out * 0.01),
					bind = bind,
					finish = "satin",
					tones = false,
					line = 0.022,
					thin = false,
					far = true,
				})
			end
		end
	end,
}
