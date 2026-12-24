--!native
-- Stomping Claws: heavy round boots with three cream claws each and a thick golden ring around the ankle.
local Claw = require(script.Parent.Parent.Parent.Build.Claw)
local Lay = require(script.Parent.Parent.Parent.Build.Lay)
local Plate = require(script.Parent.Parent.Parent.Build.Plate)

local INK = 0.036
local V = Vector3.new

return {
	id = "stompclaws",
	slot = "shoes",
	name = "Stomping Claws",
	set = "dragonlord",
	tier = 3,
	channels = { "main", "metal", "accent" },
	make = function(w)
		local Field, Cut = w.Field, w.Cut
		local c = w.colours
		local X = 0.385
		local boot = Field.column({
			{ 0.02, 0.315, 0.52, 0.375, X, 0, 2.35 },
			{ 0.12, 0.348, 0.575, 0.41, X, 0, 2.35 },
			{ 0.25, 0.352, 0.58, 0.415, X, 0, 2.3 },
			{ 0.36, 0.335, 0.575, 0.4, X, 0, 2.25 },
			{ 0.46, 0.3, 0.52, 0.365, X, 0, 2.15 },
			{ 0.55, 0.26, 0.385, 0.32, X },
			{ 0.66, 0.24, 0.3, 0.3, X },
		}, 0.08)
		local upper = w.Skin.over(
			boot,
			{ X - 0.42, -0.02, -0.7, X + 0.42, 0.75, 0.5 },
			0.12,
			{ colour = c.main, net = if w.far then nil else 1 }
		)
		-- The sole: one line around the heel, as the sheet draws it.
		Cut.line(upper, function(_, y, z)
			return if z < -0.36 then 1 else y - 0.145
		end, 0.02, w.ink)
		-- A dragon's footprint under the sole, where the sky sees it.
		if not w.far then
			local print = {
				{ 0, 0.1, 0.15, 0.13 },
				{ -0.165, -0.13, 0.062, 0.085 },
				{ 0, -0.2, 0.066, 0.095 },
				{ 0.165, -0.13, 0.062, 0.085 },
			}
			Cut.split(upper, function(x, y, z)
				if y > 0.05 then
					return -0.1
				end
				local best = -0.3
				for _, o in print do
					best = math.max(
						best,
						(1 - math.sqrt(((x - X - o[1]) / o[3]) ^ 2 + ((z - o[2]) / o[4]) ^ 2)) * o[3]
					)
				end
				return best
			end, c.metal)
		end
		local leg = w.Figure.bind("righthip"):Inverse()
		local function put(shape: any, more: any)
			more.on, more.at, more.bind = "leg", leg, "limb"
			more.line = INK
			w:Put(shape, more)
		end
		-- Where the ring lies: high in front and behind, low at both sides.
		local function lift(degrees: number): number
			local k = math.cos(math.rad(degrees * 2))
			return if math.cos(math.rad(degrees)) > 0 then 0.085 * k else 0.055 * k
		end
		put(upper, {
			name = "boot",
			tones = {
				tint = Lay.tone,
				drawn = function(x: number, y: number, z: number): number
					local a = math.atan2(x - X, -z)
					local ring = y - 0.45 - 0.055 * math.cos(2 * a)
					return math.max(ring, 0.1 - y, X - 0.24 - x)
				end,
			},
		})
		put(
			Plate.roll(w, {
				y = 0.575,
				wide = 0.3,
				front = 0.4,
				back = 0.37,
				x = X,
				high = 0.19,
				thick = 0.065,
				lift = lift,
				sides = 20,
				colour = c.metal,
			}),
			{
				name = "ring",
				tones = {
					tint = Lay.tone,
					drawn = function(x: number, y: number, z: number): number
						local a = math.atan2(x - X, -z)
						return 0.535 + 0.055 * math.cos(2 * a) - y
					end,
				},
			}
		)
		for _, one in
			{ { -0.21, -0.02, -0.45, 0.385 }, { 0.015, 0.01, -0.5, 0.41 }, { 0.235, 0.045, -0.36, 0.36 } }
		do
			local x, out, far, high = X + one[1], one[2], one[3], one[4]
			put(
				Claw.make(w, {
					path = {
						V(x, high, far),
						V(x + out * 0.6, high * 0.74, far - 0.21),
						V(x + out, 0.03, far - 0.29),
					},
					wide = 0.215,
					out = V(0, 1, -0.3),
					colour = c.accent,
				}),
				{ name = "claw", tones = false, thin = false }
			)
		end
		w:Cover(Field.pair(Field.grow(boot, 0.03)))
	end,
}
