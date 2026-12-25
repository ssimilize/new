--!native
--[[
	Touching Up: three brushes of nobody come along and paint flowers where she stands. Two of them want the same place, one in coral,
	one in blue; they paint over each other until the third has had enough: a coat of linen over it, and a yellow one. All of them
	are pleased. Then the flowers dry up, and somebody has to do it again.
]]
local Build = script.Parent.Parent.Parent.Build
local Ease = require(Build.Ease)
local Gouache = require(Build.Gouache)
local Pack = require(Build.Pack)
local Toon = require(Build.Toon)

local V = Vector3.new
local sin, exp, min, floor, abs = math.sin, math.exp, math.min, math.floor, math.abs
local at, soft, into, pop, hop = Ease.at, Ease.soft, Ease.into, Ease.pop, Ease.hop

-- Where the flowers stand: right, near, their size.
local BEDS = {
	{ x = -2.6, z = 1.0, size = 0.9 },
	{ x = 2.7, z = 0.8, size = 0.95 },
	{ x = 1.4, z = 2.5, size = 1.0 }, -- the one they argue about
}
-- Who is where and when: brush, bed, from, till, the colour it leaves behind (4 = linen).
local WORK = {
	{ who = 2, bed = 1, from = 0.7, till = 1.5, colour = 2 },
	{ who = 3, bed = 2, from = 1.0, till = 1.9, colour = 3 },
	{ who = 2, bed = 3, from = 2.5, till = 3.1, colour = 2 },
	{ who = 3, bed = 3, from = 3.4, till = 3.9, colour = 3 },
	{ who = 2, bed = 3, from = 4.1, till = 4.5, colour = 2 },
	{ who = 3, bed = 3, from = 4.65, till = 5.0, colour = 3 },
	{ who = 2, bed = 3, from = 5.1, till = 5.4, colour = 2 },
	{ who = 1, bed = 3, from = 5.7, till = 6.3, colour = 4 },
	{ who = 1, bed = 3, from = 6.5, till = 7.2, colour = 1 },
}
local CROSS, PEACE, GLAD, DRY, ROUND = 3.3, 5.6, 7.2, 8.8, 9.6
local HOME = { V(-1.9, 3.0, -0.6), V(-3.0, 2.0, 0), V(3.1, 2.2, -0.2) }

return {
	id = "nearlydone",
	slot = "aura",
	name = "Touching Up",
	line = "Three brushes paint flowers around you. Two of them cannot agree on a color.",
	set = "nearlydone",
	tier = 3,
	channels = { "main", "second", "accent", "metal", "glow", "hair" },
	budget = { particles = 14, parts = 26, lights = 0 },
	start = function(kit)
		local state: any = { busy = 0, brushes = {}, beds = {} }
		local rows = { { at = V(0, 0, 0), run = V(0, 0, 0.6), air = V(0, 0, 3) } }
		local many = if kit.own then 3 else 2
		for i = 1, 3 do
			-- (Others see two of them argue; the third one's work is done by nobody.)
			local who = if kit.own then i else i + 1
			if i <= many then
				state.brushes[who] = Gouache.brush(kit, who)
				rows[i + 1] = {
					at = V(0, 2, 0),
					run = V(({ -1.6, 0.2, 1.8 })[i], 1.4, 2.4 + 0.4 * i),
					air = V(({ -2.0, 0.1, 2.0 })[i], ({ -0.2, -1.4, -0.3 })[i], 3),
					late = 0.05 * i,
				}
				state.brushes[who].row = i + 1
			end
			Toon.rest()
		end
		for i = 1, #BEDS do
			state.beds[i] = Gouache.flower(kit)
		end
		state.pack = Pack.new(kit, rows, "float")
		state.spot = kit:Point()
		state.spot.Size = V(0.5, 0.3, 0.3)
		state.drops, state.did = {}, {}
		for i, colour in { kit.colours.second, kit.colours.accent, kit.colours.main } do
			state.drops[i] = kit:Spray(state.spot, {
				sprite = "drop",
				n = 4,
				life = { 0.4, 0.7 },
				speed = { 2.5, 5 },
				size = { { 0, 0.24 }, { 0.7, 0.2 }, { 1, 0 } },
				colour = colour,
				from = "up",
				spread = 60,
				gravity = 16,
				glow = 0,
			})
		end
		return state
	end,
	step = function(state, dt)
		local kit, pack = state.kit, state.pack
		pack:Step(dt)
		local t = kit.time
		local size0 = pack.shown * (0.5 + 0.5 * pack.much)
		local air = pack.air
		state.busy += ((if air or pack.speed > 4 then 1 else 0) - state.busy) * (1 - exp(-dt * 5))
		local busy = soft(state.busy)
		local out = pack.eye
		local right = V(0, 1, 0):Cross(out)
		local lies = pack.ones[1].place
		local ground = V(lies.X, (pack.floor or pack.here.Y) + 0.03, lies.Z)
		local function spot(p: Vector3): Vector3
			return ground + right * p.X + out * p.Z + V(0, p.Y, 0)
		end
		local r = t % ROUND

		-- ─── The flowers, as far as somebody has painted them ───
		for i, bed in state.beds do
			local row = BEDS[i]
			local colour, since, under = 0, 0, 0
			for _, work in WORK do
				if work.bed == i and r > work.from + 0.2 then
					under = colour
					colour, since = work.colour, r - work.from - 0.2
				end
			end
			local size = 0
			if colour > 0 and not air and pack.floor then
				-- The first coat makes it grow; every other coat only shakes it.
				local grown = if under == 0
					then min(pop(since, 0.7), 1.15)
					else 1 + 0.16 * exp(-since * 7) * sin(since * 34)
				size = row.size * size0 * grown * (1 - into(at(r, DRY + 0.1 * i, ROUND))) * (1 - busy)
			end
			if size > 0.04 then
				bed:Show(
					colour,
					Toon.upright(kit, spot(V(row.x, 0, row.z))) * CFrame.Angles(0, 0, 0.06 * sin(t * 1.8 + i)),
					V(size, size, 0.3)
				)
			else
				bed:Hide()
			end
		end

		-- ─── The brushes ───
		for who, brush in state.brushes do
			local place, tilt, mood, mix =
				HOME[who] + V(0, 0.16 * sin(t * 1.9 + who * 2), 0), 0.25 * sin(t * 1.3 + who), 1, 0
			for n, work in WORK do
				if work.who == who then
					local go = soft(at(r, work.from - 0.32, work.from))
					local back = soft(at(r, work.till, work.till + 0.35))
					if go > 0 and back < 1 then
						local bed = BEDS[work.bed]
						local s = at(r, work.from, work.till)
						-- To and fro over what it paints, the bristles down.
						local dab = V(
							bed.x + 0.42 * sin(s * 6.283 * 2.5),
							0.75 + 0.9 * s + 0.1 * abs(sin(s * 24)),
							bed.z + 0.25
						)
						local much = go * (1 - back)
						if much > mix then
							place = HOME[who]:Lerp(dab, much) + V(0, 0.7 * hop(much) * 0.5, 0)
							tilt = (0.5 * sin(s * 6.283 * 2.5 + 1.2) + (if bed.x > 0 then -0.35 else 0.35))
								* much
							mix = much
						end
						if
							r >= work.from + 0.12
							and r < work.till
							and state.did[n] ~= t // ROUND
							and size0 > 0.4
							and busy < 0.3
						then
							-- (Each stroke by itself: two brushes paint the same flower at once, and one mark for both let it
							-- splash in every picture.)
							state.did[n] = t // ROUND
							kit:Put(state.spot, CFrame.new(spot(V(bed.x, 1.0, bed.z + 0.3))))
							if work.colour < 4 then
								state.drops[work.colour]:Burst(4)
							end
						end
					end
				end
			end
			if who > 1 and r > CROSS and r < PEACE + 0.3 then
				mood = 2
				if mix < 0.2 then
					-- It cannot watch this.
					local bed = BEDS[3]
					local side = if who == 2 then -1.5 else 1.5
					local near = soft(at(r, CROSS, CROSS + 0.4)) * (1 - soft(at(r, PEACE, PEACE + 0.4)))
					place = place:Lerp(V(bed.x + side, 1.5 + 0.18 * abs(sin(t * 9)), bed.z), near)
					tilt = 0.14 * sin(t * 26) - 0.1 * side * near
				end
			elseif r > GLAD and r < DRY then
				mood = 3
				place += V(0, 0.4 * abs(sin((r - GLAD) * 6 + who)), 0)
				tilt = 0.4 * sin((r - GLAD) * 6 + who)
			end
			local size = 0.62 * size0
			if size > 0.04 then
				local own = pack.ones[brush.row].place
				if busy > 0.5 then
					mood, tilt = 3, 0.3 * sin(t * 4 + who * 2) + (if air then 0.5 else 0.25)
				end
				brush:Show(
					mood,
					Toon.upright(kit, spot(place):Lerp(own, busy)) * CFrame.Angles(0, 0, tilt),
					V(size, size, 0.3)
				)
			else
				brush:Hide()
			end
		end
	end,
}
