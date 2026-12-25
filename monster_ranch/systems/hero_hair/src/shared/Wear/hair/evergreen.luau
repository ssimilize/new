--!native
--[[
	Evergreen: her hair grows like a fir: three skirts of points over each other, each wider than the one above, and since last winter somebody
	has left a star on top. The branches spring when she lands, the lowest last. In the wind the whole tree leans, and the star with it.
]]
local Build = script.Parent.Parent.Parent.Build
local Fan = require(Build.Fan)
local Mane = require(Build.Mane)
local Slick = require(Build.Slick)
local Small = require(Build.Small)
local Tone = require(Build.Tone)
local V = Vector3.new
local rad, sin, cos, abs, clamp = math.rad, math.sin, math.cos, math.abs, math.clamp

local OWN = 0x2F8F5B -- the hair it was drawn in
-- From above to below: { its peak, its hem, how far it reaches there, points of its hem }, from the middle of the head.
local SKIRTS = {
	{ 2.62, 1.5, 0.82, 7 },
	{ 1.98, 0.62, 1.24, 9 },
	{ 1.2, -0.5, 1.56, 11 },
}

local function start(w: any, hair: any): any
	local c = w.colours
	return Mane.begin(w, hair, {
		own = OWN,
		glint = Tone.glint(w, OWN),
		line = Tone.line(w, OWN, c.hair, 0x0B2C2E, 0.62),
		shade = Tone.mix(w, OWN, c.hair, 0x14503F, 0.5),
		deep = Tone.mix(w, OWN, c.hair, 0x0F3E38, 0.62),
	}, { tipMuch = 0.5 })
end

return {
	id = "evergreen",
	slot = "hair",
	name = "Evergreen",
	tier = 3,
	channels = { "hair", "tip" },
	line = { front = 0.76, side = 0.18, shade = 0.1 },
	cap = { back = -0.5, lift = 0.05, cell = 0.3, ink = false, ring = 200 },
	back = function(w, hair)
		start(w, hair)
		local far, Move, Pin = w.far, w.Move, w.Hair.pin
		local head = w.M.head
		Slick.put(w, hair, {
			lift = 0.1,
			knots = { { 180, 80 } },
			lit = Tone.glint(w, OWN),
			many = 24,
			both = true,
			from = {
				{ 24, 56 },
				{ 60, 24 },
				{ 80, 4 },
				{ 104, -4 },
				{ 124, -24 },
				{ 150, -36 },
				{ 180, -40 },
			},
		})
		local chain = w:Chain({
			name = "tree",
			kind = "own",
			above = "neck",
			points = {
				head + V(0, 0.2, 0.1),
				head + V(0, 0.9, 0.12),
				head + V(0, 1.6, 0.14),
				head + V(0, 2.6, 0.14),
			},
			from = { 0, 1, 2 },
			move = function(i, s)
				local own, dt = s.own, s.dt
				-- (The first bone is the lowest skirt.)
				local much = 0.6 + 0.4 * i
				local x = Move.spring(
					own,
					"x" .. i,
					clamp(s.jolt.X * 0.05 - s.turn * 0.02 + s.air.X * 0.5, -9, 9) * much,
					10 - i,
					0.13,
					dt
				)
				local z = Move.spring(
					own,
					"z" .. i,
					clamp(s.jolt.Z * 0.05 + s.air.Z * 0.5, -7, 11) * much,
					10 - i,
					0.13,
					dt
				)
				local hop =
					Move.spring(own, "y" .. i, clamp(s.jolt.Y * -0.0022, -0.09, 0.12), 13 - i * 1.5, 0.1, dt)
				return CFrame.new(0, hop, 0) * CFrame.Angles(rad(z), 0, rad(-x + 0.8 * sin(s.time * 1.3 - i)))
			end,
		})
		local light, shade, deep =
			Tone.glint(w, OWN),
			Tone.mix(w, OWN, w.colours.hair, 0x14503F, 0.5),
			Tone.mix(w, OWN, w.colours.hair, 0x0F3E38, 0.62)
		for k = #SKIRTS, 1, -1 do
			local one = SKIRTS[k]
			local peak, hem, reach, teeth = one[1], one[2], one[3], one[4]
			local high = peak - hem
			local sides = if far then teeth else teeth * 4
			local turn = (k % 2) * 0.5
			local function tooth(degrees: number): number -- 1 at a point, 0 between two
				local t = (degrees / 360 * teeth + turn) % 1
				return 1 - abs(t - 0.5) * 2
			end
			-- Out of the face: before her the lowest skirt is open.
			local open = k == 3
			local from, to = if open then 62 else 0, if open then 298 else 360
			local cone = w.Loft.make({
				{ hem + 0.1, reach * 0.72 },
				{ hem, reach },
				{ hem + high * 0.2, reach * 0.86 },
				{ hem + high * 0.45, reach * 0.58 },
				{ hem + high * 0.75, reach * 0.26 },
				{ peak, 0.03 },
			}, {
				sides = sides,
				from = from,
				to = to,
				crisp = 70,
				top = not open,
				bottom = false,
				colour = function(row)
					return if row == 1 then deep else hair.base
				end,
				wave = function(degrees, row)
					local t = tooth(degrees)
					return if row == 2 then 0.9 + 0.2 * t elseif row == 3 then 0.97 + 0.06 * t else 1
				end,
				lift = function(degrees, row)
					local t = tooth(degrees)
					return if row == 2 then 0.17 - 0.3 * t elseif row == 1 then 0.08 else 0
				end,
			})
			if not far then
				-- One strand of shade beside every point, and one of light in its middle, both run out upwards.
				local function strand(at: number, wide: number, low: number, top: number): any
					return function(x: number, y: number, z: number): number
						local t = (y - hem) / high
						if t < low or t > top then
							return -0.1
						end
						local a = math.deg(math.atan2(x, -z)) % 360
						local u = ((a / 360 * teeth + turn) % 1 - 0.5 - at) / teeth * 2 * math.pi * reach
						local full = sin(clamp((t - low) / (top - low), 0, 1) * math.pi) ^ 0.7
						return wide * full * (1 - 0.6 * t) - abs(u * (1 - t))
					end
				end
				w.Cut.split(cone, strand(0.42, 0.11, -0.2, 0.62), shade)
				w.Cut.split(cone, strand(-0.42, 0.05, -0.2, 0.5), shade)
				w.Cut.split(cone, strand(-0.12, 0.05, 0.1, 0.46), light)
				w.Cut.split(cone, function(_, y)
					-- The skirt above throws its shade on this one.
					local over = SKIRTS[k - 1]
					return if over then (y - over[2] - 0.02) * 0.6 else -1
				end, shade)
			end
			local put = Small.on(w, CFrame.new(head + V(0, 0, 0.12)), Pin(chain, 4 - k))
			put.name, put.finish, put.line, put.far, put.thin, put.tones =
				"skirt" .. k, hair.finish, 0.03, true, false, false
			w:Put(cone, put)
		end
		-- ── The star ──
		local outline = {}
		for i = 0, 9 do
			local r = if i % 2 == 0 then 0.3 else 0.14
			outline[i + 1] = { r * sin(rad(36 * i)), r * cos(rad(36 * i)) }
		end
		local star = Small.plate(
			w,
			outline,
			{ thick = 0.16, rings = if far then 1 else 2, middle = { 0, 0 }, colour = 0xFFD34D }
		)
		if not far then
			w.Cut.split(star, function(x, y)
				return 0.06 - math.sqrt((x + 0.05) ^ 2 + (y - 0.07) ^ 2)
			end, 0xFFF6C8)
		end
		local put =
			Small.on(w, CFrame.new(head + V(0.02, 2.82, 0.12)) * CFrame.Angles(0, 0, rad(-9)), Pin(chain, 3))
		put.name, put.finish, put.line, put.far, put.thin = "star", "satin", 0.03, true, false
		w:Put(star, put)
	end,
	front = function(w, hair)
		start(w, hair)
		-- The hem of a branch that has grown over her forehead: five points.
		Fan.put(w, hair, {
			name = "fringe",
			part = { 0, 82 },
			cuts = {
				{ -84, 0.0 },
				{ -48, 0.6 },
				{ -24, 0.7 },
				{ 0, 0.72 },
				{ 24, 0.7 },
				{ 48, 0.6 },
				{ 84, 0.0 },
			},
			tips = {
				{ -66, -0.34, 0, 1.2 },
				{ -36, 0.28, 0, 1.2 },
				{ -12, 0.4, 0, 1.2 },
				{ 12, 0.4, 0, 1.2 },
				{ 36, 0.28, 0, 1.2 },
				{ 66, -0.34, 0, 1.2 },
			},
			lift = 0.18,
			puff = 0.06,
			step = 0.03,
			hug = 0.42,
			close = 0.3,
			across = 7,
			rows = 8,
			lines = 1,
			shine = Tone.glint(w, OWN),
			shineAt = 0.62,
			shade = hair.shadeOf,
			dark = 0.24,
		})
	end,
}
