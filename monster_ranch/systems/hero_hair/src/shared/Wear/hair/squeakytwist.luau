--!native
--[[
	Squeaky Twist: hair of modelling balloon. Seven fat sausages run over her head from the brow to the nape, twisted off twice on their
	way; at each side four more are knotted on and stand up, and sway like corks in water. Page: design/hero/lands/foil.md.
]]
local Systems = game:GetService("ReplicatedStorage").Systems
local Build = script.Parent.Parent.Parent.Build
local Act = require(Build.Act)
local Tone = require(Build.Tone)
local Foil = require(Systems.HeroWear.Build.Foil)
local V = Vector3.new
local rad, sin, cos = math.rad, math.sin, math.cos

local OWN = 0xFF7AC6 -- the hair it was drawn in

-- The pigtail at her right, from the middle of the head: where it is twisted off, and how fat the piece before is.
local TAIL = {
	V(0.84, 0.52, 0.14),
	V(1.34, 0.7, 0.18),
	V(1.5, 1.3, 0.2),
	V(1.38, 1.92, 0.18),
	V(1.54, 2.46, 0.14),
}
local FAT = { 0.21, 0.26, 0.25, 0.21 }

-- What both halves need: a place on her head, and a sausage.
local function kit(w: any): (any, any, any, any)
	local c, HEAD = w.colours, w.M.head
	local far, near = w.far, w.Head.near
	local _, whole = Act.heap(w, { quick = 14, much = 0.45 })
	local light = Tone.mix(w, OWN, c.hair, 0xFFFFFF, 0.72)
	-- On her head, `out` above the skin: across = degrees to her right, along = degrees from the brow over the top to the nape.
	local function skin(way: Vector3, out: number): Vector3
		local low, high = 0.3, 1.8
		for _ = 1, 16 do
			local m = (low + high) / 2
			local p = way * m
			if near(p.X, p.Y, p.Z) < out then
				low = m
			else
				high = m
			end
		end
		return way * low
	end
	local function on(across: number, along: number, out: number): Vector3
		local a, b = rad(across), rad(along)
		return skin(V(sin(a), cos(a) * sin(b), -cos(a) * cos(b)), out)
	end
	local function sausage(list: { any }, name: string, bind: any, odd: boolean)
		local places, r = Foil.links(list)
		for i, p in places do
			places[i] = HEAD + p
		end
		w:Put(
			Foil.twist(w, places, r, {
				colour = if odd then c.tip else c.hair,
				light = light,
				sides = if far then 5 else 9,
				ink = if far then 4 else 6,
			}),
			{
				name = name,
				bind = bind,
				home = "neck",
				line = 0.03,
				thin = false,
				tones = { tint = Foil.tone },
				far = true,
			}
		)
	end
	return on, skin, sausage, whole
end

return {
	id = "squeakytwist",
	slot = "hair",
	name = "Squeaky Twist",
	set = "dontletgo",
	tier = 4,
	channels = { "hair", "tip" },
	line = { front = 0.7, side = 0.3, shade = 0.12 },
	cap = { back = -0.72, lift = 0.05, cell = 0.24, ink = false, ring = 200, ears = false },
	back = function(w, _hair)
		local HEAD, far = w.M.head, w.far
		local on, skin, sausage, whole = kit(w)
		-- ── Over the head ──
		for row = -3, 3 do
			local across = row * 25
			local side = math.abs(row)
			-- (At the sides they begin behind the temples.)
			local from, to =
				if side == 3 then 84 elseif side == 2 then 62 else 50, if side == 3 then 188 else 204
			local fat = if side == 3 then 0.17 else 0.2
			local many = if far then 2 else 3
			local list, p = {}, on(across, from, 0.08)
			for i = 1, many do
				local q = on(across, from + (to - from) * i / many, 0.08)
				local middle = on(across, from + (to - from) * (i - 0.5) / many, fat * 0.72)
				list[i] = { p, q, fat, middle - (p + q) / 2 }
				p = q
			end
			sausage(list, "sausage", whole(HEAD + on(across, 130, 0.3)), side == 1)
		end
		-- ── Over each ear a short one that hangs: she has no ears under balloons, and before a front of another style, whose
		-- hairline is higher, one looked at bare skin where the ear had been ──
		for side = -1, 1, 2 do
			local a, b =
				skin(V(0.96 * side, 0.27, -0.05).Unit, 0.09), skin(V(0.9 * side, -0.43, 0.03).Unit, 0.1)
			local middle = skin(V(side, -0.06, -0.01).Unit, 0.13)
			sausage({ { a, b, 0.165, middle - (a + b) / 2 } }, "sidelock", whole(HEAD + a), false)
		end
	end,
	front = function(w, _hair)
		local c, HEAD, far = w.colours, w.M.head, w.far
		local on, _, sausage, whole = kit(w)
		-- ── The fringe: three short ones, side by side over the brow (here and not in the back: there they came through the
		-- fringe of whoever wears another front) ──
		for i = -1, 1 do
			local a, b = on(i * 27, 58, 0.1), on(i * 33, 27, 0.12)
			sausage({ { a, b, 0.135, (a + b).Unit * 0.08 } }, "fringe", whole(HEAD + a), i == 0)
		end
		-- ── The pigtails: they pull upwards. Each piece is a cork on the one before ──
		local list = {}
		for side = 1, -1, -2 do
			for i = 1, 3 do
				local name = (if side > 0 then "r" else "l") .. i
				list[#list + 1] = {
					name,
					TAIL[i + (if i == 1 then 0 else 0)] * V(side, 1, 1),
					function(s: any, own: any): CFrame
						local dt, t = s.dt, s.time
						local give = 0.5 + 0.35 * i
						local x = math.clamp(s.jolt.X * 0.05 - s.turn * 0.05 + s.air.X * 0.55, -26, 26) * give
						local z = math.clamp(s.jolt.Z * 0.05 + s.air.Z * 0.55, -20, 26) * give
						local y = math.clamp(s.air.Y * 0.5 - s.jolt.Y * 0.05, -16, 16) * side
						x = Act.spring(own, "x", x + y, 6.5 - i * 0.6, 0.14, dt)
							+ 3 * sin(t * 1.3 - i * 0.9 + side)
						z = Act.spring(own, "z", z, 6.5 - i * 0.6, 0.14, dt)
							+ 2.4 * sin(t * 1.1 - i * 0.8 + side * 2)
						return CFrame.Angles(rad(z), 0, rad(x))
					end,
					if i > 1 then (if side > 0 then "r" else "l") .. (i - 1) else nil,
				}
			end
		end
		local act = Act.new(w, list)
		local light = Tone.mix(w, OWN, c.hair, 0xFFFFFF, 0.72)
		for side = 1, -1, -2 do
			local pieces = {}
			for i = 1, 4 do
				local a, b = TAIL[i] * V(side, 1, 1), TAIL[i + 1] * V(side, 1, 1)
				local out = V(
					side * (if i == 1 then 0 elseif i % 2 == 0 then 0.09 else -0.09),
					if i == 1 then 0.08 else 0,
					0
				)
				pieces[i] = { a, b, FAT[i], out }
			end
			local places, r = Foil.links(pieces)
			-- The knot at its end: a little rubber lip.
			table.insert(places, TAIL[5] * V(side, 1, 1) + V(0.02 * side, 0.09, 0))
			table.insert(r, 0.085)
			for i, p in places do
				places[i] = HEAD + p
			end
			local word = if side > 0 then "r" else "l"
			local bind: any = "neck"
			if not far then
				-- Each piece goes with its own bone, the twist between them with both.
				local high = { HEAD.Y + TAIL[2].Y, HEAD.Y + TAIL[3].Y }
				bind = w.Bind.mix(
					act[word .. 1],
					w.Bind.mix(act[word .. 2], act[word .. 3], function(_: number, y: number): number
						return Act.soft((y - high[2] + 0.06) / 0.12)
					end),
					function(_: number, y: number): number
						return Act.soft((y - high[1] - 0.1) / 0.14)
					end
				)
			end
			w:Put(
				Foil.twist(w, places, r, {
					colour = c.hair,
					light = light,
					sides = if far then 5 else 10,
					ink = if far then 4 else 7,
				}),
				{
					name = "pigtail",
					bind = bind,
					home = "neck",
					line = 0.032,
					thin = false,
					tones = { tint = Foil.tone },
					far = true,
				}
			)
		end
	end,
}
