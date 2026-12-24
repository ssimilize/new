--!native
--[[
	Dust Bunnies: what lives under every bed, two balls of lint with ears. They have found somebody who takes them along. When nobody moves
	they put their ears together. Page: design/hero/lands/fluff.md.
]]
local Build = script.Parent.Parent.Parent.Build
local Fluff = require(Build.Fluff)
local Foot = require(Build.Foot)
local V = Vector3.new
local rad, sin, abs, sqrt, clamp = math.rad, math.sin, math.abs, math.sqrt, math.clamp

local X = 0.4

local function max0(v: number): number
	return math.max(v, 0)
end

return {
	id = "dustbunnies",
	slot = "shoes",
	name = "Dust Bunnies",
	set = "tumbledry",
	tier = 3,
	channels = { "second", "main", "accent" },
	make = function(w)
		local Cut, Move = w.Cut, w.Move
		local c, mix, far = w.colours, w.Colour.mix, w.far
		local here = w.Figure.bind("waist"):Inverse()
		local black = w.ink
		Fluff.soft(w, function()
			-- Lint is what all colours of a wash become together.
			local lint = mix(mix(c.second, c.main, 0.42), black, 0.1)
			local shade = mix(lint, black, 0.26)
			local pale = mix(c.main, c.second, 0.14)
			for side = 1, -1, -2 do
				local cx = X * side
				local ankle = (if side > 0 then "right" else "left") .. "ankle"
				local function put(shape: any, name: string, bind: any, more: any?)
					local own = {
						name = name,
						on = "waist",
						at = here,
						bind = bind,
						line = 0.034,
						thin = false,
						far = true,
						tones = false,
					}
					for k, v in more or {} do
						(own :: any)[k] = v
					end
					w:Put(shape, own)
				end
				-- (No hair of one may lie on the side of the other foot: it would hang between the two as a thread.)
				local function apart(shape: any): any
					return Foot.apart(shape, 0.03, if side < 0 then CFrame.Angles(0, math.pi, 0) else nil)
				end
				local heap = Fluff.new(w, {
					{ 0.03, 0.2, 0.3, 0.2, cx, -0.05 },
					{ 0.06, 0.28, 0.43, 0.3, cx, -0.05 },
					{ 0.2, 0.325, 0.51, 0.35, cx, -0.05 },
					{ 0.37, 0.31, 0.47, 0.33, cx, -0.05 },
					{ 0.52, 0.25, 0.32, 0.28, cx, -0.03 },
					{ 0.62, 0.19, 0.2, 0.22, cx, 0 },
				}, { size = 0.25, seed = 6 + side, deep = 0.045 })
				local ball =
					heap:Loft({ sides = if far then 9 else 22, colour = lint, bottom = true, top = false })
				heap:Paint(ball, { colour = lint, shade = shade })
				if not far then
					local EY, EX, EZ = 0.315, 0.145, -0.2
					local function eye(r: number, dx: number, dy: number): any
						return function(x: number, y: number, z: number): number
							return if z > EZ
								then -0.1
								else r - sqrt((abs(x - cx) - EX - dx) ^ 2 + ((y - EY - dy) / 1.2) ^ 2)
						end
					end
					Cut.split(ball, eye(0.088, 0, 0), black)
					Cut.split(ball, eye(0.074, 0, 0), 0xFFFFFF)
					-- Each looks at the other one.
					Cut.split(ball, function(x, y, z)
						if z > EZ then
							return -0.1
						end
						local ex = (if x > cx then EX else -EX) - 0.024 * side
						return 0.047 - sqrt((x - cx - ex) ^ 2 + ((y - EY + 0.004) / 1.2) ^ 2)
					end, black)
					Cut.split(ball, function(x, y, z)
						if z > EZ then
							return -0.1
						end
						local ex = (if x > cx then EX else -EX) - 0.012 * side
						return 0.016 - sqrt((x - cx - ex) ^ 2 + (y - EY - 0.024) ^ 2)
					end, 0xFFFFFF)
					-- A small nose and under it a small w.
					Cut.split(ball, function(x, y, z)
						return if z > EZ then -0.1 else 0.034 - sqrt((x - cx) ^ 2 + ((y - 0.235) * 1.4) ^ 2)
					end, c.accent)
					Cut.split(ball, function(x, y, z)
						local u, v = abs(abs(x - cx) - 0.03), y - 0.195
						return if z > EZ or v > 0 then -0.1 else 0.008 - abs(sqrt(u * u + v * v) - 0.03)
					end, black)
					put(
						apart(heap:Tufts({ every = 4, long = 0.09, colour = lint })),
						"tufts",
						Foot.bind(w, { ankle = 0.52, soft = 0.1, toe = 0.2 }),
						{ line = 0.02 }
					)
				end
				put(apart(ball), "bunny", Foot.bind(w, { ankle = 0.52, soft = 0.1, toe = 0.2 }))

				-- ── Ears ──
				local root = V(cx, 0.5, -0.3)
				local chain = w:Chain({
					name = "ears" .. side,
					kind = "own",
					above = ankle,
					points = { root, root + V(0, 0.3, 0.03) },
					move = function(_, s)
						local own, dt = s.own, s.dt
						local still = clamp(1 - s.speed / 3, 0, 1) * (1 - s.flat)
						-- Back when she runs; up and together when all is quiet.
						local x = clamp(s.air.Z * 1.3 - s.jolt.Y * 0.09 + s.jolt.Z * 0.06, -24, 62)
						x = Move.spring(own, "x", x + 3 * sin(s.time * 2.1 + side), 11, 0.13, dt)
						local z = Move.spring(
							own,
							"z",
							11 * still * side + clamp(s.jolt.X * 0.08, -16, 16),
							9,
							0.16,
							dt
						)
						return CFrame.Angles(rad(x), 0, rad(z))
					end,
				})
				for _, which in { 1, -1 } do
					local ear = w.Loft.make({
						{ -0.06, 0.05, 0.03 },
						{ 0.05, 0.075, 0.042 },
						{ 0.2, 0.09, 0.045 },
						{ 0.33, 0.066, 0.036 },
						{ 0.4, 0.014, 0.01 },
					}, { sides = if far then 5 else 9, crisp = 180, colour = lint, bottom = false })
					Cut.split(ear, function(x, y, z)
						return if z > 0 then -0.1 else 0.045 - abs(x) - max0(y - 0.24) * 0.4 - max0(0.03 - y)
					end, pale)
					put(ear, "ear", w.Hair.pin(chain, 1), {
						at = here
							* CFrame.new(root + V(0.1 * which, 0, 0))
							* CFrame.Angles(rad(12), 0, rad(-13 * which)),
						line = 0.028,
					})
				end
			end
			w:Cover(w.Field.pair(w.Field.column({
				{ -0.1, 0.27, 0.42, 0.3, X, -0.05 },
				{ 0.36, 0.28, 0.42, 0.3, X, -0.05 },
				{ 0.6, 0.17, 0.18, 0.2, X, 0 },
			}, 0.02)))
		end)
	end,
}
