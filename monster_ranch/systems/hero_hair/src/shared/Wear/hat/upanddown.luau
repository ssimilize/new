--!native
--[[
	Up and Down: a painter's roll of linen tied over her head from ear to ear, and in its pockets nine brushes, up the stairs and down the
	stairs, each dipped into another paint. Now and then something runs along them, hop by hop, up on one side and down on the other.
	For whoever beats Bristle, who does the same with his spines. Page: design/hero/champions.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Paint = require(Systems.HeroWear.Build.Paint)
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Painted = require(Build.Painted)
local Press = require(Build.Press)
local Small = require(Build.Small)
local V = Vector3.new
local rad, sin, cos, abs, max, min, sqrt =
	math.rad, math.sin, math.cos, math.abs, math.max, math.min, math.sqrt

local MANY, STEP = 9, 15.5 -- so many brushes, so many degrees from one to the next
local MIDDLE, OUT = V(0, 0.12, 0.12), 1.2 -- the roll lies on a circle around this place
-- From her right ear to her left one.
local COLOURS = { 0xFF4F5E, 0xFF8A3C, 0xFFC93C, 0x8ED94A, 0x2FC49A, 0x38B6F2, 0x4A6BF0, 0x9A5BE6, 0xF067B8 }
local JOY = { star = 1.5, gift = 1.5, cheer = 2.4, love = 1.5, laugh = 1.5 }

local function angle(i: number): number
	return rad((5 - i) * STEP)
end
local function long(i: number): number
	return 0.62 + 0.2 * (4 - abs(i - 5))
end
local function way(i: number): Vector3
	return V(sin(angle(i)), cos(angle(i)), 0)
end

local function hop(i: number): (any, any) -> CFrame
	return function(s, own)
		local joy = JOY[s.event]
		local t = if joy and s.since < joy then s.since else s.time % 6.7 - 4
		-- There and back again: up the stairs, down the stairs.
		local up = 0
		for _, begin in { i * 0.1, 1.12 + (MANY - i) * 0.1 } do
			local k = (t - begin) / 0.26
			if k > 0 and k < 1 then
				up = max(up, sin(k * math.pi))
			end
		end
		local lag = Act.spring(
			own,
			"lag",
			math.clamp(s.jolt.X * 0.05 - s.turn * 0.04, -11, 11),
			9 + abs(i - 5) * 0.7,
			0.16,
			s.dt
		)
		local nod = Act.spring(
			own,
			"nod",
			math.clamp(s.air.Z * 0.9 + s.jolt.Z * 0.05, -10, 26),
			9 + abs(i - 5) * 0.7,
			0.16,
			s.dt
		)
		local fast = math.clamp((s.speed - 12) / 22, 0, 1)
		return CFrame.new(way(i) * (0.2 * up))
			* CFrame.Angles(rad(nod + fast * 3 * sin(s.time * 16 + i)), 0, rad(lag))
	end
end

return {
	id = "upanddown",
	slot = "hat",
	name = "Up and Down",
	tier = 3,
	channels = {},
	make = function(w)
		Painted(w)
		local far, mix, Cut = w.far, w.Colour.mix, w.Cut
		local linen, thread, wood, tin, shade = 0xF3E3C3, 0xC49A62, 0xD9934A, 0xC9D2E6, 0x8793B4
		local list: { any } = { { "hat", MIDDLE, Act.loose({ much = 0.5 }) } }
		for i = 1, MANY do
			list[i + 1] = { "brush" .. i, MIDDLE + way(i) * (OUT + 0.02), hop(i), "hat" }
		end
		local act = Act.new(w, list)
		Press(w, function(a, b, z)
			-- Only a strip over her head: what stands up before and behind it stays as it is.
			local p = V(a, b, z) - MIDDLE
			local r = sqrt(p.X * p.X + p.Y * p.Y)
			if abs(p.Z) > 0.3 or p.Y < 0.25 then
				return -1
			end
			return min(r - (OUT - 0.03), 1.6 * (0.3 - abs(p.Z)) + 0.05)
		end, true)
		local function put(shape: any, name: string, bind: any, more: any?)
			local own = Small.at(w, V(0, 0, 0))
			own.name, own.bind, own.far, own.thin, own.line, own.finish =
				name, bind, true, false, 0.032, "matt"
			own.tones = { tint = Paint.tone }
			for key, v in more or {} do
				own[key] = v
			end
			w:Put(shape, own)
		end

		-- ── The roll: folded linen, stitched into pockets ──
		local roll = w.Shape.new()
		local owner = roll:Part("rod")
		local steps, around = if far then 8 else 26, if far then 4 else 8
		local before: { number }? = nil
		for k = 0, steps do
			local a = rad(86 - 172 * k / steps)
			local out = V(sin(a), cos(a), 0)
			-- It ends in a point on each side, where the strings begin.
			local much = min(1, 0.35 + 5 * (1 - abs(2 * k / steps - 1)))
			local ring = {}
			for j = 1, around do
				local b = 2 * math.pi * (j - 0.5) / around
				local p = MIDDLE + out * (OUT + 0.085 * much * cos(b)) + V(0, 0, 0.25 * much * sin(b))
				ring[j] = roll:Vertex(p.X, p.Y, p.Z)
			end
			if before then
				for j = 1, around do
					local n = j % around + 1
					roll:Quad(before[j], ring[j], ring[n], before[n], linen, -1, owner)
				end
			end
			before = ring
		end
		roll:Touch()
		roll = roll:Outward() or roll
		if not far then
			Cut.split(roll, function(x, y, z)
				local a = math.deg(math.atan2(x - MIDDLE.X, y - MIDDLE.Y))
				if abs(a) > 78 then
					return -1
				end
				local k = (a / STEP) % 1 - 0.5
				-- Between two pockets a seam, and one along each edge.
				local seam = 0.013 - abs(k) * rad(STEP) * OUT
				local edge = 0.012 - abs(abs(z - MIDDLE.Z) - 0.2)
				return max(seam, min(edge, 0.03 - abs(((a * 0.09) % 1) - 0.5) * 0.09))
			end, thread)
		end
		put(roll, "roll", act.hat)

		-- ── The brushes ──
		for i = 1, MANY do
			local l, colour = long(i), COLOURS[i]
			local a = l * 0.42
			-- (From afar no tin: a stick and what it was dipped in.)
			local one = w.Loft.make(
				if far
					then {
						{ 0, 0.07 },
						{ a, 0.07 },
						{ a + 0.16 + (l - a) * 0.42, 0.18, 0.13 },
						{ l + 0.2, 0.012, 0.012 },
					}
					else {
						{ -0.1, 0.055 },
						{ a * 0.55, 0.075 },
						{ a, 0.06 },
						{ a + 0.01, 0.1, 0.085 },
						{ a + 0.15, 0.115, 0.09 },
						{ a + 0.16, 0.12, 0.085 },
						{ a + 0.16 + (l - a) * 0.42, 0.17, 0.12 },
						{ l + 0.08, 0.1, 0.075 },
						{ l + 0.2, 0.012, 0.012 },
					},
				{
					sides = if far then 4 else 8,
					crisp = 50,
					bottom = false,
					colour = function(row)
						return if row <= (if far then 1 else 2)
							then wood
							elseif row <= 5 and not far then tin
							else thread
					end,
				}
			)
			-- Dipped, and it has begun to run.
			local dip = a + 0.16 + (l - a) * 0.2
			Cut.split(one, function(x, y, z)
				return y - dip - (if far then 0 else 0.05 * sin(math.atan2(x, z) * 3 + i * 1.7))
			end, colour)
			if not far then
				Cut.split(one, function(_, y)
					return if y > a and y < a + 0.17 then 0.012 - abs(y - a - 0.085) else -1
				end, shade)
				-- Wet: one hard light on it.
				Cut.split(one, function(x, y, z)
					return if y < dip
						then -1
						else 0.03 - sqrt((x - 0.045) ^ 2 + ((y - dip - 0.17 - 0.1 * (l - a)) / 3) ^ 2) - (if z
								> 0.02
							then 0
							elseif z < -0.02 then 0
							else 1)
				end, mix(colour, 0xFFFFFF, 0.75))
			end
			local out = way(i)
			put(
				Small.move(w, one, CFrame.new(MIDDLE + out * (OUT + 0.06)) * CFrame.Angles(0, 0, -angle(i))),
				"brush",
				act["brush" .. i]
			)
		end
	end,
}
