--!native
--[[
	Cut Scenes: a skirt of everything that was cut out of the film: fourteen strips, on each the cat runs. They swing as pictures do,
	twelve times a second. Under them long striped trousers; at the belt the reel they all came from. Page: design/hero/lands/film.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Film = require(Build.Film)
local Skirt = require(Build.Skirt)
local Tights = require(Build.Tights)
local Slab = require(game:GetService("ReplicatedStorage").Systems.HeroHair.Build.Small)
local V = Vector3.new
local rad, sin, cos, atan2, abs, max, sqrt, clamp, floor =
	math.rad, math.sin, math.cos, math.atan2, math.abs, math.max, math.sqrt, math.clamp, math.floor

local MANY, WIDE = 14, 0.315
local LOW = { 1.12, 0.94, 1.2, 0.86, 1.06, 0.96, 1.16, 0.84, 1.02, 0.9, 1.14, 0.98, 0.88, 1.04 } -- where each ends
-- How far from the middle they hang: height, to her sides, ahead, behind.
local HANG = {
	{ 2.05, 0.5, 0.44, 0.45 },
	{ 1.84, 0.565, 0.54, 0.55 },
	{ 1.5, 0.625, 0.62, 0.655 },
	{ 1.18, 0.65, 0.66, 0.71 },
	{ 0.8, 0.69, 0.71, 0.77 },
}
local function at(degrees: number, y: number, more: number): Vector3
	local i = 2
	while i < #HANG and HANG[i][1] > y do
		i += 1
	end
	local p, q = HANG[i - 1], HANG[i]
	local t = clamp((p[1] - y) / (p[1] - q[1]), 0, 1)
	local s, k = sin(rad(degrees)), cos(rad(degrees))
	local row = if k > 0 then 3 else 4
	local wide, deep = p[2] + (q[2] - p[2]) * t, p[row] + (q[row] - p[row]) * t
	local r = 1 / sqrt((s / wide) ^ 2 + (k / deep) ^ 2) + more
	return V(s * r, y, -k * r)
end

return {
	id = "cutscenes",
	slot = "bottom",
	name = "Cut Scenes",
	set = "taketwo",
	tier = 4,
	channels = { "main", "second", "accent", "glow", "metal" },
	make = function(w)
		local c, Move = w.colours, w.Move
		local far = w.far

		-- ── Trousers with long stripes ──
		local X = 0.3
		Tights.put(w, {
			colour = c.accent,
			paint = function(shape: any)
				Film.on(w, shape, function(x, _, z)
					local u = atan2(abs(x) - X, -z) / (2 * math.pi) * 9 + 0.25
					local d = abs(u - floor(u) - 0.5) * 2
					return if d < 0.5 then w.ink elseif d < 0.62 then c.main else c.accent
				end)
			end,
		})

		-- ── The strips ──
		local hang = Skirt.hang(w, nil, 0.3)
		local BACK = {}
		local points = {}
		for i = 1, MANY do
			local turn = (i - 0.5) * 360 / MANY
			if turn > 95 and turn < 265 then
				table.insert(points, at(turn, 1.86, 0))
				BACK[i] = #points
			end
		end
		local count = #points
		points[count + 1] = points[count] - V(0, 0.4, 0)
		local from = table.create(count + 1, 0)
		from[count + 1] = count
		local chain = w:Chain({
			name = "strips",
			kind = "own",
			above = "root",
			points = points,
			from = from,
			move = function(i, s)
				if i > count then
					return CFrame.identity
				end
				local own, dt, t = s.own, s.dt, s.time
				local walk = clamp(s.speed / 12, 0, 1.2) * (1 - s.flat)
				local x = clamp(s.air.Z * 1.2 + s.jolt.Z * 0.07 - s.jolt.Y * 0.06, -3, 52)
				x += 8 * walk * (1 + sin(t * 13.5 + i * 2.1)) + (2 + 7 * s.flat) * sin(
					t * (3 + s.flat * 6) + i * 1.9
				)
				x = Move.spring(own, "x" .. i, x, 8 + i % 3 * 2, 0.16, dt)
				local z = clamp(s.turn * 0.09 - s.jolt.X * 0.07, -18, 18) + 5 * walk * sin(t * 6.75 + i)
				z = Move.spring(own, "z" .. i, z, 8, 0.16, dt)
				-- Each one stands still, and then it is somewhere else.
				return Move.turn(
					-max(Film.held(own, "xx" .. i, x, s), -2),
					0,
					Film.held(own, "zz" .. i, z, s)
				)
			end,
		})
		local bones, soft = chain.bones, w.Bind.soft
		for i = 1, MANY do
			if far and i % 2 == 0 then
				continue
			end
			local turn = (i - 0.5) * 360 / MANY
			local more = if i % 2 == 0 then 0.022 else -0.012
			local low = LOW[i]
			local path = {
				at(turn, 2.02, more * 0.4),
				at(turn, 1.72, more),
				at(turn, 1.4, more),
				at(turn + 1.5, 1.12, more),
				-- The end still remembers that it was wound up.
				at(turn + 3, low, more + 0.045),
			}
			local out = V(sin(rad(turn)), 0.1, -cos(rad(turn))).Unit
			local bone = BACK[i]
			w:Put(
				Film.strip(w, {
					path = path,
					up = out,
					wide = if far then WIDE * 2 else WIDE,
					rows = 7,
					thick = 0.028,
					first = i * 5,
				}),
				{
					name = "strip",
					on = "waist",
					at = w.Figure.bind("waist"):Inverse(),
					bind = if bone
						then w.Bind.mix(hang, w.Bind.bone(bones[bone]), function(_, y)
							return soft(1.92, 1.6, y)
						end)
						else hang,
					line = 0.026,
					thin = false,
					far = true,
					finish = "satin",
					tones = false,
				}
			)
		end

		-- ── The belt, and the reel ──
		local belt = w.Loft.make({
			{ 1.95, 0.5, 0.44, 0.45 },
			{ 1.96, 0.55, 0.49, 0.5 },
			{ 2.1, 0.535, 0.475, 0.485 },
			{ 2.11, 0.48, 0.42, 0.43 },
		}, { sides = if far then 10 else 24, crisp = 60, colour = c.main, bottom = false, top = false })
		Film.satin(w, belt, c.main)
		w:Put(belt, {
			name = "belt",
			bind = "body",
			line = 0.03,
			thin = false,
			far = true,
			finish = "satin",
			tones = false,
		})
		local R = 0.215
		local ring = {}
		for i = 0, (if far then 7 else 17) do
			local a = 2 * math.pi * i / (if far then 8 else 18)
			ring[i + 1] = { sin(a) * R, cos(a) * R }
		end
		local reel = Slab.slab(
			w,
			ring,
			{ thick = 0.09, rim = 0.16, side = c.accent, border = c.metal, face = c.metal }
		)
		if not far then
			Film.on(w, reel, function(x, y, z, _, _, d, old)
				if abs(d) < 0.5 then
					return old
				end
				local r, a = sqrt(x * x + y * y), atan2(x, y)
				local k = 2 * math.pi / 5
				local b = (a / k - floor(a / k) - 0.5) * k
				local hx, hy = r * sin(b), r * cos(b) - 0.118
				local hole = sqrt(hx * hx + hy * hy)
				if hole < 0.045 or r < 0.024 then
					return w.ink
				elseif hole < 0.055 or abs(r - 0.19) < 0.006 then
					return c.accent
				end
				-- Light of old metal: two wedges.
				return if abs(((a + 0.6) % math.pi) - 0.4) < 0.17 and z < 1 then 0xFFFFFF else c.metal
			end)
		end
		local place = at(-26, 1.86, 0.075)
		w:Put(reel, {
			name = "reel",
			on = "waist",
			at = w.Figure.bind("waist"):Inverse() * CFrame.lookAt(place, place + V(-0.42, 0, -1)),
			bind = hang,
			line = 0.03,
			thin = false,
			far = true,
			finish = "satin",
			tones = false,
		})
	end,
}
